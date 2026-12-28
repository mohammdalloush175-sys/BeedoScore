enum RoundValidationError {
  matchAlreadyFinished,
  notEnoughActivePlayers,
  noWinnerSelected,
  winnerNotActive,
  winnerIsWithdrawn,
  invalidWithdrawnPlayer,
}

/// Preview of a pending round's validation status and exact per-player deltas.
class RoundPreview {
  RoundPreview({
    required this.isValid,
    required this.stake,
    this.error,
    Map<String, int> deltas = const {},
    Set<String> willBeEliminatedIds = const {},
  })  : deltas = Map<String, int>.unmodifiable(deltas),
        willBeEliminatedIds = Set<String>.unmodifiable(willBeEliminatedIds);

  final bool isValid;
  final int stake;
  final RoundValidationError? error;
  final Map<String, int> deltas;
  final Set<String> willBeEliminatedIds;
}
