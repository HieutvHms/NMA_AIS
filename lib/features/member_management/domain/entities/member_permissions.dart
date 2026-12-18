import 'package:equatable/equatable.dart';

/// Quyền chi tiết `listRole` cấp cho tài khoản thành viên.
///
/// - Admin (level 0) tạo Level 1: mặc định toàn quyền (`MemberPermissions.full()`).
/// - Level 1 tạo/chỉnh sửa Level 2: chọn 3 quyền `manageDevice`, `config4G`, `configAIS`
///   (`manageUser` luôn là `false` vì Level 2 không được quản lý tài khoản).
class MemberPermissions extends Equatable {
  final bool manageUser;
  final bool manageDevice;
  final bool config4G;
  final bool configAIS;

  const MemberPermissions({
    this.manageUser = false,
    this.manageDevice = false,
    this.config4G = false,
    this.configAIS = false,
  });

  const MemberPermissions.full()
    : manageUser = true,
      manageDevice = true,
      config4G = true,
      configAIS = true;

  factory MemberPermissions.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const MemberPermissions();
    return MemberPermissions(
      manageUser: json['manageUser'] == true,
      manageDevice: json['manageDevice'] == true,
      config4G: json['config4G'] == true,
      configAIS: json['configAIS'] == true,
    );
  }

  Map<String, dynamic> toJson({bool forceDisableManageUser = false}) {
    return {
      'manageUser': forceDisableManageUser ? false : manageUser,
      'manageDevice': manageDevice,
      'config4G': config4G,
      'configAIS': configAIS,
    };
  }

  bool get hasAny => manageUser || manageDevice || config4G || configAIS;

  int get selectedCount {
    var count = 0;
    if (manageDevice) count++;
    if (config4G) count++;
    if (configAIS) count++;
    return count;
  }

  MemberPermissions copyWith({
    bool? manageUser,
    bool? manageDevice,
    bool? config4G,
    bool? configAIS,
  }) {
    return MemberPermissions(
      manageUser: manageUser ?? this.manageUser,
      manageDevice: manageDevice ?? this.manageDevice,
      config4G: config4G ?? this.config4G,
      configAIS: configAIS ?? this.configAIS,
    );
  }

  @override
  List<Object?> get props => [manageUser, manageDevice, config4G, configAIS];
}
