import 'package:equatable/equatable.dart';

/// Bộ quyền chi tiết `listRole` trả về từ BE khi đăng nhập / truy vấn user.
class UserPermissions extends Equatable {
  final bool manageUser;
  final bool manageDevice;
  final bool config4G;
  final bool configAIS;

  const UserPermissions({
    this.manageUser = false,
    this.manageDevice = false,
    this.config4G = false,
    this.configAIS = false,
  });

  const UserPermissions.full()
    : manageUser = true,
      manageDevice = true,
      config4G = true,
      configAIS = true;

  factory UserPermissions.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const UserPermissions();
    return UserPermissions(
      manageUser: json['manageUser'] == true,
      manageDevice: json['manageDevice'] == true,
      config4G: json['config4G'] == true,
      configAIS: json['configAIS'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'manageUser': manageUser,
      'manageDevice': manageDevice,
      'config4G': config4G,
      'configAIS': configAIS,
    };
  }

  @override
  List<Object?> get props => [manageUser, manageDevice, config4G, configAIS];
}

class UserEntity extends Equatable {
  final String id;
  final String username;
  final String role;
  final int level;
  final int parentId;
  final UserPermissions permissions;
  final String? accessToken;
  final String? refreshToken;

  const UserEntity({
    required this.id,
    required this.username,
    required this.role,
    this.level = 0,
    this.parentId = 0,
    this.permissions = const UserPermissions.full(),
    this.accessToken,
    this.refreshToken,
  });

  /// Admin: role = 0 hoặc level = 0 -> toàn quyền.
  bool get isAdmin => role == 'admin' || role == '0' || level == 0;

  /// Tài khoản Level 1 do Admin tạo -> mặc định đủ quyền và được tạo/phân quyền Level 2.
  bool get isLevel1 => !isAdmin && level == 1;

  /// Tài khoản Level 2 do Level 1 tạo -> không được tạo tài khoản, ẩn/hiện theo `listRole`.
  bool get isLevel2 => !isAdmin && level >= 2;

  /// Admin và Level 1 được quản lý thành viên; Level 2 luôn ẩn.
  bool get canManageMembers => isAdmin || isLevel1;

  /// Quyền quản lý trạm thu AIS (Device Management).
  bool get canManageDevices => isAdmin || isLevel1 || permissions.manageDevice;

  /// Quyền cấu hình thiết bị 4G.
  bool get canConfig4G => isAdmin || isLevel1 || permissions.config4G;

  /// Quyền cấu hình thiết bị AIS (AIS thật & AIS ảo).
  bool get canConfigAIS => isAdmin || isLevel1 || permissions.configAIS;

  /// Có ít nhất 1 quyền cấu hình (4G hoặc AIS).
  bool get canConfigureDevices => canConfig4G || canConfigAIS;

  /// userId dùng để lấy danh sách thiết bị (Level 2 lấy theo parentId của tài khoản cha).
  int get effectiveDeviceOwnerUserId {
    if (isLevel2 && parentId > 0) return parentId;
    return int.tryParse(id) ?? 0;
  }

  @override
  List<Object?> get props => [
    id,
    username,
    role,
    level,
    parentId,
    permissions,
    accessToken,
    refreshToken,
  ];
}
