import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../core/constants/app_assets.dart';
import '../../theme/app_colors.dart';
import '../../theme/text_style.dart';

class AppNetworkErrorState extends StatelessWidget {
  final String title;
  final String? message;
  final String retryLabel;
  final VoidCallback? onRetry;
  final Future<void> Function()? onRefresh;
  final bool scrollable;
  final Color? iconColor;
  final double? iconSize;

  const AppNetworkErrorState({
    super.key,
    this.title = 'Không có kết nối mạng',
    this.message,
    this.retryLabel = 'Thử lại',
    this.onRetry,
    this.onRefresh,
    this.scrollable = false,
    this.iconColor,
    this.iconSize,
  });

  @override
  Widget build(BuildContext context) {
    final displayMessage = (message ?? '').trim().isNotEmpty
        ? message!.trim()
        : 'Vui lòng kiểm tra lại kết nối';
    final size = iconSize ?? 52.r;

    final content = Padding(
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 24.h),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            AppAssets.noWifiIcon,
            width: size,
            height: size,
            colorFilter: ColorFilter.mode(
              iconColor ?? const Color(0xFF94A3B8),
              BlendMode.srcIn,
            ),
          ),
          SizedBox(height: 12.h),
          Text(
            title,
            textAlign: TextAlign.center,
            style: AppTextStyles.s16w600(color: AppColors.textPrimary),
          ),
          SizedBox(height: 6.h),
          Text(
            displayMessage,
            textAlign: TextAlign.center,
            style: AppTextStyles.s13w400(color: AppColors.textSecondary),
          ),
          if (onRetry != null) ...[
            SizedBox(height: 16.h),
            ElevatedButton.icon(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 10.h),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
              ),
              icon: Icon(Icons.refresh_rounded, size: 18.r),
              label: Text(
                retryLabel,
                style: AppTextStyles.s14w500(color: Colors.white),
              ),
            ),
          ],
        ],
      ),
    );

    if (onRefresh == null && !scrollable) {
      return Center(child: content);
    }

    final scrollableBody = LayoutBuilder(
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

    if (onRefresh != null) {
      return RefreshIndicator.adaptive(
        onRefresh: onRefresh!,
        child: scrollableBody,
      );
    }

    return scrollableBody;
  }
}
