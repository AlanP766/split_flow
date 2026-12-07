enum UserRole { member, organizer, admin }

extension UserRoleX on UserRole {
  String get label {
    switch (this) {
      case UserRole.member:
        return 'Miembro';
      case UserRole.organizer:
        return 'Organizador';
      case UserRole.admin:
        return 'Administrador';
    }
  }
}

class AppUser {
  final String id;
  String name;
  String email;
  String password;
  UserRole role;
  bool guest; // integrante sin cuenta en la app
  bool blocked; // bloqueado por el administrador
  String blockReason;
  bool notificationsOn; // avisos push y actividad dentro de la app
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    this.password = '',
    this.role = UserRole.member,
    this.guest = false,
    this.blocked = false,
    this.blockReason = '',
    this.notificationsOn = true,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
