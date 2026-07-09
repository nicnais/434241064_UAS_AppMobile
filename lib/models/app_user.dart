enum UserRole { admin, helpdesk, user }

extension UserRoleText on UserRole {
  String get label => switch (this) {
        UserRole.admin => 'Admin',
        UserRole.helpdesk => 'Helpdesk',
        UserRole.user => 'Pengguna',
      };
}

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.username,
    required this.email,
    required this.role,
    this.isActive = true,
  });

  final String id;
  final String name;
  final String username;
  final String email;
  final UserRole role;
  final bool isActive;

  bool get canManageAssignedTickets =>
      role == UserRole.helpdesk || role == UserRole.admin;

  bool get canManageAllTickets => role == UserRole.admin;

  AppUser copyWith({
    String? id,
    String? name,
    String? username,
    String? email,
    UserRole? role,
    bool? isActive,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email ?? this.email,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
    );
  }
}
