class ExclusionGroup {
  final String id;
  final String name;
  final String description;
  final Set<String> characterIds;

  const ExclusionGroup({
    required this.id,
    required this.name,
    this.description = '',
    this.characterIds = const {},
  });

  ExclusionGroup copyWith({
    String? id,
    String? name,
    String? description,
    Set<String>? characterIds,
  }) {
    return ExclusionGroup(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      characterIds: characterIds ?? this.characterIds,
    );
  }

  factory ExclusionGroup.fromJson(Map<String, dynamic> json) {
    return ExclusionGroup(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      characterIds: Set<String>.from(json['characterIds'] ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'characterIds': characterIds.toList(),
    };
  }
}
