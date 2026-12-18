import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../domain/entities/member_permissions.dart';
import 'member_form_section_header.dart';

/// Khu vực `QUYỀN THIẾT BỊ` dành cho tài khoản Level 2 (khi Level 1 tạo/chỉnh sửa).
class MemberPermissionSection extends StatelessWidget {
  final MemberPermissions permissions;
  final ValueChanged<MemberPermissions> onChanged;

  const MemberPermissionSection({
    super.key,
    required this.permissions,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final items = <_PermissionItemData>[
      _PermissionItemData(
        icon: Icons.devices_other_rounded,
        title: 'Quản lý thiết bị',
        description: 'Thêm, sửa và xóa trạm thu AIS',
        value: permissions.manageDevice,
        onChanged: (value) => onChanged(
          permissions.copyWith(manageUser: false, manageDevice: value),
        ),
      ),
      _PermissionItemData(
        icon: Icons.settings_input_antenna_rounded,
        title: 'Cấu hình 4G',
        description: 'Chỉnh sửa thông số thiết bị 4G',
        value: permissions.config4G,
        onChanged: (value) =>
            onChanged(permissions.copyWith(manageUser: false, config4G: value)),
      ),
      _PermissionItemData(
        icon: Icons.tune_rounded,
        title: 'Cấu hình AIS',
        description: 'Chỉnh sửa thông số AIS thật & AIS ảo',
        value: permissions.configAIS,
        onChanged: (value) => onChanged(
          permissions.copyWith(manageUser: false, configAIS: value),
        ),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const MemberFormSectionHeader(title: 'Cấp quyền', isRequired: false),
        SizedBox(height: 10.h),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: const Color(0xFFD8E2EE)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++) ...[
                _PermissionToggleTile(item: items[i]),
                if (i < items.length - 1)
                  const Divider(height: 1, color: AppColors.divider),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PermissionItemData {
  final IconData icon;
  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PermissionItemData({
    required this.icon,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });
}

class _PermissionToggleTile extends StatelessWidget {
  final _PermissionItemData item;

  const _PermissionToggleTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final isActive = item.value;

    return Material(
      color: AppColors.surface,
      child: InkWell(
        onTap: () => item.onChanged(!isActive),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 11.h),
          child: Row(
            children: [
              Container(
                width: 38.r,
                height: 38.r,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF3FA),
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: const Color(0xFFDCE6F4)),
                ),
                alignment: Alignment.center,
                child: Icon(item.icon, size: 20.r, color: AppColors.primary),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: AppTextStyles.s14w600(
                        color: AppColors.textPrimary,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      item.description,
                      style: AppTextStyles.s12w400(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 8.w),
              Transform.scale(
                scale: 0.88,
                alignment: Alignment.centerRight,
                child: Switch(
                  value: isActive,
                  onChanged: item.onChanged,
                  activeThumbColor: Colors.white,
                  activeTrackColor: AppColors.primary,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: AppColors.borderDark,
                  trackOutlineColor: const WidgetStatePropertyAll(
                    Colors.transparent,
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
