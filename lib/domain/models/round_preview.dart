enum RoundValidationError {
  matchAlreadyFinished,
  notEnoughActivePlayers,
  noWinnerSelected,
  winnerNotActive,
  winnerIsWithdrawn,
  invalidWithdrawnPlayer,
  invalidBlindPlayer,
}

/// Preview of a pending round's validation status and exact per-player deltas.
class RoundPreview {
  RoundPreview({
    required this.isValid,
    required this.stake,
    this.error,
    Map<String, int> deltas = const {},
    Set<String> willBeEliminatedIds = const {},
    Set<String> penalizedWithdrawnIds = const {},
  })  : deltas = Map<String, int>.unmodifiable(deltas),
        willBeEliminatedIds = Set<String>.unmodifiable(willBeEliminatedIds),
        penalizedWithdrawnIds =
            Set<String>.unmodifiable(penalizedWithdrawnIds);

  final bool isValid;
  final int stake;
  final RoundValidationError? error;
  final Map<String, int> deltas;
  final Set<String> willBeEliminatedIds;
  final Set<String> penalizedWithdrawnIds;
}
