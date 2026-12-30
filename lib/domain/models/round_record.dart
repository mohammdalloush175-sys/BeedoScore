/// Immutable audit record of a completed round for history display and undo.
class RoundRecord {
  RoundRecord({
    required this.roundNumber,
    required this.winnerId,
    required List<String> withdrawnIds,
    List<String> blindIds = const [],
    List<String> penalizedWithdrawnIds = const [],
    required this.isDoubled,
    required this.previousLastWinnerId,
    this.dealerId,
    required Map<String, int> deltas,
    List<String> eliminatedInRoundIds = const [],
  })  : withdrawnIds = List<String>.unmodifiable(withdrawnIds),
        blindIds = List<String>.unmodifiable(blindIds),
        penalizedWithdrawnIds =
            List<String>.unmodifiable(penalizedWithdrawnIds),
        deltas = Map<String, int>.unmodifiable(deltas),
        eliminatedInRoundIds = List<String>.unmodifiable(eliminatedInRoundIds);

  final int roundNumber;
  final String winnerId;
  final List<String> withdrawnIds;
  final List<String> blindIds;
  final List<String> penalizedWithdrawnIds;
  final bool isDoubled;
  final String? previousLastWinnerId;
  final String? dealerId;
  final Map<String, int> deltas;
  final List<String> eliminatedInRoundIds;

  int get stake => isDoubled ? 2 : 1;

  Map<String, dynamic> toJson() => {
        'roundNumber': roundNumber,
        'winnerId': winnerId,
        'withdrawnIds': withdrawnIds,
        'blindIds': blindIds,
        'penalizedWithdrawnIds': penalizedWithdrawnIds,
        'isDoubled': isDoubled,
        'previousLastWinnerId': previousLastWinnerId,
        'dealerId': dealerId,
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
      blindIds: (json['blindIds'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(),
      penalizedWithdrawnIds:
          (json['penalizedWithdrawnIds'] as List<dynamic>? ?? const [])
              .map((e) => e as String)
              .toList(),
      isDoubled: json['isDoubled'] as bool,
      previousLastWinnerId: json['previousLastWinnerId'] as String?,
      dealerId: json['dealerId'] as String?,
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
