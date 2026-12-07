import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../../../core/utils/validators.dart';
import '../../../domain/entities/device_4g_config_entity.dart';
import '../../common/widgets/config_form_fields.dart';
import '../../common/widgets/config_option_selector.dart';

/// Tab cấu hình thiết bị 4G — chọn 1 loại cấu hình (`cfType`) từ dropdown
/// và chỉ cấu hình/gửi đúng 1 lệnh đơn lẻ mỗi lần.
class Device4gConfigTab extends StatefulWidget {
  final Device4gConfigEntity draft;
  final Device4gConfigType selectedConfigType;
  final int formRevision;
  final ValueChanged<Device4gConfigType> onConfigTypeChanged;
  final ValueChanged<Device4gConfigEntity> onChanged;

  const Device4gConfigTab({
    super.key,
    required this.draft,
    required this.selectedConfigType,
    required this.formRevision,
    required this.onConfigTypeChanged,
    required this.onChanged,
  });

  @override
  State<Device4gConfigTab> createState() => Device4gConfigTabState();
}

class Device4gConfigTabState extends State<Device4gConfigTab> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameCtrl;
  late final TextEditingController _timeSendCtrl;
  late final TextEditingController _udpMainHostCtrl;
  late final TextEditingController _udpMainPortCtrl;
  late final TextEditingController _udpSupHostCtrl;
  late final TextEditingController _udpSupPortCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _timeSendCtrl = TextEditingController();
    _udpMainHostCtrl = TextEditingController();
    _udpMainPortCtrl = TextEditingController();
    _udpSupHostCtrl = TextEditingController();
    _udpSupPortCtrl = TextEditingController();
    _syncControllers(widget.draft);
  }

  @override
  void didUpdateWidget(covariant Device4gConfigTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.formRevision != oldWidget.formRevision) {
      _syncControllers(widget.draft);
    }
  }

  void _syncControllers(Device4gConfigEntity config) {
    _nameCtrl.text = config.name;
    _timeSendCtrl.text = config.timeSend > 0 ? config.timeSend.toString() : '';
    _udpMainHostCtrl.text = config.udpMainHost;
    _udpMainPortCtrl.text = config.udpMainPort > 0
        ? config.udpMainPort.toString()
        : '';
    _udpSupHostCtrl.text = config.udpSupHost ?? '';
    _udpSupPortCtrl.text = config.udpSupPort?.toString() ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _timeSendCtrl.dispose();
    _udpMainHostCtrl.dispose();
    _udpMainPortCtrl.dispose();
    _udpSupHostCtrl.dispose();
    _udpSupPortCtrl.dispose();
    super.dispose();
  }

  /// Kiểm tra trường cấu hình đang được chọn.
  bool validateForm() => _formKey.currentState?.validate() ?? false;

  static const List<ConfigSelectOption<Device4gConfigType>> _configOptions = [
    ConfigSelectOption(
      value: Device4gConfigType.name,
      label: 'Tên thiết bị',
      badge: '1',
    ),
    ConfigSelectOption(
      value: Device4gConfigType.udpMain,
      label: 'Server UDP chính',
      badge: '2',
    ),
    ConfigSelectOption(
      value: Device4gConfigType.udpSup,
      label: 'Server UDP phụ',
      badge: '3',
    ),
    ConfigSelectOption(
      value: Device4gConfigType.typeAis,
      label: 'Loại module AIS',
      badge: '4',
    ),
    ConfigSelectOption(
      value: Device4gConfigType.timeSend,
      label: 'Thời gian gửi tin định kỳ',
      badge: '5',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final d = widget.draft;

    return Form(
      key: _formKey,
      child: Container(
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConfigCustomDropdown<Device4gConfigType>(
              label: 'Loại cấu hình',
              value: widget.selectedConfigType,
              options: _configOptions,
              onChanged: widget.onConfigTypeChanged,
            ),
            SizedBox(height: 14.h),
            _buildSelectedField(d),
          ],
        ),
      ),
    );
  }

  Widget _buildSelectedField(Device4gConfigEntity d) {
    return switch (widget.selectedConfigType) {
      Device4gConfigType.name => ConfigTextField(
        label: 'Tên thiết bị',
        hintText: 'VD: COT THU A',
        controller: _nameCtrl,
        validator: Validators.validateDeviceName,
        onChanged: (v) => widget.onChanged(d.copyWith(name: v.trim())),
      ),
      Device4gConfigType.udpMain => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: ConfigTextField(
              label: 'Server UDP chính',
              hintText: 'IP hoặc domain',
              controller: _udpMainHostCtrl,
              validator: (v) =>
                  Validators.validateRequired(v, label: 'Server UDP chính'),
              onChanged: (v) =>
                  widget.onChanged(d.copyWith(udpMainHost: v.trim())),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            flex: 2,
            child: ConfigTextField(
              label: 'Port UDP chính',
              hintText: 'Nhập',
              controller: _udpMainPortCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) => Validators.validateUdpPort(v, required: true),
              onChanged: (v) {
                final trimmed = v.trim();
                if (trimmed.isEmpty) {
                  widget.onChanged(d.copyWith(udpMainPort: 0));
                  return;
                }
                final port = int.tryParse(trimmed);
                if (port != null) {
                  widget.onChanged(d.copyWith(udpMainPort: port));
                }
              },
            ),
          ),
        ],
      ),
      Device4gConfigType.udpSup => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: ConfigTextField(
              label: 'Server UDP phụ',
              trailingLabel: 'Tuỳ chọn',
              hintText: 'Không bắt buộc',
              controller: _udpSupHostCtrl,
              validator: (v) => _udpSupPortCtrl.text.trim().isNotEmpty
                  ? Validators.validateRequired(v, label: 'Server UDP phụ')
                  : null,
              onChanged: (v) {
                final trimmed = v.trim();
                widget.onChanged(
                  trimmed.isEmpty
                      ? d.copyWith(clearUdpSupHost: true)
                      : d.copyWith(udpSupHost: trimmed),
                );
              },
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            flex: 2,
            child: ConfigTextField(
              label: 'Port UDP phụ',
              hintText: 'Nhập',
              controller: _udpSupPortCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              validator: (v) => Validators.validateUdpPort(
                v,
                required: _udpSupHostCtrl.text.trim().isNotEmpty,
              ),
              onChanged: (v) {
                final trimmed = v.trim();
                final port = int.tryParse(trimmed);
                widget.onChanged(
                  trimmed.isEmpty
                      ? d.copyWith(clearUdpSupPort: true)
                      : (port != null ? d.copyWith(udpSupPort: port) : d),
                );
              },
            ),
          ),
        ],
      ),
      Device4gConfigType.typeAis => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Loại module AIS',
            style: AppTextStyles.s12w500(color: AppColors.textSecondary),
          ),
          SizedBox(height: 6.h),
          ConfigSegmentToggle<BoardAisModuleType>(
            value: d.typeAis,
            options: BoardAisModuleType.values
                .map((e) => (value: e, label: e.label))
                .toList(),
            onChanged: (val) => widget.onChanged(d.copyWith(typeAis: val)),
          ),
        ],
      ),
      Device4gConfigType.timeSend => ConfigTextField(
        label: 'Thời gian gửi tin định kỳ',
        suffixText: 's',
        hintText: '180',
        controller: _timeSendCtrl,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        validator: Validators.validateTimeSend,
        onChanged: (v) {
          final parsed = int.tryParse(v.trim());
          if (parsed != null) {
            widget.onChanged(d.copyWith(timeSend: parsed));
          }
        },
      ),
    };
  }
}
