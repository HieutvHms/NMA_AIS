import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/commom/dia_logs/app_info_dialog.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../../../core/utils/validators.dart';
import 'config_accordion_card.dart';
import 'config_form_fields.dart';

/// Card nhập Kích thước A, B, C, D (m) kèm hướng dẫn
/// dùng chung cho cả Thiết bị AIS thật và Thiết bị AIS ảo.
class AisDimensionCard extends StatelessWidget {
  final bool isExpanded;
  final VoidCallback onToggle;
  final TextEditingController dimACtrl;
  final TextEditingController dimBCtrl;
  final TextEditingController dimCCtrl;
  final TextEditingController dimDCtrl;
  final ValueChanged<int>? onDimAChanged;
  final ValueChanged<int>? onDimBChanged;
  final ValueChanged<int>? onDimCChanged;
  final ValueChanged<int>? onDimDChanged;

  const AisDimensionCard({
    super.key,
    required this.isExpanded,
    required this.onToggle,
    required this.dimACtrl,
    required this.dimBCtrl,
    required this.dimCCtrl,
    required this.dimDCtrl,
    this.onDimAChanged,
    this.onDimBChanged,
    this.onDimCChanged,
    this.onDimDChanged,
  });

  void _showDimensionGuide(BuildContext context) {
    AppInfoDialog.show(
      context,
      title: 'Hướng dẫn kích thước A, B, C, D',
      message:
          'Khoảng cách (mét) tính từ vị trí đặt anten GPS của trạm/phao:\n'
          '• A (0–511 m): Khoảng cách tới mũi\n'
          '• B (0–511 m): Khoảng cách tới lái\n'
          '• C (0–63 m): Khoảng cách tới mạn trái\n'
          '• D (0–63 m): Khoảng cách tới mạn phải',
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required int max,
    ValueChanged<int>? onChanged,
  }) {
    return Expanded(
      child: ConfigTextField(
        label: label,
        controller: controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: (v) =>
            Validators.validateIntRange(v, label: label, min: 0, max: max),
        onChanged: onChanged == null
            ? null
            : (v) {
                final parsed = int.tryParse(v.trim());
                if (parsed != null) onChanged(parsed);
              },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ConfigAccordionCard(
      title: 'Kích thước (m)',
      trailingTitleWidget: InkWell(
        onTap: () => _showDimensionGuide(context),
        borderRadius: BorderRadius.circular(12.r),
        child: Padding(
          padding: EdgeInsets.all(2.r),
          child: Icon(
            Icons.help_outline_rounded,
            size: 16.r,
            color: AppColors.textMuted,
          ),
        ),
      ),
      isExpanded: isExpanded,
      onToggle: onToggle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildField(
                label: 'A',
                controller: dimACtrl,
                max: 511,
                onChanged: onDimAChanged,
              ),
              SizedBox(width: 8.w),
              _buildField(
                label: 'B',
                controller: dimBCtrl,
                max: 511,
                onChanged: onDimBChanged,
              ),
              SizedBox(width: 8.w),
              _buildField(
                label: 'C',
                controller: dimCCtrl,
                max: 63,
                onChanged: onDimCChanged,
              ),
              SizedBox(width: 8.w),
              _buildField(
                label: 'D',
                controller: dimDCtrl,
                max: 63,
                onChanged: onDimDChanged,
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text(
            'A, B: 0–511 m · C, D: 0–63 m',
            style: AppTextStyles.s11w400(color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }
}
