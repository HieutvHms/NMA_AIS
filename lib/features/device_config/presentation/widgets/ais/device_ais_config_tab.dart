import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/commom/dia_logs/app_info_dialog.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../../../core/utils/validators.dart';
import '../../../domain/entities/ais_module_config_entity.dart';
import '../common/config_accordion_card.dart';
import '../common/config_form_fields.dart';

class DeviceAisConfigTab extends StatefulWidget {
  final AisModuleConfigEntity draft;
  final int formRevision;
  final ValueChanged<AisModuleConfigEntity> onChanged;

  const DeviceAisConfigTab({
    super.key,
    required this.draft,
    required this.formRevision,
    required this.onChanged,
  });

  @override
  State<DeviceAisConfigTab> createState() => DeviceAisConfigTabState();
}

class DeviceAisConfigTabState extends State<DeviceAisConfigTab> {
  final _formKey = GlobalKey<FormState>();

  bool _expandIdentity = true;
  bool _expandPosition = true;
  bool _expandDimension = true;
  bool _expandBroadcast = true;
  bool _expandSlots = false;

  late final TextEditingController _mmsiCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _baseMmsiCtrl;
  late final TextEditingController _latDegCtrl;
  late final TextEditingController _latMinCtrl;
  late final TextEditingController _lonDegCtrl;
  late final TextEditingController _lonMinCtrl;
  late final TextEditingController _floatingRadiusCtrl;
  late final TextEditingController _dimACtrl;
  late final TextEditingController _dimBCtrl;
  late final TextEditingController _dimCCtrl;
  late final TextEditingController _dimDCtrl;
  late final TextEditingController _intervalCtrl;
  late final TextEditingController _startMinCtrl;
  late final TextEditingController _msg21SlotACtrl;
  late final TextEditingController _msg21SlotBCtrl;
  late final TextEditingController _msg6SlotACtrl;
  late final TextEditingController _msg6SlotBCtrl;

  @override
  void initState() {
    super.initState();
    _mmsiCtrl = TextEditingController();
    _nameCtrl = TextEditingController();
    _baseMmsiCtrl = TextEditingController();
    _latDegCtrl = TextEditingController();
    _latMinCtrl = TextEditingController();
    _lonDegCtrl = TextEditingController();
    _lonMinCtrl = TextEditingController();
    _floatingRadiusCtrl = TextEditingController();
    _dimACtrl = TextEditingController();
    _dimBCtrl = TextEditingController();
    _dimCCtrl = TextEditingController();
    _dimDCtrl = TextEditingController();
    _intervalCtrl = TextEditingController();
    _startMinCtrl = TextEditingController();
    _msg21SlotACtrl = TextEditingController();
    _msg21SlotBCtrl = TextEditingController();
    _msg6SlotACtrl = TextEditingController();
    _msg6SlotBCtrl = TextEditingController();
    _syncControllers(widget.draft);
  }

