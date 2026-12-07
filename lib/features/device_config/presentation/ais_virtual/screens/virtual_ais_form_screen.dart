import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/commom/buttons/app_button.dart';
import '../../../../../app/commom/dia_logs/app_confirm_dialog.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../../../core/utils/snackbar_helper.dart';
import '../../../../../core/utils/validators.dart';
import '../../../domain/entities/ais_module_config_entity.dart';
import '../../../domain/entities/virtual_ais_config_entity.dart';
import '../../common/widgets/ais_coordinate_card.dart';
import '../../common/widgets/ais_dimension_card.dart';
import '../../common/widgets/config_accordion_card.dart';
import '../../common/widgets/config_form_fields.dart';
import '../../common/widgets/config_option_selector.dart';

enum VirtualAisFormAction { save, delete }

class VirtualAisFormResult {
  final VirtualAisFormAction action;
  final VirtualAisConfigEntity config;

  const VirtualAisFormResult({required this.action, required this.config});
}

/// Màn hình chi tiết thêm / sửa 1 thiết bị AIS ảo (VirtualAtoN).
class VirtualAisFormScreen extends StatefulWidget {
  final VirtualAisConfigEntity? initialConfig;
  final int slotNumber;

  const VirtualAisFormScreen({
    super.key,
    this.initialConfig,
    required this.slotNumber,
  });

  static Future<VirtualAisFormResult?> open(
    BuildContext context, {
    VirtualAisConfigEntity? initialConfig,
    required int slotNumber,
  }) {
    return Navigator.of(context, rootNavigator: true)
        .push<VirtualAisFormResult>(
          MaterialPageRoute(
            builder: (_) => VirtualAisFormScreen(
              initialConfig: initialConfig,
              slotNumber: slotNumber,
            ),
          ),
        );
  }

  @override
  State<VirtualAisFormScreen> createState() => _VirtualAisFormScreenState();
}

class _VirtualAisFormScreenState extends State<VirtualAisFormScreen> {
  final _formKey = GlobalKey<FormState>();

  bool _expandIdentity = true;
  bool _expandPosition = true;
  bool _expandDimension = true;
  bool _expandBroadcast = true;

  late VirtualAisConfigEntity _draft;

  late final TextEditingController _mmsiCtrl;
  late final TextEditingController _nameCtrl;
  late final TextEditingController _latDegCtrl;
  late final TextEditingController _latMinCtrl;
  late final TextEditingController _lonDegCtrl;
  late final TextEditingController _lonMinCtrl;
  late final TextEditingController _dimACtrl;
  late final TextEditingController _dimBCtrl;
  late final TextEditingController _dimCCtrl;
  late final TextEditingController _dimDCtrl;
  late final TextEditingController _startMinCtrl;
  late final TextEditingController _msg21SlotACtrl;
  late final TextEditingController _msg21SlotBCtrl;

  bool get _isEdit => widget.initialConfig != null;

  static final List<ConfigSelectOption<int>> _intervalOptions = List.generate(
    VirtualAisConfigEntity.maxIntervalMinutes -
        VirtualAisConfigEntity.minIntervalMinutes +
        1,
    (i) {
      final minutes = VirtualAisConfigEntity.minIntervalMinutes + i;
      return ConfigSelectOption<int>(
        value: minutes,
        label: '${minutes.toString().padLeft(2, '0')} phút',
      );
    },
  );

  @override
  void initState() {
    super.initState();
    _draft =
        widget.initialConfig ??
        VirtualAisConfigEntity.empty(
          id: 'virtual_${DateTime.now().microsecondsSinceEpoch}',
        );

    _mmsiCtrl = TextEditingController(text: _draft.mmsi);
    _nameCtrl = TextEditingController(text: _draft.name);
    _latDegCtrl = TextEditingController(
      text: _draft.latitude.degrees.toString(),
    );
    _latMinCtrl = TextEditingController(text: _draft.latitude.formattedMinutes);
    _lonDegCtrl = TextEditingController(
      text: _draft.longitude.degrees.toString(),
    );
    _lonMinCtrl = TextEditingController(
      text: _draft.longitude.formattedMinutes,
    );
    _dimACtrl = TextEditingController(text: _draft.dimensionA.toString());
    _dimBCtrl = TextEditingController(text: _draft.dimensionB.toString());
    _dimCCtrl = TextEditingController(text: _draft.dimensionC.toString());
    _dimDCtrl = TextEditingController(text: _draft.dimensionD.toString());
    _startMinCtrl = TextEditingController(
      text: _draft.startMin.toString().padLeft(2, '0'),
    );
    _msg21SlotACtrl = TextEditingController(
      text: _draft.msg21SlotA.toString().padLeft(4, '0'),
    );
    _msg21SlotBCtrl = TextEditingController(
      text: _draft.msg21SlotB.toString().padLeft(4, '0'),
    );
  }

