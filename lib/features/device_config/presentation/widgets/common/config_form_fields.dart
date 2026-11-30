import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';

/// Ô nhập liệu gọn cho màn hình cấu hình thiết bị (hỗ trợ nhãn phụ bên phải và đơn vị đo).
class ConfigTextField extends StatelessWidget {
  final String label;
  final String? trailingLabel;
  final String? hintText;
  final String? suffixText;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final bool obscureText;
  final bool enabled;
  final int? maxLength;

  const ConfigTextField({
    super.key,
    required this.label,
    this.trailingLabel,
    this.hintText,
    this.suffixText,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.inputFormatters,
    this.validator,
    this.onChanged,
    this.obscureText = false,
    this.enabled = true,
    this.maxLength,
  });

  OutlineInputBorder _border(Color color, double width) => OutlineInputBorder(
    borderRadius: BorderRadius.circular(12.r),
    borderSide: BorderSide(color: color, width: width),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.s12w500(color: AppColors.textSecondary),
              ),
            ),
            if (trailingLabel != null) ...[
              SizedBox(width: 6.w),
              Text(
                trailingLabel!,
                style: AppTextStyles.s11w500(color: AppColors.textMuted),
              ),
            ],
          ],
        ),
        SizedBox(height: 6.h),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          inputFormatters: inputFormatters,
          validator: validator,
          onChanged: onChanged,
          obscureText: obscureText,
          enabled: enabled,
          maxLength: maxLength,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: AppTextStyles.s13w500(color: AppColors.textPrimary),
          decoration: InputDecoration(
            isDense: true,
            counterText: '',
            hintText: hintText,
            hintStyle: AppTextStyles.s13w400(color: AppColors.textMuted),
            suffixText: suffixText,
            suffixStyle: AppTextStyles.s12w500(color: AppColors.textSecondary),
            errorMaxLines: 2,
            errorStyle: AppTextStyles.s11w500(color: AppColors.error),
            filled: true,
            fillColor: enabled ? Colors.white : AppColors.surfaceSecondary,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 12.w,
              vertical: 8.h,
            ),
            border: _border(AppColors.borderDark, 1),
            enabledBorder: _border(AppColors.border, 1),
            focusedBorder: _border(AppColors.primary, 1.3),
            errorBorder: _border(AppColors.error, 1.2),
            focusedErrorBorder: _border(AppColors.error, 1.4),
            disabledBorder: _border(AppColors.border, 1),
          ),
        ),
      ],
    );
  }
}

/// Dropdown gọn khớp thiết kế card cấu hình.
class ConfigDropdownField<T> extends StatelessWidget {
  final String label;
  final String? trailingLabel;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?>? onChanged;

  const ConfigDropdownField({
    super.key,
    required this.label,
    this.trailingLabel,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.s12w500(color: AppColors.textSecondary),
              ),
            ),
            if (trailingLabel != null) ...[
              SizedBox(width: 6.w),
              Text(
                trailingLabel!,
                style: AppTextStyles.s11w500(color: AppColors.textMuted),
              ),
            ],
          ],
        ),
        SizedBox(height: 6.h),
        DropdownButtonFormField<T>(
          initialValue: value,
          isExpanded: true,
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 20.r,
            color: AppColors.textSecondary,
          ),
          style: AppTextStyles.s14w500(color: AppColors.textPrimary),
          dropdownColor: Colors.white,
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: Colors.white,
            contentPadding: EdgeInsets.symmetric(
              horizontal: 10.w,
              vertical: 6.h,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10.r),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.3,
              ),
            ),
          ),
          items: items,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

/// Nút chọn 2 trạng thái dạng segmented pill (VD: N/S, E/W, Mode A/Mode B).
class ConfigSegmentToggle<T> extends StatelessWidget {
  final T value;
  final List<({T value, String label})> options;
  final ValueChanged<T> onChanged;
  final double? height;

  const ConfigSegmentToggle({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height ?? 40.h,
      padding: EdgeInsets.all(3.r),
      decoration: BoxDecoration(
        color: const Color(0xFFE5ECF4),
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Row(
        children: options.map((opt) {
          final isSelected = opt.value == value;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (!isSelected) onChanged(opt.value);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(8.r),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: const Color(
                              0xFF0F172A,
                            ).withValues(alpha: 0.08),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Text(
                  opt.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: isSelected
                      ? AppTextStyles.s13w600(color: AppColors.primary)
                      : AppTextStyles.s13w500(color: AppColors.textSecondary),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/// Dòng Switch bật/tắt dùng trong các nhóm cấu hình 4G.
class ConfigSwitchRow extends StatelessWidget {
  final String label;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const ConfigSwitchRow({
    super.key,
    required this.label,
    this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTextStyles.s14w500(color: AppColors.textPrimary),
              ),
              if (subtitle != null) ...[
                SizedBox(height: 2.h),
                Text(
                  subtitle!,
                  style: AppTextStyles.s11w400(color: AppColors.textMuted),
                ),
              ],
            ],
          ),
        ),
        SizedBox(width: 8.w),
        Switch.adaptive(
          value: value,
          activeTrackColor: AppColors.primary,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

// Formatter chuyển ký tự nhập thành in hoa cho tên thiết bị AIS.
class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return newValue.copyWith(text: newValue.text.toUpperCase());
  }
}
