
class UserDeck {
  final String id;
  final String name;
  final String description;
  final DateTime createdAt;

  const UserDeck({
    required this.id,
    required this.name,
    required this.description,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory UserDeck.fromMap(Map<String, dynamic> map) {
    return UserDeck(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ??
          DateTime.now(),
    );
  }

  UserDeck copyWith({
    String? name,
    String? description,
  }) {
    return UserDeck(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      createdAt: createdAt,
    );
  }
}
