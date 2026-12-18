import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';

/// Header tiêu đề nhóm kèm nhãn `Bắt buộc` hoặc `Tuỳ chọn` ở góc phải.
class MemberFormSectionHeader extends StatelessWidget {
  final String title;
  final bool isRequired;

  const MemberFormSectionHeader({
    super.key,
    required this.title,
    this.isRequired = false,
  });

  @override
  Widget build(BuildContext context) {
    final badgeBg = isRequired
        ? const Color(0xFFFDECEC)
        : const Color(0xFFE3ECF6);
    final badgeFg = isRequired ? AppColors.error : AppColors.textSecondary;
    final badgeText = isRequired ? 'Bắt buộc' : 'Tuỳ chọn';

    return Row(
      children: [
        Expanded(
          child: Text(
            title.toUpperCase(),
            style: AppTextStyles.s12w600(
              color: AppColors.textSecondary,
            ).copyWith(letterSpacing: 0.5),
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 3.h),
          decoration: BoxDecoration(
            color: badgeBg,
            borderRadius: BorderRadius.circular(10.r),
          ),
          child: Text(
            badgeText,
            style: AppTextStyles.s11w600(color: badgeFg),
          ),
        ),
      ],
    );
  }
}
