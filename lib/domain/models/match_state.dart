import 'player.dart';
import 'round_record.dart';

/// Immutable snapshot of a Beedo match.
class MatchState {
  MatchState({
    required List<Player> players,
    required List<RoundRecord> rounds,
    required this.startingScore,
    this.lastRoundWinnerId,
    this.currentDealerId,
  })  : players = List<Player>.unmodifiable(players),
        rounds = List<RoundRecord>.unmodifiable(rounds);

  final List<Player> players;
  final List<RoundRecord> rounds;
  final int startingScore;
  final String? lastRoundWinnerId;
  final String? currentDealerId;

  int get currentRoundNumber => rounds.length + 1;

  List<Player> get activePlayers =>
      players.where((p) => p.isActive).toList(growable: false);

  List<Player> get eliminatedPlayers =>
      players.where((p) => p.isEliminated).toList(growable: false);

  Player? get currentDealer {
    if (currentDealerId != null) {
      final candidate = playerById(currentDealerId!);
      if (candidate != null && candidate.isActive) {
        return candidate;
      }
    }
    final active = activePlayers;
    return active.isNotEmpty ? active.first : null;
  }

  bool get isMatchOver => activePlayers.length <= 1;

  Player? get champion {
    final active = activePlayers;
    if (active.length == 1) {
      return active.first;
    }
    return null;
  }

  int get totalPoints => players.fold(0, (sum, p) => sum + p.score);

  int get expectedTotalPoints => players.length * startingScore;

  bool get canUndo => rounds.isNotEmpty;

  Player? playerById(String id) {
    for (final player in players) {
      if (player.id == id) return player;
    }
    return null;
  }

  Map<String, dynamic> toJson() => {
        'players': players.map((p) => p.toJson()).toList(),
        'rounds': rounds.map((r) => r.toJson()).toList(),
        'startingScore': startingScore,
        'lastRoundWinnerId': lastRoundWinnerId,
        'currentDealerId': currentDealerId,
      };

  factory MatchState.fromJson(Map<String, dynamic> json) {
    final players = (json['players'] as List<dynamic>)
        .map((e) => Player.fromJson(e as Map<String, dynamic>))
        .toList();
    final savedDealerId = json['currentDealerId'] as String?;
    final fallbackDealerId = players.where((p) => p.isActive).isNotEmpty
        ? players.firstWhere((p) => p.isActive).id
        : (players.isNotEmpty ? players.first.id : null);

    return MatchState(
      players: players,
      rounds: (json['rounds'] as List<dynamic>)
          .map((e) => RoundRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
      startingScore: (json['startingScore'] as num).toInt(),
      lastRoundWinnerId: json['lastRoundWinnerId'] as String?,
      currentDealerId: savedDealerId ?? fallbackDealerId,
    );
  }
}
