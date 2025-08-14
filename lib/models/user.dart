// user.dart

enum UserRole { admin, technician, employee, manager, other }

class User {
  final int id;
  final String email;
  final String firstName;
  final String lastName;
  final String? phoneNumber;
  final UserRole role;
  final bool active;
  final DateTime createdAt;

  const User({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phoneNumber,
    required this.role,
    required this.active,
    required this.createdAt,
  });

  // ---------- Helpers ----------
  static DateTime? _parseDateNullable(dynamic v) {
    if (v == null) return null;
    if (v is int) return DateTime.fromMillisecondsSinceEpoch(v);
    return DateTime.tryParse(v.toString());
  }

  static DateTime _parseDateOrNow(dynamic v) =>
      _parseDateNullable(v) ?? DateTime.now();

  static int _toInt(dynamic v) {
    if (v is int) return v;
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  static String _toString(dynamic v) => (v ?? '').toString();
  static String? _toStringOpt(dynamic v) => v?.toString();

  static UserRole _roleFrom(dynamic v) {
    final s = (v ?? '').toString().toUpperCase();
    switch (s) {
      case 'ADMIN':
        return UserRole.admin;
      case 'TECHNICIAN':
        return UserRole.technician;
      case 'EMPLOYEE':
        return UserRole.employee;
      case 'MANAGER':
        return UserRole.manager;
      default:
        return UserRole.other;
    }
  }

  static String roleToApi(UserRole r) {
    switch (r) {
      case UserRole.admin:
        return 'ADMIN';
      case UserRole.technician:
        return 'TECHNICIAN';
      case UserRole.employee:
        return 'EMPLOYEE';
      case UserRole.manager:
        return 'MANAGER';
      case UserRole.other:
        return 'OTHER';
    }
  }

  // ---------- JSON ----------
  factory User.fromJson(Map<String, dynamic> json) {
    dynamic pick(List<String> keys) {
      for (final k in keys) {
        if (json.containsKey(k)) return json[k];
      }
      return null;
    }

    return User(
      id: _toInt(pick(['id'])),
      email: _toString(pick(['email'])),
      firstName: _toString(pick(['firstName', 'first_name'])),
      lastName: _toString(pick(['lastName', 'last_name'])),
      phoneNumber: _toStringOpt(
          pick(['phoneNumber', 'phone_number', 'phone'])),
      role: _roleFrom(pick(['role'])),
      active: (pick(['active', 'is_active']) ?? true) == true,
      createdAt: _parseDateOrNow(pick(['createdAt', 'created_at'])),
    );
  }

  Map<String, dynamic> toJson({bool snakeCase = false}) {
    String k(String camel, String snake) => snakeCase ? snake : camel;
    return {
      'id': id,
      'email': email,
      k('firstName', 'first_name'): firstName,
      k('lastName', 'last_name'): lastName,
      k('phoneNumber', 'phone_number'): phoneNumber,
      'role': roleToApi(role),
      k('active', 'is_active'): active,
      k('createdAt', 'created_at'): createdAt.toIso8601String(),
    };
  }

  // ---------- Ergonomics ----------
  String get fullName =>
      [firstName, lastName].where((s) => s.isNotEmpty).join(' ').trim();

  String get initials {
    final f = firstName.isNotEmpty ? firstName[0].toUpperCase() : '';
    final l = lastName.isNotEmpty ? lastName[0].toUpperCase() : '';
    final combined = f + l;
    return combined.isNotEmpty
        ? combined
        : (email.isNotEmpty ? email[0].toUpperCase() : '?');
  }

  bool get isAdmin => role == UserRole.admin;
  bool get isTechnician => role == UserRole.technician;
  bool get isEmployee => role == UserRole.employee;
  bool get isManager => role == UserRole.manager;

  User copyWith({
    int? id,
    String? email,
    String? firstName,
    String? lastName,
    String? phoneNumber,
    UserRole? role,
    bool? active,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      role: role ?? this.role,
      active: active ?? this.active,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() =>
      'User(id: $id, name: $fullName, role: ${roleToApi(role)}, active: $active)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is User &&
              runtimeType == other.runtimeType &&
              id == other.id &&
              email == other.email &&
              firstName == other.firstName &&
              lastName == other.lastName &&
              phoneNumber == other.phoneNumber &&
              role == other.role &&
              active == other.active &&
              createdAt == other.createdAt;

  @override
  int get hashCode =>
      id.hashCode ^
      email.hashCode ^
      firstName.hashCode ^
      lastName.hashCode ^
      (phoneNumber?.hashCode ?? 0) ^
      role.hashCode ^
      active.hashCode ^
      createdAt.hashCode;
}
