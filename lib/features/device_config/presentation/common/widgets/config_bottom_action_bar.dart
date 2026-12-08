import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/commom/buttons/app_button.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';

// Thanh hành động ở cuối danh sách cấu hình (`Hoàn tác` | `Lưu cấu hình` / `Lưu & Gửi`).
class ConfigBottomActionBar extends StatelessWidget {
  final String primaryLabel;
  final bool canSubmit;
  final bool canRevert;
  final bool isSubmitting;
  final VoidCallback? onRevert;
  final VoidCallback onSubmit;

  const ConfigBottomActionBar({
    super.key,
    required this.primaryLabel,
    required this.canSubmit,
    this.canRevert = true,
    required this.isSubmitting,
    this.onRevert,
    required this.onSubmit,
  });
  bool get _showRevert => onRevert != null;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: 16.h, bottom: 8.h),
      child: Row(
        children: [
          if (_showRevert) ...[
            Expanded(
              child: SizedBox(
                height: 40.h,
                child: OutlinedButton(
                  onPressed: canRevert && !isSubmitting ? onRevert : null,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.textPrimary,
                    disabledForegroundColor: AppColors.textMuted,
                    side: BorderSide(
                      color: canRevert
                          ? AppColors.borderDark
                          : AppColors.border,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14.r),
                    ),
                  ),
                  child: Text(
                    'Hoàn tác',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.s14w600(
                      color: canRevert
                          ? AppColors.textPrimary
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ),
          ],
          SizedBox(width: 10.w),
          Expanded(
            child: AppButton(
              label: primaryLabel,
              height: 40.h,
              borderRadius: 14.r,
              isLoading: isSubmitting,
              backgroundColor: canSubmit
                  ? AppColors.primary
                  : AppColors.primary.withValues(alpha: 0.45),
              onPressed: canSubmit && !isSubmitting ? onSubmit : null,
            ),
          ),
        ],
      ),
    );
  }
}
