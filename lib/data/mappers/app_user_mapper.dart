import '../../models/app_user.dart';

/// Konversi [AppUser] ke/dari JSON yang dikirim/diterima dari REST API.
extension AppUserMapper on AppUser {
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'username': username,
      'email': email,
      'role': role.name,
      'isActive': isActive,
    };
  }
}

AppUser appUserFromJson(Map<String, dynamic> json) {
  return AppUser(
    id: json['id'] as String,
    name: json['name'] as String,
    username: json['username'] as String,
    email: json['email'] as String,
    role: _roleFromString(json['role'] as String),
    isActive: json['isActive'] as bool? ?? true,
  );
}

UserRole _roleFromString(String value) {
  return UserRole.values.firstWhere(
    (item) => item.name == value,
    orElse: () => UserRole.user,
  );
}
