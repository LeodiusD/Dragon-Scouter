import 'character.dart';
import 'exclusion_group.dart';

class ConfigurationProfile {
  final String id;
  final String name;
  final String description;
  final int defaultPoints;
  final int maxCharactersPerTeam;
  final List<Character> characters;
  final List<ExclusionGroup> exclusionGroups;
  final bool isOriginal;

  const ConfigurationProfile({
    required this.id,
    required this.name,
    this.description = '',
    required this.defaultPoints,
    this.maxCharactersPerTeam = 5,
    required this.characters,
    this.exclusionGroups = const [],
    this.isOriginal = false,
  });

  ConfigurationProfile copyWith({
    String? id,
    String? name,
    String? description,
    int? defaultPoints,
    int? maxCharactersPerTeam,
    List<Character>? characters,
    List<ExclusionGroup>? exclusionGroups,
    bool? isOriginal,
  }) {
    return ConfigurationProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      defaultPoints: defaultPoints ?? this.defaultPoints,
      maxCharactersPerTeam: maxCharactersPerTeam ?? this.maxCharactersPerTeam,
      characters: characters ?? this.characters,
      exclusionGroups: exclusionGroups ?? this.exclusionGroups,
      isOriginal: isOriginal ?? this.isOriginal,
    );
  }

  factory ConfigurationProfile.fromJson(Map<String, dynamic> json) {
    return ConfigurationProfile(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      defaultPoints: json['defaultPoints'] as int,
      maxCharactersPerTeam: json['maxCharactersPerTeam'] as int? ?? 5,
      characters: (json['characters'] as List<dynamic>)
          .map(
            (character) =>
                Character.fromJson(character as Map<String, dynamic>),
          )
          .toList(),
      exclusionGroups: (json['exclusionGroups'] as List<dynamic>? ?? [])
          .map(
            (group) => ExclusionGroup.fromJson(group as Map<String, dynamic>),
          )
          .toList(),
      isOriginal: json['isOriginal'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'defaultPoints': defaultPoints,
      'maxCharactersPerTeam': maxCharactersPerTeam,
      'characters': characters.map((character) => character.toJson()).toList(),
      'exclusionGroups': exclusionGroups
          .map((group) => group.toJson())
          .toList(),
      'isOriginal': isOriginal,
    };
  }
}
