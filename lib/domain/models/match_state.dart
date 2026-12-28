import 'player.dart';
import 'round_record.dart';

/// Immutable snapshot of a Beedo match.
class MatchState {
  MatchState({
    required List<Player> players,
    required List<RoundRecord> rounds,
    required this.startingScore,
    this.lastRoundWinnerId,
  })  : players = List<Player>.unmodifiable(players),
        rounds = List<RoundRecord>.unmodifiable(rounds);

  final List<Player> players;
  final List<RoundRecord> rounds;
  final int startingScore;
  final String? lastRoundWinnerId;

  int get currentRoundNumber => rounds.length + 1;

  List<Player> get activePlayers =>
      players.where((p) => p.isActive).toList(growable: false);

  List<Player> get eliminatedPlayers =>
      players.where((p) => p.isEliminated).toList(growable: false);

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
      };

  factory MatchState.fromJson(Map<String, dynamic> json) {
    return MatchState(
      players: (json['players'] as List<dynamic>)
          .map((e) => Player.fromJson(e as Map<String, dynamic>))
          .toList(),
      rounds: (json['rounds'] as List<dynamic>)
          .map((e) => RoundRecord.fromJson(e as Map<String, dynamic>))
          .toList(),
      startingScore: (json['startingScore'] as num).toInt(),
      lastRoundWinnerId: json['lastRoundWinnerId'] as String?,
    );
  }
}
