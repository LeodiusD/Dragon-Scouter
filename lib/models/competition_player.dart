class CompetitionPlayer {
  final String id;
  final String name;
  final int wins;

  const CompetitionPlayer({
    required this.id,
    required this.name,
    this.wins = 0,
  });

  CompetitionPlayer copyWith({String? name, int? wins}) {
    return CompetitionPlayer(
      id: id,
      name: name ?? this.name,
      wins: wins ?? this.wins,
    );
  }

  factory CompetitionPlayer.fromJson(Map<String, dynamic> json) {
    return CompetitionPlayer(
      id: json['id'] as String,
      name: json['name'] as String,
      wins: json['wins'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'wins': wins};
}
