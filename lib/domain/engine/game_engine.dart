import '../models/match_state.dart';
import '../models/player.dart';
import '../models/round_preview.dart';
import '../models/round_record.dart';

/// Pure Dart business logic engine for Beedo (بيدو) score tracking.
///
/// Guarantees:
/// - Strict zero-sum point transfer across all players.
/// - Stake is strictly 1 (normal) or 2 (doubled ×2).
/// - 1-point doubled edge case: losers pay min(player.score, stake).
/// - Clean full-fidelity undo including un-elimination and previous winner restore.
class GameEngine {
  const GameEngine();

  static const int defaultStartingScore = 10;
  static const int minPlayers = 2;
  static const int minStartingScore = 1;
  static const int maxStartingScore = 100;

  /// Creates a new match from ordered player names, starting score, and
  /// optional [initialDealerIndex] (who deals Round 1, advancing in order).
  MatchState createMatch({
    required List<String> playerNames,
    int startingScore = defaultStartingScore,
    int initialDealerIndex = 0,
  }) {
    if (startingScore < minStartingScore || startingScore > maxStartingScore) {
      throw RangeError.range(
        startingScore,
        minStartingScore,
        maxStartingScore,
        'startingScore',
      );
    }

    final cleanedNames = playerNames
        .map((n) => n.trim())
        .where((n) => n.isNotEmpty)
        .toList();

    if (cleanedNames.length < minPlayers) {
      throw ArgumentError(
        'A match requires at least $minPlayers players.',
      );
    }

    final players = <Player>[
      for (var i = 0; i < cleanedNames.length; i++)
        Player(
          id: 'p_${i + 1}',
          name: cleanedNames[i],
          score: startingScore,
        ),
    ];

    final safeDealerIndex = initialDealerIndex.clamp(0, players.length - 1);

    return MatchState(
      players: players,
      rounds: const [],
      startingScore: startingScore,
      lastRoundWinnerId: null,
      currentDealerId: players[safeDealerIndex].id,
    );
  }

  /// Calculates validation status and exact per-player point deltas for a pending round.
  ///
  /// Withdrawal penalty rule:
  /// - A normal withdrawn player pays `0`.
  /// - A withdrawn player who is either marked blind (`معتم`) in this round OR
  ///   won the previous round (`state.lastRoundWinnerId`) pays `1` point
  ///   (always `1`, even if the round is doubled `×2`), transferred directly to
  ///   the current round winner (preserving strict zero-sum).
  RoundPreview previewRound({
    required MatchState state,
    required String? winnerId,
    Set<String> withdrawnIds = const {},
    Set<String> blindIds = const {},
    bool isDoubled = false,
  }) {
    final stake = isDoubled ? 2 : 1;

    if (state.isMatchOver) {
      return RoundPreview(
        isValid: false,
        stake: stake,
        error: RoundValidationError.matchAlreadyFinished,
      );
    }

    final activePlayers = state.activePlayers;
    final activeIds = activePlayers.map((p) => p.id).toSet();

    // Every withdrawn ID must refer to a currently active player.
    for (final withdrawnId in withdrawnIds) {
      if (!activeIds.contains(withdrawnId)) {
        return RoundPreview(
          isValid: false,
          stake: stake,
          error: RoundValidationError.invalidWithdrawnPlayer,
        );
      }
    }

    // Every blind (معتم) ID must refer to a currently active player.
    for (final blindId in blindIds) {
      if (!activeIds.contains(blindId)) {
        return RoundPreview(
          isValid: false,
          stake: stake,
          error: RoundValidationError.invalidBlindPlayer,
        );
      }
    }

    final participatingPlayers = activePlayers
        .where((p) => !withdrawnIds.contains(p.id))
        .toList(growable: false);

    if (participatingPlayers.length < 2) {
      return RoundPreview(
        isValid: false,
        stake: stake,
        error: RoundValidationError.notEnoughActivePlayers,
      );
    }

    if (winnerId == null) {
      return RoundPreview(
        isValid: false,
        stake: stake,
        error: RoundValidationError.noWinnerSelected,
      );
    }

    if (!activeIds.contains(winnerId)) {
      return RoundPreview(
        isValid: false,
        stake: stake,
        error: RoundValidationError.winnerNotActive,
      );
    }

    if (withdrawnIds.contains(winnerId)) {
      return RoundPreview(
        isValid: false,
        stake: stake,
        error: RoundValidationError.winnerIsWithdrawn,
      );
    }

    final deltas = <String, int>{};
    final willBeEliminated = <String>{};
    final penalizedWithdrawn = <String>{};
    var totalGain = 0;

    for (final player in activePlayers) {
      if (withdrawnIds.contains(player.id)) {
        final isPenalizedWithdraw = blindIds.contains(player.id) ||
            state.lastRoundWinnerId == player.id;
        if (isPenalizedWithdraw) {
          final penalty = player.score < 1 ? player.score : 1;
          deltas[player.id] = -penalty;
          totalGain += penalty;
          penalizedWithdrawn.add(player.id);
          if (player.score - penalty == 0) {
            willBeEliminated.add(player.id);
          }
        } else {
          deltas[player.id] = 0;
        }
        continue;
      }

      if (player.id == winnerId) {
        continue;
      }

      final loss = player.score < stake ? player.score : stake;
      deltas[player.id] = -loss;
      totalGain += loss;

      if (player.score - loss == 0) {
        willBeEliminated.add(player.id);
      }
    }

    deltas[winnerId] = totalGain;

    return RoundPreview(
      isValid: true,
      stake: stake,
      deltas: deltas,
      willBeEliminatedIds: willBeEliminated,
      penalizedWithdrawnIds: penalizedWithdrawn,
    );
  }

