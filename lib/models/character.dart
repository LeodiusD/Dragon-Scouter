class Character {
  final String id;
  final String name;
  final String imagePath;
  final int points;
  final Set<String> exclusionGroupIds;
  final bool isAvailable;

  const Character({
    required this.id,
    required this.name,
    required this.imagePath,
    required this.points,
    this.exclusionGroupIds = const {},
    this.isAvailable = true,
  });

  Character copyWith({
    String? id,
    String? name,
    String? imagePath,
    int? points,
    Set<String>? exclusionGroupIds,
    bool? isAvailable,
  }) {
    return Character(
      id: id ?? this.id,
      name: name ?? this.name,
      imagePath: imagePath ?? this.imagePath,
      points: points ?? this.points,
      exclusionGroupIds: exclusionGroupIds ?? this.exclusionGroupIds,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  factory Character.fromJson(Map<String, dynamic> json) {
    return Character(
      id: json['id'] as String,
      name: json['name'] as String,
      imagePath: json['imagePath'] as String,
      points: json['points'] as int,
      exclusionGroupIds: Set<String>.from(json['exclusionGroupIds'] ?? []),
      isAvailable: json['isAvailable'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'imagePath': imagePath,
      'points': points,
      'exclusionGroupIds': exclusionGroupIds.toList(),
      'isAvailable': isAvailable,
    };
  }
}
