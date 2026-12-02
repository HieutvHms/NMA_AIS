import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../../../core/utils/validators.dart';
import '../../../domain/entities/device_4g_config_entity.dart';
import '../common/config_accordion_card.dart';
import '../common/config_form_fields.dart';

/// Tab cấu hình thiết bị 4G — đồng bộ theo `ConfigDevice4GFields` của BE.
class Device4gConfigTab extends StatefulWidget {
  final Device4gConfigEntity draft;
  final int formRevision;
  final ValueChanged<Device4gConfigEntity> onChanged;

  const Device4gConfigTab({
    super.key,
    required this.draft,
    required this.formRevision,
    required this.onChanged,
  });

  @override
  State<Device4gConfigTab> createState() => Device4gConfigTabState();
}

class Device4gConfigTabState extends State<Device4gConfigTab> {
  final _formKey = GlobalKey<FormState>();

  bool _expandGeneral = true;
  bool _expandServers = true;

  late final TextEditingController _nameCtrl;
  late final TextEditingController _timeSendCtrl;
  late final TextEditingController _serverTcpHostCtrl;
  late final TextEditingController _serverTcpPortCtrl;
  late final TextEditingController _udpMainHostCtrl;
  late final TextEditingController _udpMainPortCtrl;
  late final TextEditingController _udpSupHostCtrl;
  late final TextEditingController _udpSupPortCtrl;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController();
    _timeSendCtrl = TextEditingController();
    _serverTcpHostCtrl = TextEditingController();
    _serverTcpPortCtrl = TextEditingController();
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
    _timeSendCtrl.text = config.timeSend.toString();
    _serverTcpHostCtrl.text = config.serverTcpHost;
    _serverTcpPortCtrl.text = config.serverTcpPort.toString();
    _udpMainHostCtrl.text = config.udpMainHost;
    _udpMainPortCtrl.text = config.udpMainPort.toString();
    _udpSupHostCtrl.text = config.udpSupHost ?? '';
    _udpSupPortCtrl.text = config.udpSupPort?.toString() ?? '';
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _timeSendCtrl.dispose();
    _serverTcpHostCtrl.dispose();
    _serverTcpPortCtrl.dispose();
    _udpMainHostCtrl.dispose();
    _udpMainPortCtrl.dispose();
    _udpSupHostCtrl.dispose();
    _udpSupPortCtrl.dispose();
    super.dispose();
  }

  /// Kiểm tra toàn bộ form. Tự mở các nhóm nếu có trường không hợp lệ.
  bool validateForm() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      setState(() {
        _expandGeneral = true;
        _expandServers = true;
      });
    }
    return isValid;
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.draft;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Thiết bị & Gửi tin (Name / TypeAIS / TimeSend)
          ConfigAccordionCard(
            title: 'Thiết bị & Gửi tin',
            isExpanded: _expandGeneral,
            onToggle: () => setState(() => _expandGeneral = !_expandGeneral),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConfigTextField(
                  label: 'Tên thiết bị',
                  hintText: 'TRAM PHAO HON DAU',
                  controller: _nameCtrl,
                  validator: Validators.validateDeviceName,
                  onChanged: (v) =>
                      widget.onChanged(d.copyWith(name: v.trim())),
                ),
                SizedBox(height: 12.h),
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
                  onChanged: (val) =>
                      widget.onChanged(d.copyWith(typeAis: val)),
                ),
                SizedBox(height: 12.h),
                ConfigTextField(
                  label: 'Thời gian gửi tin định kỳ',
                  suffixText: 's',
                  hintText: '180',
                  controller: _timeSendCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) => Validators.validatePositiveInt(
                    v,
                    label: 'Thời gian gửi tin',
                  ),
                  onChanged: (v) {
                    final parsed = int.tryParse(v.trim());
                    if (parsed != null) {
                      widget.onChanged(d.copyWith(timeSend: parsed));
                    }
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),

          // 2. Cấu hình máy chủ (ServerTCP / UDPPortMain / UDPPortSup)
          ConfigAccordionCard(
            title: 'Cấu hình máy chủ',
            isExpanded: _expandServers,
            onToggle: () => setState(() => _expandServers = !_expandServers),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: ConfigTextField(
                        label: 'Server UDP chính',
                        hintText: 'IP hoặc domain',
                        controller: _udpMainHostCtrl,
                        validator: (v) => Validators.validateRequired(
                          v,
                          label: 'Địa chỉ UDP chính',
                        ),
                        onChanged: (v) =>
                            widget.onChanged(d.copyWith(udpMainHost: v.trim())),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      flex: 2,
                      child: ConfigTextField(
                        label: 'Port UDP chính',
                        hintText: '5001',
                        controller: _udpMainPortCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) =>
                            Validators.validateUdpPort(v, required: true),
                        onChanged: (v) {
                          final port = int.tryParse(v.trim());
                          if (port != null) {
                            widget.onChanged(d.copyWith(udpMainPort: port));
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
                      flex: 3,
                      child: ConfigTextField(
                        label: 'Server UDP phụ',
                        trailingLabel: 'Tuỳ chọn',
                        hintText: 'Không bắt buộc',
                        controller: _udpSupHostCtrl,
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
                        hintText: '5002',
                        controller: _udpSupPortCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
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
                                : (port != null
                                      ? d.copyWith(udpSupPort: port)
                                      : d),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
