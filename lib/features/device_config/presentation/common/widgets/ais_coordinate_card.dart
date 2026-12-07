import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../../../core/utils/validators.dart';
import '../../../domain/entities/ais_module_config_entity.dart';
import 'config_accordion_card.dart';
import 'config_form_fields.dart';

class AisCoordinateCard extends StatelessWidget {
  final bool isExpanded;
  final VoidCallback onToggle;
  final TextEditingController latDegCtrl;
  final TextEditingController latMinCtrl;
  final LatDirection latDirection;
  final ValueChanged<LatDirection> onLatDirectionChanged;
  final ValueChanged<int>? onLatDegChanged;
  final ValueChanged<double>? onLatMinChanged;
  final TextEditingController lonDegCtrl;
  final TextEditingController lonMinCtrl;
  final LonDirection lonDirection;
  final ValueChanged<LonDirection> onLonDirectionChanged;
  final ValueChanged<int>? onLonDegChanged;
  final ValueChanged<double>? onLonMinChanged;
  final Widget? bottomChild;

  const AisCoordinateCard({
    super.key,
    required this.isExpanded,
    required this.onToggle,
    required this.latDegCtrl,
    required this.latMinCtrl,
    required this.latDirection,
    required this.onLatDirectionChanged,
    this.onLatDegChanged,
    this.onLatMinChanged,
    required this.lonDegCtrl,
    required this.lonMinCtrl,
    required this.lonDirection,
    required this.onLonDirectionChanged,
    this.onLonDegChanged,
    this.onLonMinChanged,
    this.bottomChild,
  });

  @override
  Widget build(BuildContext context) {
    return ConfigAccordionCard(
      title: 'Vị trí (độ & phút thập phân)',
      isExpanded: isExpanded,
      onToggle: onToggle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader('Vĩ độ', 'ddmm.mmmm'),
          SizedBox(height: 6.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: ConfigTextField(
                  label: 'Độ',
                  controller: latDegCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) =>
                      Validators.validateDdmDegrees(v, isLongitude: false),
                  onChanged: onLatDegChanged == null
                      ? null
                      : (v) {
                          final deg = int.tryParse(v.trim());
                          if (deg != null) onLatDegChanged!(deg);
                        },
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 3,
                child: ConfigTextField(
                  label: 'Phút',
                  controller: latMinCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: Validators.validateDdmMinutes,
                  onChanged: onLatMinChanged == null
                      ? null
                      : (v) {
                          final min = double.tryParse(
                            v.trim().replaceAll(',', '.'),
                          );
                          if (min != null) onLatMinChanged!(min);
                        },
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hướng',
                      style: AppTextStyles.s12w500(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    ConfigSegmentToggle<LatDirection>(
                      height: 38.h,
                      value: latDirection,
                      options: const [
                        (value: LatDirection.north, label: 'N'),
                        (value: LatDirection.south, label: 'S'),
                      ],
                      onChanged: onLatDirectionChanged,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          _buildHeader('Kinh độ', 'dddmm.mmmm'),
          SizedBox(height: 6.h),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: ConfigTextField(
                  label: 'Độ',
                  controller: lonDegCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) =>
                      Validators.validateDdmDegrees(v, isLongitude: true),
                  onChanged: onLonDegChanged == null
                      ? null
                      : (v) {
                          final deg = int.tryParse(v.trim());
                          if (deg != null) onLonDegChanged!(deg);
                        },
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 3,
                child: ConfigTextField(
                  label: 'Phút',
                  controller: lonMinCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validator: Validators.validateDdmMinutes,
                  onChanged: onLonMinChanged == null
                      ? null
                      : (v) {
                          final min = double.tryParse(
                            v.trim().replaceAll(',', '.'),
                          );
                          if (min != null) onLonMinChanged!(min);
                        },
                ),
              ),
              SizedBox(width: 8.w),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hướng',
                      style: AppTextStyles.s12w500(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    ConfigSegmentToggle<LonDirection>(
                      height: 38.h,
                      value: lonDirection,
                      options: const [
                        (value: LonDirection.east, label: 'E'),
                        (value: LonDirection.west, label: 'W'),
                      ],
                      onChanged: onLonDirectionChanged,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (bottomChild != null) ...[SizedBox(height: 14.h), bottomChild!],
        ],
      ),
    );
  }

  Widget _buildHeader(String label, String format) {
    return Row(
      children: [
        Text(label, style: AppTextStyles.s13w600(color: AppColors.textPrimary)),
        SizedBox(width: 6.w),
        Text(
          '($format)',
          style: AppTextStyles.s11w400(color: AppColors.textMuted),
        ),
      ],
    );
  }
}
