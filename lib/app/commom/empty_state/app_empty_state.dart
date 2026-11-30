import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/constants/app_assets.dart';
import '../../theme/app_colors.dart';
import '../../theme/text_style.dart';

/// Widget trạng thái trống có thể tái sử dụng trên toàn ứng dụng.
///
/// - Dùng [AppEmptyState] cho vùng tĩnh (Card, BottomSheet, Dialog...).
/// - Dùng [AppEmptyState.scrollable] (hoặc `scrollable: true`) khi đặt bên trong
///   `RefreshIndicator` để vẫn kéo làm mới được và tự căn giữa theo chiều cao.
/// - Dùng [AppEmptyState.noData] / [AppEmptyState.noResult] để khởi tạo nhanh
class AppEmptyState extends StatelessWidget {
  final IconData? icon;
  final String? svgAsset;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color? iconColor;
  final double? iconSize;
  final bool scrollable;

  const AppEmptyState({
    super.key,
    this.icon,
    this.svgAsset,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.iconColor,
    this.iconSize,
    this.scrollable = false,
  }) : assert(icon != null || svgAsset != null);

  const AppEmptyState.scrollable({
    super.key,
    this.icon,
    this.svgAsset,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.iconColor,
    this.iconSize,
  }) : scrollable = true,
       assert(icon != null || svgAsset != null);

  const AppEmptyState.noData({
    super.key,
    required String entityName,
    this.icon = Icons.inbox_outlined,
    this.svgAsset = AppAssets.deviceEmptyIcon,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.iconColor,
    this.iconSize,
    this.scrollable = false,
  }) : title = 'Chưa có $entityName nào';

  const AppEmptyState.noResult({
    super.key,
    required String entityName,
    this.icon = Icons.search_off_rounded,
    this.svgAsset = AppAssets.deviceEmptyIcon,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.iconColor,
    this.iconSize,
    this.scrollable = false,
  }) : title = 'Không tìm thấy $entityName';

  Widget _buildIcon() {
    final size = iconSize ?? 52.r;
    if (svgAsset != null) {
      return SvgPicture.asset(
        svgAsset!,
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(
          iconColor ?? const Color(0xFF94A3B8),
          BlendMode.srcIn,
        ),
      );
    }
    return Icon(icon, size: size, color: iconColor ?? const Color(0xFFCBD5E1));
  }

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildIcon(),
          SizedBox(height: 12.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.s16w600(color: AppColors.textPrimary),
          ),
          if (subtitle != null && subtitle!.isNotEmpty) ...[
            SizedBox(height: 6.h),
            Text(
              subtitle!,
              textAlign: TextAlign.center,
              style: AppTextStyles.s13w400(color: AppColors.textSecondary),
            ),
          ],
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: 12.h),
            TextButton(
              onPressed: onAction,
              child: Text(
                actionLabel!,
                style: AppTextStyles.s13w600(color: AppColors.primary),
              ),
            ),
          ],
        ],
      ),
    );

    if (!scrollable) {
      return Center(child: content);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(child: content),
          ),
        );
      },
    );
  }
}
