import 'character.dart';

class PlayerTeam {
  final String id;
  final String name;
  final int initialPoints;
  final List<Character> characters;
  final bool isFinished;

  const PlayerTeam({
    required this.id,
    required this.name,
    required this.initialPoints,
    this.characters = const [],
    this.isFinished = false,
  });

  int get usedPoints {
    return characters.fold(0, (total, character) {
      return total + character.points;
    });
  }

  int get remainingPoints => initialPoints - usedPoints;

  bool get isFull => characters.length >= 5;

  PlayerTeam copyWith({
    String? id,
    String? name,
    int? initialPoints,
    List<Character>? characters,
    bool? isFinished,
  }) {
    return PlayerTeam(
      id: id ?? this.id,
      name: name ?? this.name,
      initialPoints: initialPoints ?? this.initialPoints,
      characters: characters ?? this.characters,
      isFinished: isFinished ?? this.isFinished,
    );
  }

  factory PlayerTeam.fromJson(Map<String, dynamic> json) {
    return PlayerTeam(
      id: json['id'] as String,
      name: json['name'] as String,
      initialPoints: json['initialPoints'] as int,
      characters: (json['characters'] as List<dynamic>? ?? [])
          .map(
            (character) =>
                Character.fromJson(character as Map<String, dynamic>),
          )
          .toList(),
      isFinished: json['isFinished'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'initialPoints': initialPoints,
      'characters': characters.map((character) => character.toJson()).toList(),
      'isFinished': isFinished,
    };
  }
}