  @override
  void dispose() {
    _mmsiCtrl.dispose();
    _nameCtrl.dispose();
    _latDegCtrl.dispose();
    _latMinCtrl.dispose();
    _lonDegCtrl.dispose();
    _lonMinCtrl.dispose();
    _dimACtrl.dispose();
    _dimBCtrl.dispose();
    _dimCCtrl.dispose();
    _dimDCtrl.dispose();
    _startMinCtrl.dispose();
    _msg21SlotACtrl.dispose();
    _msg21SlotBCtrl.dispose();
    super.dispose();
  }

  void _onConfirm() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) {
      setState(() {
        _expandIdentity = true;
        _expandPosition = true;
        _expandDimension = true;
        _expandBroadcast = true;
      });
      SnackbarHelper.showError(
        context,
        title: 'Dữ liệu chưa hợp lệ',
        message: 'Vui lòng kiểm tra lại các trường báo đỏ trước khi xác nhận.',
      );
      return;
    }

    final result = _draft.copyWith(
      mmsi: _mmsiCtrl.text.trim(),
      name: _nameCtrl.text.trim().toUpperCase(),
      latitude: DdmCoordinate(
        degrees: int.tryParse(_latDegCtrl.text.trim()) ?? 0,
        minutes:
            double.tryParse(_latMinCtrl.text.trim().replaceAll(',', '.')) ?? 0,
      ),
      longitude: DdmCoordinate(
        degrees: int.tryParse(_lonDegCtrl.text.trim()) ?? 0,
        minutes:
            double.tryParse(_lonMinCtrl.text.trim().replaceAll(',', '.')) ?? 0,
      ),
      dimensionA: int.tryParse(_dimACtrl.text.trim()) ?? 0,
      dimensionB: int.tryParse(_dimBCtrl.text.trim()) ?? 0,
      dimensionC: int.tryParse(_dimCCtrl.text.trim()) ?? 0,
      dimensionD: int.tryParse(_dimDCtrl.text.trim()) ?? 0,
      startMin: int.tryParse(_startMinCtrl.text.trim()) ?? 0,
      msg21SlotA: int.tryParse(_msg21SlotACtrl.text.trim()) ?? 0,
      msg21SlotB: int.tryParse(_msg21SlotBCtrl.text.trim()) ?? 0,
    );

    Navigator.of(context).pop(
      VirtualAisFormResult(action: VirtualAisFormAction.save, config: result),
    );
  }

  Future<void> _onDelete() async {
    final initial = widget.initialConfig;
    if (initial == null) return;
    await AppConfirmDialog.showDelete(
      context,
      itemName: 'thiết bị AIS ảo "${initial.name}"',
      onConfirm: () {
        if (!mounted) return;
        Navigator.of(context).pop(
          VirtualAisFormResult(
            action: VirtualAisFormAction.delete,
            config: initial,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final msgTypeItems = AisConfigOptions.withFallback(
      AisConfigOptions.messageTypes,
      _draft.messageType,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            size: 18,
            color: AppColors.textAppbar,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          _isEdit
              ? 'Cấu hình AIS ảo #${widget.slotNumber}'
              : 'Thêm thiết bị AIS ảo #${widget.slotNumber}',
          style: AppTextStyles.s16w600(color: AppColors.textAppbar),
        ),
        actions: [
          if (_isEdit)
            IconButton(
              tooltip: 'Xoá thiết bị ảo',
              onPressed: _onDelete,
              icon: Icon(
                Icons.delete_outline_rounded,
                size: 21.r,
                color: AppColors.error,
              ),
            ),
        ],
        shape: const Border(
          bottom: BorderSide(color: AppColors.border, width: 1),
        ),
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.fromLTRB(
            12.w,
            12.h,
            12.w,
            MediaQuery.paddingOf(context).bottom + 20.h,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // 1. Nhận dạng (MMSI, Name, Type)
                ConfigAccordionCard(
                  title: 'Nhận dạng',
                  isExpanded: _expandIdentity,
                  onToggle: () =>
                      setState(() => _expandIdentity = !_expandIdentity),
                  child: Column(
                    children: [
                      ConfigTextField(
                        label: 'MMSI',
                        trailingLabel: '${_mmsiCtrl.text.length}/9 số',
                        hintText: '999413001',
                        controller: _mmsiCtrl,
                        maxLength: 9,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) =>
                            Validators.validateMmsi(v, label: 'MMSI'),
                        onChanged: (_) => setState(() {}),
                      ),
                      SizedBox(height: 12.h),
                      ConfigTextField(
                        label: 'Tên thiết bị (Name)',
                        trailingLabel: '${_nameCtrl.text.length}/34',
                        hintText: 'TEST 001',
                        controller: _nameCtrl,
                        maxLength: 34,
                        inputFormatters: [UpperCaseTextFormatter()],
                        validator: Validators.validateAisName,
                        onChanged: (_) => setState(() {}),
                      ),
                      SizedBox(height: 12.h),
                      ConfigOptionSelector<int>(
                        label: 'Type',
                        trailingLabel: 'Loại báo hiệu AtoN',
                        sheetTitle: 'Chọn loại báo hiệu AtoN',
                        value: _draft.messageType,
                        options: msgTypeItems
                            .map(
                              (opt) => ConfigSelectOption<int>(
                                value: opt.value,
                                label: opt.label,
                              ),
                            )
                            .toList(),
                        onChanged: (val) => setState(
                          () => _draft = _draft.copyWith(messageType: val),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.h),

                // 2. Vị trí (dùng chung)
                AisCoordinateCard(
                  isExpanded: _expandPosition,
                  onToggle: () =>
                      setState(() => _expandPosition = !_expandPosition),
                  latDegCtrl: _latDegCtrl,
                  latMinCtrl: _latMinCtrl,
                  latDirection: _draft.latDirection,
                  onLatDirectionChanged: (dir) => setState(
                    () => _draft = _draft.copyWith(latDirection: dir),
                  ),
                  lonDegCtrl: _lonDegCtrl,
                  lonMinCtrl: _lonMinCtrl,
                  lonDirection: _draft.lonDirection,
                  onLonDirectionChanged: (dir) => setState(
                    () => _draft = _draft.copyWith(lonDirection: dir),
                  ),
                ),
                SizedBox(height: 10.h),

                // 3. Kích thước (dùng chung)
                AisDimensionCard(
                  isExpanded: _expandDimension,
                  onToggle: () =>
                      setState(() => _expandDimension = !_expandDimension),
                  dimACtrl: _dimACtrl,
                  dimBCtrl: _dimBCtrl,
                  dimCCtrl: _dimCCtrl,
                  dimDCtrl: _dimDCtrl,
                ),
                SizedBox(height: 10.h),

                // 4. Phát tin & Khe thời gian (Interval 3-60, StartMin 0-59, Msg21 SlotA/B 0-2249)
                ConfigAccordionCard(
                  title: 'Phát tin & Khe thời gian (Slot)',
                  isExpanded: _expandBroadcast,
                  onToggle: () =>
                      setState(() => _expandBroadcast = !_expandBroadcast),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: ConfigCustomDropdown<int>(
                              label: 'Interval',
                              trailingLabel: '3–60 phút',
                              value: _draft.interval,
                              options: _intervalOptions,
                              onChanged: (val) => setState(
                                () => _draft = _draft.copyWith(interval: val),
                              ),
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: ConfigTextField(
                              label: 'StartMin',
                              trailingLabel: '0–59',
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
                              label: 'Msg21 SlotA',
                              trailingLabel: '0000–2249',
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
                            ),
                          ),
                          SizedBox(width: 10.w),
                          Expanded(
                            child: ConfigTextField(
                              label: 'Msg21 SlotB',
                              trailingLabel: '0000–2249',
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
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18.h),

                // Nút Quay lại / Xác nhận
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 42.h,
                        child: OutlinedButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: Colors.white,
                            side: const BorderSide(color: AppColors.borderDark),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                          child: Text(
                            'Quay lại',
                            style: AppTextStyles.s14w600(
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: AppButton(
                        label: 'Xác nhận',
                        height: 42.h,
                        borderRadius: 14.r,
                        onPressed: _onConfirm,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