  /// Applies a validated round to [state] and returns the next [MatchState].
  MatchState commitRound({
    required MatchState state,
    required String winnerId,
    Set<String> withdrawnIds = const {},
    Set<String> blindIds = const {},
    bool isDoubled = false,
  }) {
    final preview = previewRound(
      state: state,
      winnerId: winnerId,
      withdrawnIds: withdrawnIds,
      blindIds: blindIds,
      isDoubled: isDoubled,
    );

    if (!preview.isValid) {
      throw StateError('Cannot commit invalid round: ${preview.error}');
    }

    final previousTotal = state.totalPoints;

    final updatedPlayers = state.players.map((player) {
      final delta = preview.deltas[player.id] ?? 0;
      if (delta == 0) return player;
      return player.copyWith(score: player.score + delta);
    }).toList(growable: false);

    // Ordered IDs matching player list order for deterministic history.
    final orderedWithdrawnIds = state.players
        .where((p) => withdrawnIds.contains(p.id))
        .map((p) => p.id)
        .toList(growable: false);

    final orderedBlindIds = state.players
        .where((p) => blindIds.contains(p.id))
        .map((p) => p.id)
        .toList(growable: false);

    final orderedPenalizedWithdrawnIds = state.players
        .where((p) => preview.penalizedWithdrawnIds.contains(p.id))
        .map((p) => p.id)
        .toList(growable: false);

    final orderedEliminatedIds = state.players
        .where((p) => preview.willBeEliminatedIds.contains(p.id))
        .map((p) => p.id)
        .toList(growable: false);

    final currentDealerId = state.currentDealer?.id;
    final nextDealerId = _nextActiveDealerId(
      players: updatedPlayers,
      currentDealerId: currentDealerId,
    );

    final record = RoundRecord(
      roundNumber: state.rounds.length + 1,
      winnerId: winnerId,
      withdrawnIds: orderedWithdrawnIds,
      blindIds: orderedBlindIds,
      penalizedWithdrawnIds: orderedPenalizedWithdrawnIds,
      isDoubled: isDoubled,
      previousLastWinnerId: state.lastRoundWinnerId,
      dealerId: currentDealerId,
      deltas: preview.deltas,
      eliminatedInRoundIds: orderedEliminatedIds,
    );

    final nextState = MatchState(
      players: updatedPlayers,
      rounds: [...state.rounds, record],
      startingScore: state.startingScore,
      lastRoundWinnerId: winnerId,
      currentDealerId: nextDealerId,
    );

    assert(
      nextState.totalPoints == previousTotal,
      'Zero-sum invariant violated: expected $previousTotal, got ${nextState.totalPoints}',
    );

    return nextState;
  }

  /// Manually sets who deals the current round ("ابدأ الفت من هنا") to any active player.
  MatchState setCurrentDealer(MatchState state, String dealerId) {
    final target = state.playerById(dealerId);
    if (target == null || !target.isActive) {
      return state;
    }
    return MatchState(
      players: state.players,
      rounds: state.rounds,
      startingScore: state.startingScore,
      lastRoundWinnerId: state.lastRoundWinnerId,
      currentDealerId: dealerId,
    );
  }

  /// Cleanly reverses the most recent round, restoring scores, previous winner,
  /// previous dealer, and un-eliminating any player eliminated in that round.
  MatchState undoLastRound(MatchState state) {
    if (state.rounds.isEmpty) {
      return state;
    }

    final lastRecord = state.rounds.last;
    final restoredPlayers = state.players.map((player) {
      final delta = lastRecord.deltas[player.id] ?? 0;
      if (delta == 0) return player;
      return player.copyWith(score: player.score - delta);
    }).toList(growable: false);

    final remainingRounds =
        state.rounds.sublist(0, state.rounds.length - 1);

    final restoredDealerId = lastRecord.dealerId ??
        (restoredPlayers.where((p) => p.isActive).isNotEmpty
            ? restoredPlayers.firstWhere((p) => p.isActive).id
            : null);

    return MatchState(
      players: restoredPlayers,
      rounds: remainingRounds,
      startingScore: state.startingScore,
      lastRoundWinnerId: lastRecord.previousLastWinnerId,
      currentDealerId: restoredDealerId,
    );
  }

  /// Starts a fresh match with the exact same players and starting score.
  MatchState restartWithSamePlayers(MatchState state) {
    final resetPlayers = state.players
        .map((p) => p.copyWith(score: state.startingScore))
        .toList(growable: false);

    return MatchState(
      players: resetPlayers,
      rounds: const [],
      startingScore: state.startingScore,
      lastRoundWinnerId: null,
      currentDealerId: resetPlayers.isNotEmpty ? resetPlayers.first.id : null,
    );
  }

  /// Finds the next active player in seating order after [currentDealerId],
  /// wrapping around and skipping eliminated players.
  String? _nextActiveDealerId({
    required List<Player> players,
    required String? currentDealerId,
  }) {
    if (players.isEmpty) return null;
    final currentIndex = currentDealerId == null
        ? -1
        : players.indexWhere((p) => p.id == currentDealerId);

    for (var offset = 1; offset <= players.length; offset++) {
      final candidate = players[(currentIndex + offset) % players.length];
      if (candidate.isActive) {
        return candidate.id;
      }
    }
    return null;
  }
}
