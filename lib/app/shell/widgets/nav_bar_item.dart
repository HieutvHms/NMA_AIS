import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../theme/app_colors.dart';
import '../../theme/text_style.dart';

class NavBarItemData {
  final String path;
  final String label;
  final IconData? icon;
  final IconData? activeIcon;
  final String? svgPath;
  final String? activeSvgPath;

  const NavBarItemData({
    required this.path,
    required this.label,
    this.icon,
    this.activeIcon,
    this.svgPath,
    this.activeSvgPath,
  });
}

class NavBarItem extends StatelessWidget {
  final NavBarItemData item;
  final bool isSelected;
  final VoidCallback onTap;

  const NavBarItem({
    super.key,
    required this.item,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.textSecondary;
    final svgAsset = isSelected
        ? (item.activeSvgPath ?? item.svgPath)
        : item.svgPath;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20.r),
        splashColor: AppColors.primary.withValues(alpha: 0.08),
        highlightColor: Colors.transparent,
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              svgAsset != null
                  ? SvgPicture.asset(
                      svgAsset,
                      width: 21.r,
                      height: 21.r,
                      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                    )
                  : Icon(
                      isSelected ? item.activeIcon : item.icon,
                      color: color,
                      size: 21.r,
                    ),
              SizedBox(height: 3.h),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: isSelected
                    ? AppTextStyles.s10w600(color: color)
                    : AppTextStyles.s10w500(color: color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
