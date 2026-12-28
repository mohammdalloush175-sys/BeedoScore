/// Represents an individual player in a Beedo match.
class Player {
  const Player({
    required this.id,
    required this.name,
    required this.score,
  });

  final String id;
  final String name;
  final int score;

  bool get isActive => score > 0;
  bool get isEliminated => score <= 0;
  bool get isOnePointDanger => score == 1;

  Player copyWith({
    String? id,
    String? name,
    int? score,
  }) {
    return Player(
      id: id ?? this.id,
      name: name ?? this.name,
      score: score ?? this.score,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'score': score,
      };

  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      id: json['id'] as String,
      name: json['name'] as String,
      score: (json['score'] as num).toInt(),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Player &&
        other.id == id &&
        other.name == name &&
        other.score == score;
  }

  @override
  int get hashCode => Object.hash(id, name, score);

  @override
  String toString() => 'Player(id: $id, name: $name, score: $score)';
}
