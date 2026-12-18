import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/commom/inputs/app_text_field.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import 'member_form_section_header.dart';

/// Nhóm `THÔNG TIN CÁ NHÂN` dạng container đóng/mở (Họ và tên, Email, Số điện thoại).
class MemberPersonalInfoSection extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final bool isExpanded;
  final VoidCallback onToggle;
  final bool isNameRequired;
  final String? Function(String?)? nameValidator;
  final String? Function(String?)? emailValidator;
  final String phoneHintText;

  const MemberPersonalInfoSection({
    super.key,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.isExpanded,
    required this.onToggle,
    this.isNameRequired = false,
    this.nameValidator,
    this.emailValidator,
    this.phoneHintText = '0900000001',
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const MemberFormSectionHeader(
          title: 'Thông tin cá nhân',
          isRequired: false,
        ),
        SizedBox(height: 10.h),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: const Color(0xFFD8E2EE)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onToggle,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 12.h,
                    ),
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
                          child: Icon(
                            Icons.badge_outlined,
                            size: 20.r,
                            color: AppColors.primary,
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Họ tên, email, số điện thoại',
                                style: AppTextStyles.s14w600(
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 8.w),
                        AnimatedRotation(
                          turns: isExpanded ? 0.5 : 0.0,
                          duration: const Duration(milliseconds: 200),
                          child: Icon(
                            Icons.keyboard_arrow_down_rounded,
                            size: 22.r,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 220),
                sizeCurve: Curves.easeInOut,
                crossFadeState: isExpanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                firstChild: const SizedBox.shrink(),
                secondChild: Column(
                  children: [
                    const Divider(height: 1, color: AppColors.divider),
                    Padding(
                      padding: EdgeInsets.fromLTRB(12.w, 12.h, 12.w, 14.h),
                      child: Column(
                        children: [
                          AppTextField(
                            controller: nameController,
                            label: 'Họ và tên',
                            isRequired: isNameRequired,
                            hintText: 'Nguyễn Văn A',
                            prefixSvgPath: 'assets/icons/member/ic_name.svg',
                            fillColor: AppColors.surfaceSecondary,
                            borderColor: const Color(0xFFCBD5E1),
                            height: 40.h,
                            validator: nameValidator,
                          ),
                          SizedBox(height: 14.h),
                          AppTextField(
                            controller: emailController,
                            label: 'Email',
                            hintText: 'member@hms.vn',
                            prefixSvgPath: 'assets/icons/member/ic_email.svg',
                            keyboardType: TextInputType.emailAddress,
                            fillColor: AppColors.surfaceSecondary,
                            borderColor: const Color(0xFFCBD5E1),
                            height: 40.h,
                            validator: emailValidator,
                          ),
                          SizedBox(height: 14.h),
                          AppTextField(
                            controller: phoneController,
                            label: 'Số điện thoại',
                            hintText: phoneHintText,
                            prefixSvgPath: 'assets/icons/member/ic_phone.svg',
                            keyboardType: TextInputType.phone,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            fillColor: AppColors.surfaceSecondary,
                            borderColor: const Color(0xFFCBD5E1),
                            height: 40.h,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
