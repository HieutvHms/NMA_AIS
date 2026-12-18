import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../../../core/constants/app_assets.dart';

class DeviceDetailAppBar extends StatelessWidget
    implements PreferredSizeWidget {
  final VoidCallback onBack;
  final VoidCallback? onConfigTap;

  const DeviceDetailAppBar({
    super.key,
    required this.onBack,
    this.onConfigTap,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.background,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios,
          size: 18,
          color: AppColors.textAppbar,
        ),
        onPressed: onBack,
      ),
      title: Text(
        'Chi tiết thiết bị',
        style: AppTextStyles.s16w600(color: AppColors.textAppbar),
      ),
      actions: [
        if (onConfigTap != null)
          IconButton(
            tooltip: 'Cấu hình thiết bị',
            icon: SvgPicture.asset(
              AppAssets.deviceDetailConfig,
              width: 25.r,
              height: 25.r,
              colorFilter: const ColorFilter.mode(
                AppColors.textAppbar,
                BlendMode.srcIn,
              ),
            ),
            onPressed: onConfigTap,
          ),
      ],
      shape: const Border(
        bottom: BorderSide(color: AppColors.border, width: 1),
      ),
    );
  }
}
