import '../../domain/entities/user_entity.dart';

class UserModel extends UserEntity {
  const UserModel({
    required super.id,
    required super.username,
    required super.role,
    super.level,
    super.parentId,
    super.permissions,
    super.accessToken,
    super.refreshToken,
  });

  factory UserModel.fromJson(
    Map<String, dynamic> json, {
    String? fallbackUsername,
  }) {
    final rawUsername = json['username']?.toString().trim();
    final role = json['role']?.toString() ?? '0';
    final level =
        _parseInt(json['level']) ?? ((role == '0' || role == 'admin') ? 0 : 1);
    final parentId = _parseInt(json['parentId']) ?? 0;
    final rawListRole = json['listRole'];
    final permissions = rawListRole is Map<String, dynamic>
        ? UserPermissions.fromJson(rawListRole)
        : (level <= 1
              ? const UserPermissions.full()
              : const UserPermissions());

    return UserModel(
      id: json['userId']?.toString() ?? json['id']?.toString() ?? '1',
      username: (rawUsername != null && rawUsername.isNotEmpty)
          ? rawUsername
          : (fallbackUsername ?? ''),
      role: role,
      level: level,
      parentId: parentId,
      permissions: permissions,
      accessToken: json['accessToken']?.toString() ?? '',
      refreshToken: json['refreshToken']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'role': role,
      'level': level,
      'parentId': parentId,
      'listRole': permissions.toJson(),
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }

  static int? _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value != null) return int.tryParse(value.toString().trim());
    return null;
  }
}
