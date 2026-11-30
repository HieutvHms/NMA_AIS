import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';

/// Card gom nhóm thông số có thể thu gọn/mở rộng.
class ConfigAccordionCard extends StatelessWidget {
  final String title;
  final String? badgeText;
  final Widget? trailingTitleWidget;
  final bool isExpanded;
  final VoidCallback onToggle;
  final Widget child;

  const ConfigAccordionCard({
    super.key,
    required this.title,
    this.badgeText,
    this.trailingTitleWidget,
    required this.isExpanded,
    required this.onToggle,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
        border: Border.all(color: AppColors.borderDark),
        boxShadow: [
          BoxShadow(
            color: AppColors.textBlack.withValues(alpha: 0.1),
            blurRadius: 8.r,
            offset: Offset(0, 2.h),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: onToggle,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 13.h),
              child: Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.s14w600(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        if (badgeText != null) ...[
                          SizedBox(width: 8.w),
                          Text(
                            badgeText!,
                            style: AppTextStyles.s12w400(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                        if (trailingTitleWidget != null) ...[
                          SizedBox(width: 6.w),
                          trailingTitleWidget!,
                        ],
                      ],
                    ),
                  ),
                  SizedBox(width: 8.w),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20.r,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Giữ child luôn mounted trong AnimatedCrossFade để Form.validate()
          // kiểm tra được toàn bộ trường ngay cả khi section đang thu gọn.
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity, height: 0),
            secondChild: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Divider(height: 1, color: AppColors.divider),
                Padding(
                  padding: EdgeInsets.fromLTRB(14.w, 12.h, 14.w, 14.h),
                  child: child,
                ),
              ],
            ),
            crossFadeState: isExpanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 200),
          ),
        ],
      ),
    );
  }
}