  @override
  void didUpdateWidget(covariant DeviceAisConfigTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.formRevision != oldWidget.formRevision) {
      _syncControllers(widget.draft);
    }
  }

  void _syncControllers(AisModuleConfigEntity c) {
    _mmsiCtrl.text = c.mmsi;
    _nameCtrl.text = c.name;
    _baseMmsiCtrl.text = c.baseStationMmsi;
    _latDegCtrl.text = c.latitude.degrees.toString();
    _latMinCtrl.text = c.latitude.formattedMinutes;
    _lonDegCtrl.text = c.longitude.degrees.toString();
    _lonMinCtrl.text = c.longitude.formattedMinutes;
    _floatingRadiusCtrl.text = c.floatingRadius.toString();
    _dimACtrl.text = c.dimensionA.toString();
    _dimBCtrl.text = c.dimensionB.toString();
    _dimCCtrl.text = c.dimensionC.toString();
    _dimDCtrl.text = c.dimensionD.toString();
    _intervalCtrl.text = c.interval.toString();
    _startMinCtrl.text = c.startMin.toString();
    _msg21SlotACtrl.text = c.msg21SlotA.toString();
    _msg21SlotBCtrl.text = c.msg21SlotB.toString();
    _msg6SlotACtrl.text = c.msg6SlotA.toString();
    _msg6SlotBCtrl.text = c.msg6SlotB.toString();
  }

  @override
  void dispose() {
    _mmsiCtrl.dispose();
    _nameCtrl.dispose();
    _baseMmsiCtrl.dispose();
    _latDegCtrl.dispose();
    _latMinCtrl.dispose();
    _lonDegCtrl.dispose();
    _lonMinCtrl.dispose();
    _floatingRadiusCtrl.dispose();
    _dimACtrl.dispose();
    _dimBCtrl.dispose();
    _dimCCtrl.dispose();
    _dimDCtrl.dispose();
    _intervalCtrl.dispose();
    _startMinCtrl.dispose();
    _msg21SlotACtrl.dispose();
    _msg21SlotBCtrl.dispose();
    _msg6SlotACtrl.dispose();
    _msg6SlotBCtrl.dispose();
    super.dispose();
  }

  /// Kiểm tra toàn bộ form NAN5000. Tự mở các nhóm nếu phát hiện trường lỗi.
  bool validateForm() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      setState(() {
        _expandIdentity = true;
        _expandPosition = true;
        _expandDimension = true;
        _expandBroadcast = true;
        _expandSlots = true;
      });
    }
    return isValid;
  }

  List<AisOptionItem> _optionsWithFallback(
    List<AisOptionItem> defaults,
    int currentValue,
  ) {
    if (defaults.any((e) => e.value == currentValue)) return defaults;
    return [AisOptionItem(currentValue, '$currentValue · Khác'), ...defaults];
  }

  void _showDimensionGuide() {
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

  @override
  Widget build(BuildContext context) {
    final d = widget.draft;
    final aisTypeItems = _optionsWithFallback(
      AisConfigOptions.aisModuleTypes,
      d.aisType,
    );
    final msgTypeItems = _optionsWithFallback(
      AisConfigOptions.messageTypes,
      d.messageType,
    );

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Nhận dạng
          ConfigAccordionCard(
            title: 'Nhận dạng',
            isExpanded: _expandIdentity,
            onToggle: () => setState(() => _expandIdentity = !_expandIdentity),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ConfigDropdownField<int>(
                        label: 'Loại AIS',
                        value: d.aisType,
                        items: aisTypeItems
                            .map(
                              (opt) => DropdownMenuItem<int>(
                                value: opt.value,
                                child: Text(
                                  opt.label,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val == null) return;
                          widget.onChanged(d.copyWith(aisType: val));
                        },
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ConfigDropdownField<int>(
                        label: 'Type',
                        trailingLabel: 'Loại bản tin',
                        value: d.messageType,
                        items: msgTypeItems
                            .map(
                              (opt) => DropdownMenuItem<int>(
                                value: opt.value,
                                child: Text(
                                  opt.label,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val == null) return;
                          widget.onChanged(d.copyWith(messageType: val));
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                ConfigTextField(
                  label: 'MMSI',
                  trailingLabel: '${_mmsiCtrl.text.length}/9 số',
                  hintText: '995741001',
                  controller: _mmsiCtrl,
                  maxLength: 9,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) => Validators.validateMmsi(v, label: 'MMSI'),
                  onChanged: (v) =>
                      widget.onChanged(d.copyWith(mmsi: v.trim())),
                ),
                SizedBox(height: 12.h),
                ConfigTextField(
                  label: 'Tên thiết bị',
                  trailingLabel: '${_nameCtrl.text.length}/34',
                  hintText: 'TRAM PHAO HON DAU',
                  controller: _nameCtrl,
                  maxLength: 34,
                  inputFormatters: [UpperCaseTextFormatter()],
                  validator: (v) => Validators.validateAisName(v),
                  onChanged: (v) =>
                      widget.onChanged(d.copyWith(name: v.trim())),
                ),
                SizedBox(height: 12.h),
                ConfigTextField(
                  label: 'BaseStationMMSI',
                  trailingLabel: '${_baseMmsiCtrl.text.length}/9 số',
                  hintText: '005740001',
                  controller: _baseMmsiCtrl,
                  maxLength: 9,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) =>
                      Validators.validateMmsi(v, label: 'BaseStationMMSI'),
                  onChanged: (v) =>
                      widget.onChanged(d.copyWith(baseStationMmsi: v.trim())),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),

          // 2. Vị trí (độ & phút thập phân) + FloatingRadius
          ConfigAccordionCard(
            title: 'Vị trí (độ & phút thập phân)',
            isExpanded: _expandPosition,
            onToggle: () => setState(() => _expandPosition = !_expandPosition),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildCoordinateHeader('Vĩ độ', 'ddmm.mmmm'),
                SizedBox(height: 6.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: ConfigTextField(
                        label: 'Độ',
                        controller: _latDegCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => Validators.validateDdmDegrees(
                          v,
                          isLongitude: false,
                        ),
                        onChanged: (v) {
                          final deg = int.tryParse(v.trim());
                          if (deg != null) {
                            widget.onChanged(
                              d.copyWith(
                                latitude: DdmCoordinate(
                                  degrees: deg,
                                  minutes: d.latitude.minutes,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      flex: 3,
                      child: ConfigTextField(
                        label: 'Phút',
                        controller: _latMinCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: Validators.validateDdmMinutes,
                        onChanged: (v) {
                          final min = double.tryParse(
                            v.trim().replaceAll(',', '.'),
                          );
                          if (min != null) {
                            widget.onChanged(
                              d.copyWith(
                                latitude: DdmCoordinate(
                                  degrees: d.latitude.degrees,
                                  minutes: min,
                                ),
                              ),
                            );
                          }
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
                            value: d.latDirection,
                            options: const [
                              (value: LatDirection.north, label: 'N'),
                              (value: LatDirection.south, label: 'S'),
                            ],
                            onChanged: (dir) =>
                                widget.onChanged(d.copyWith(latDirection: dir)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.h),
                _buildCoordinateHeader('Kinh độ', 'dddmm.mmmm'),
                SizedBox(height: 6.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 2,
                      child: ConfigTextField(
                        label: 'Độ',
                        controller: _lonDegCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) =>
                            Validators.validateDdmDegrees(v, isLongitude: true),
                        onChanged: (v) {
                          final deg = int.tryParse(v.trim());
                          if (deg != null) {
                            widget.onChanged(
                              d.copyWith(
                                longitude: DdmCoordinate(
                                  degrees: deg,
                                  minutes: d.longitude.minutes,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      flex: 3,
                      child: ConfigTextField(
                        label: 'Phút',
                        controller: _lonMinCtrl,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        validator: Validators.validateDdmMinutes,
                        onChanged: (v) {
                          final min = double.tryParse(
                            v.trim().replaceAll(',', '.'),
                          );
                          if (min != null) {
                            widget.onChanged(
                              d.copyWith(
                                longitude: DdmCoordinate(
                                  degrees: d.longitude.degrees,
                                  minutes: min,
                                ),
                              ),
                            );
                          }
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
                            value: d.lonDirection,
                            options: const [
                              (value: LonDirection.east, label: 'E'),
                              (value: LonDirection.west, label: 'W'),
                            ],
                            onChanged: (dir) =>
                                widget.onChanged(d.copyWith(lonDirection: dir)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 14.h),
                ConfigTextField(
                  label: 'FloatingRadius',
                  trailingLabel: 'Bán kính trôi phao',
                  suffixText: 'm',
                  controller: _floatingRadiusCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) => Validators.validatePositiveInt(
                    v,
                    label: 'FloatingRadius',
                    allowZero: true,
                  ),
                  onChanged: (v) {
                    final parsed = int.tryParse(v.trim());
                    if (parsed != null) {
                      widget.onChanged(d.copyWith(floatingRadius: parsed));
                    }
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),

          // 3. Kích thước (m)
          ConfigAccordionCard(
            title: 'Kích thước (m)',
            trailingTitleWidget: InkWell(
              onTap: _showDimensionGuide,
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
            isExpanded: _expandDimension,
            onToggle: () =>
                setState(() => _expandDimension = !_expandDimension),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ConfigTextField(
                        label: 'A',
                        controller: _dimACtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => Validators.validateIntRange(
                          v,
                          label: 'A',
                          min: 0,
                          max: 511,
                        ),
                        onChanged: (v) {
                          final parsed = int.tryParse(v.trim());
                          if (parsed != null) {
                            widget.onChanged(d.copyWith(dimensionA: parsed));
                          }
                        },
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: ConfigTextField(
                        label: 'B',
                        controller: _dimBCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => Validators.validateIntRange(
                          v,
                          label: 'B',
                          min: 0,
                          max: 511,
                        ),
                        onChanged: (v) {
                          final parsed = int.tryParse(v.trim());
                          if (parsed != null) {
                            widget.onChanged(d.copyWith(dimensionB: parsed));
                          }
                        },
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: ConfigTextField(
                        label: 'C',
                        controller: _dimCCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => Validators.validateIntRange(
                          v,
                          label: 'C',
                          min: 0,
                          max: 63,
                        ),
                        onChanged: (v) {
                          final parsed = int.tryParse(v.trim());
                          if (parsed != null) {
                            widget.onChanged(d.copyWith(dimensionC: parsed));
                          }
                        },
                      ),
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: ConfigTextField(
                        label: 'D',
                        controller: _dimDCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => Validators.validateIntRange(
                          v,
                          label: 'D',
                          min: 0,
                          max: 63,
                        ),
                        onChanged: (v) {
                          final parsed = int.tryParse(v.trim());
                          if (parsed != null) {
                            widget.onChanged(d.copyWith(dimensionD: parsed));
                          }
                        },
                      ),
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
          ),
          SizedBox(height: 10.h),

          // 4. Phát tin
          ConfigAccordionCard(
            title: 'Phát tin',
            isExpanded: _expandBroadcast,
            onToggle: () =>
                setState(() => _expandBroadcast = !_expandBroadcast),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chế độ bản tin',
                  style: AppTextStyles.s12w500(color: AppColors.textSecondary),
                ),
                SizedBox(height: 6.h),
                ConfigSegmentToggle<AisMessageMode>(
                  value: d.mode,
                  options: const [
                    (value: AisMessageMode.modeA, label: 'Mode A'),
                    (value: AisMessageMode.modeB, label: 'Mode B'),
                  ],
                  onChanged: (mode) => widget.onChanged(d.copyWith(mode: mode)),
                ),
                SizedBox(height: 12.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ConfigTextField(
                        label: 'Interval',
                        suffixText: 's',
                        controller: _intervalCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => Validators.validatePositiveInt(
                          v,
                          label: 'Interval',
                        ),
                        onChanged: (v) {
                          final parsed = int.tryParse(v.trim());
                          if (parsed != null) {
                            widget.onChanged(d.copyWith(interval: parsed));
                          }
                        },
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ConfigTextField(
                        label: 'StartMin',
                        suffixText: 'phút',
                        controller: _startMinCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => Validators.validateIntRange(
                          v,
                          label: 'StartMin',
                          min: 0,
                          max: 59,
                        ),
                        onChanged: (v) {
                          final parsed = int.tryParse(v.trim());
                          if (parsed != null) {
                            widget.onChanged(d.copyWith(startMin: parsed));
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),

          // 5. Khe thời gian (Slot) — Nâng cao, mặc định thu gọn
          ConfigAccordionCard(
            title: 'Khe thời gian (Slot)',
            badgeText: 'Nâng cao',
            isExpanded: _expandSlots,
            onToggle: () => setState(() => _expandSlots = !_expandSlots),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ConfigTextField(
                        label: 'Msg21 SlotA',
                        controller: _msg21SlotACtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => Validators.validateIntRange(
                          v,
                          label: 'Msg21 SlotA',
                          min: 0,
                          max: 2249,
                        ),
                        onChanged: (v) {
                          final parsed = int.tryParse(v.trim());
                          if (parsed != null) {
                            widget.onChanged(d.copyWith(msg21SlotA: parsed));
                          }
                        },
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ConfigTextField(
                        label: 'Msg21 SlotB',
                        controller: _msg21SlotBCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => Validators.validateIntRange(
                          v,
                          label: 'Msg21 SlotB',
                          min: 0,
                          max: 2249,
                        ),
                        onChanged: (v) {
                          final parsed = int.tryParse(v.trim());
                          if (parsed != null) {
                            widget.onChanged(d.copyWith(msg21SlotB: parsed));
                          }
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ConfigTextField(
                        label: 'Msg6 SlotA',
                        controller: _msg6SlotACtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => Validators.validateIntRange(
                          v,
                          label: 'Msg6 SlotA',
                          min: 0,
                          max: 2249,
                        ),
                        onChanged: (v) {
                          final parsed = int.tryParse(v.trim());
                          if (parsed != null) {
                            widget.onChanged(d.copyWith(msg6SlotA: parsed));
                          }
                        },
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ConfigTextField(
                        label: 'Msg6 SlotB',
                        controller: _msg6SlotBCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => Validators.validateIntRange(
                          v,
                          label: 'Msg6 SlotB',
                          min: 0,
                          max: 2249,
                        ),
                        onChanged: (v) {
                          final parsed = int.tryParse(v.trim());
                          if (parsed != null) {
                            widget.onChanged(d.copyWith(msg6SlotB: parsed));
                          }
                        },
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8.h),
                Text(
                  'Dải hợp lệ: 0–2249 (TDMA slots/phút)',
                  style: AppTextStyles.s11w400(color: AppColors.textMuted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoordinateHeader(String title, String formatHint) {
    return Row(
      children: [
        Text(title, style: AppTextStyles.s13w600(color: AppColors.textPrimary)),
        const Spacer(),
        Text(
          formatHint,
          style: AppTextStyles.s11w500(color: AppColors.textMuted),
        ),
      ],
    );
  }
}
