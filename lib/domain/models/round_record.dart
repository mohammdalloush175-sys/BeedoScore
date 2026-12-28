/// Immutable audit record of a completed round for history display and undo.
class RoundRecord {
  RoundRecord({
    required this.roundNumber,
    required this.winnerId,
    required List<String> withdrawnIds,
    required this.isDoubled,
    required this.previousLastWinnerId,
    required Map<String, int> deltas,
    List<String> eliminatedInRoundIds = const [],
  })  : withdrawnIds = List<String>.unmodifiable(withdrawnIds),
        deltas = Map<String, int>.unmodifiable(deltas),
        eliminatedInRoundIds = List<String>.unmodifiable(eliminatedInRoundIds);

  final int roundNumber;
  final String winnerId;
  final List<String> withdrawnIds;
  final bool isDoubled;
  final String? previousLastWinnerId;
  final Map<String, int> deltas;
  final List<String> eliminatedInRoundIds;

  int get stake => isDoubled ? 2 : 1;

  Map<String, dynamic> toJson() => {
        'roundNumber': roundNumber,
        'winnerId': winnerId,
        'withdrawnIds': withdrawnIds,
        'isDoubled': isDoubled,
        'previousLastWinnerId': previousLastWinnerId,
        'deltas': deltas,
        'eliminatedInRoundIds': eliminatedInRoundIds,
      };

  factory RoundRecord.fromJson(Map<String, dynamic> json) {
    final rawDeltas = json['deltas'] as Map<String, dynamic>;
    return RoundRecord(
      roundNumber: (json['roundNumber'] as num).toInt(),
      winnerId: json['winnerId'] as String,
      withdrawnIds: (json['withdrawnIds'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      isDoubled: json['isDoubled'] as bool,
      previousLastWinnerId: json['previousLastWinnerId'] as String?,
      deltas: rawDeltas.map(
        (key, value) => MapEntry(key, (value as num).toInt()),
      ),
      eliminatedInRoundIds:
          (json['eliminatedInRoundIds'] as List<dynamic>? ?? const [])
              .map((e) => e as String)
              .toList(),
    );
  }
}
