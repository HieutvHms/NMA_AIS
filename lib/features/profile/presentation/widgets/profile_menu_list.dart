import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/commom/dia_logs/app_confirm_dialog.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/text_style.dart';
import 'package:ais/app/commom/buttons/app_button.dart';
import '../../../../core/config/app_config.dart';
import '../../../auth/domain/entities/user_entity.dart';
import '../../../auth/presentation/login/cubit/auth_cubit.dart';

class ProfileMenuList extends StatelessWidget {
  final UserEntity? user;

  const ProfileMenuList({super.key, this.user});

  void _showLogoutDialog(BuildContext context) {
    AppConfirmDialog.showLogout(
      context,
      onConfirm: () => context.read<AuthCubit>().logout(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _ProfileCard(
          children: [
            _ProfileMenuItem(
              svgPath: 'assets/icons/setting/ic_infomation.svg',
              label: 'Thông tin tài khoản',
              isFirst: true,
            ),
            Divider(
              height: 1,
              thickness: 1,
              indent: 52.w,
              endIndent: 14.w,
              color: AppColors.divider,
            ),
            _ProfileMenuItem(
              svgPath: 'assets/icons/setting/ic_version.svg',
              label: 'Phiên bản ứng dụng',
              value: AppConfig.appFullVersion,
              showChevron: false,
              isFirst: true,
              isLast: true,
              onTap: null,
            ),
            Divider(
              height: 1,
              thickness: 1,
              indent: 52.w,
              endIndent: 14.w,
              color: AppColors.divider,
            ),
            _ProfileMenuItem(
              svgPath: 'assets/icons/setting/ic_security.svg',
              label: 'Chính sách và bảo mật',
              showChevron: false,
              isFirst: true,
              isLast: true,
              onTap: null,
            ),
          ],
        ),
        SizedBox(height: 12.h),
        // 1. Nhóm Tính năng quản lý thiết bị & thành viên (ẩn/hiện theo cấp & listRole)
        if ((user?.canManageDevices ?? false) ||
            (user?.canManageMembers ?? false)) ...[
          _ProfileCard(
            children: [
              if (user?.canManageDevices ?? false)
                _ProfileMenuItem(
                  svgPath: 'assets/icons/device/ic_device.svg',
                  label: 'Quản lý trạm thu AIS',
                  isFirst: true,
                  isLast: !(user?.canManageMembers ?? false),
                  onTap: () => context.push(RouteNames.deviceManagement),
                ),
              if ((user?.canManageDevices ?? false) &&
                  (user?.canManageMembers ?? false))
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 52.w,
                  endIndent: 14.w,
                  color: AppColors.divider,
                ),
              if (user?.canManageMembers ?? false)
                _ProfileMenuItem(
                  svgPath: 'assets/icons/setting/ic_people.svg',
                  label: 'Quản lý thành viên',
                  isFirst: !(user?.canManageDevices ?? false),
                  isLast: true,
                  onTap: () => context.push(RouteNames.memberManagement),
                ),
            ],
          ),
          SizedBox(height: 12.h),
        ],

        // 3. Nhóm Thông tin ứng dụng
        _ProfileCard(
          children: [
            _ProfileMenuItem(
              svgPath: 'assets/icons/setting/ic_pass.svg',
              label: 'Đổi mật khẩu',
              isLast: true,
              onTap: () => context.push(RouteNames.changePassword),
            ),
          ],
        ),
        SizedBox(height: 24.h),

        // 4. Nút Đăng xuất
        AppButton(
          label: 'Đăng xuất',
          height: 46.h,
          borderRadius: 16.r,
          backgroundColor: AppColors.surface,
          textColor: AppColors.error,
          side: const BorderSide(color: AppColors.border),
          onPressed: () => _showLogoutDialog(context),
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final List<Widget> children;
  const _ProfileCard({required this.children});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16.r);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: radius,
        border: Border.all(color: AppColors.border, width: 1.0),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.08),
            blurRadius: 10.r,
            offset: Offset(0, 3.h),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Column(children: children),
      ),
    );
  }
}

class _ProfileMenuItem extends StatelessWidget {
  final String? svgPath;
  final IconData? icon;
  final String label;
  final String? value;
  final bool showChevron;
  final bool isFirst;
  final bool isLast;
  final VoidCallback? onTap;

  const _ProfileMenuItem({
    this.svgPath,
    this.icon,
    required this.label,
    this.value,
    this.showChevron = true,
    this.isFirst = false,
    this.isLast = false,
    this.onTap,
  }) : assert(
         svgPath != null || icon != null,
         'Phải cung cấp svgPath hoặc icon',
       );

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: AppColors.primary.withValues(alpha: 0.08),
        highlightColor: AppColors.primary.withValues(alpha: 0.04),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
          child: Row(
            children: [
              Container(
                width: 36.r,
                height: 36.r,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Center(
                  child: svgPath != null
                      ? SvgPicture.asset(
                          svgPath!,
                          width: 20.r,
                          height: 20.r,
                          colorFilter: const ColorFilter.mode(
                            AppColors.primary,
                            BlendMode.srcIn,
                          ),
                        )
                      : Icon(icon, size: 20.r, color: AppColors.primary),
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.s13w500(color: AppColors.textPrimary),
                ),
              ),
              if (value != null) ...[
                Text(
                  value!,
                  style: AppTextStyles.s13w500(color: AppColors.textSecondary),
                ),
                SizedBox(width: 6.w),
              ],
              if (showChevron)
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                  size: 22.r,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
