// department.dart
class Department {
  final int id;
  final String name;
  final String? description;
  final String? location;
  final DateTime createdAt;

  const Department({
    required this.id,
    required this.name,
    this.description,
    this.location,
    required this.createdAt,
  });

  factory Department.fromJson(Map<String, dynamic> json) {
    DateTime _parseDate(dynamic v) {
      if (v == null) return DateTime.now();
      if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
      return DateTime.parse(v.toString());
    }

    String _s(dynamic v) => (v ?? '').toString();

    return Department(
      id: (json['id'] ?? 0) is String
          ? int.tryParse(json['id']) ?? 0
          : (json['id'] ?? 0) as int,
      name: _s(json['name']),
      description: json['description']?.toString(),
      location: json['location']?.toString(),
      createdAt: _parseDate(json['createdAt'] ?? json['created_at']),
    );
  }

  Map<String, dynamic> toJson({bool snakeCase = false}) {
    return {
      snakeCase ? 'id' : 'id': id,
      snakeCase ? 'name' : 'name': name,
      snakeCase ? 'description' : 'description': description,
      snakeCase ? 'location' : 'location': location,
      (snakeCase ? 'created_at' : 'createdAt'): createdAt.toIso8601String(),
    };
  }

  Department copyWith({
    int? id,
    String? name,
    String? description,
    String? location,
    DateTime? createdAt,
  }) =>
      Department(
        id: id ?? this.id,
        name: name ?? this.name,
        description: description ?? this.description,
        location: location ?? this.location,
        createdAt: createdAt ?? this.createdAt,
      );

  @override
  String toString() =>
      'Department(id: $id, name: $name, location: $location)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is Department &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              name == other.name &&
              description == other.description &&
              location == other.location &&
              createdAt == other.createdAt;

  @override
  int get hashCode =>
      id.hashCode ^
      name.hashCode ^
      (description?.hashCode ?? 0) ^
      (location?.hashCode ?? 0) ^
      createdAt.hashCode;
}
