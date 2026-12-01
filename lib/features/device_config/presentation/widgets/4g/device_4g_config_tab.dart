import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../../../core/utils/validators.dart';
import '../../../domain/entities/device_4g_config_entity.dart';
import '../common/config_accordion_card.dart';
import '../common/config_form_fields.dart';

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

  late final TextEditingController _deviceNameCtrl;
  late final TextEditingController _reportIntervalCtrl;
  late final TextEditingController _tcpAddressCtrl;
  late final TextEditingController _tcpPortCtrl;
  late final TextEditingController _udpMainAddressCtrl;
  late final TextEditingController _udpMainPortCtrl;
  late final TextEditingController _udpExtAddressCtrl;
  late final TextEditingController _udpExtPortCtrl;

  @override
  void initState() {
    super.initState();
    _deviceNameCtrl = TextEditingController();
    _reportIntervalCtrl = TextEditingController();
    _tcpAddressCtrl = TextEditingController();
    _tcpPortCtrl = TextEditingController();
    _udpMainAddressCtrl = TextEditingController();
    _udpMainPortCtrl = TextEditingController();
    _udpExtAddressCtrl = TextEditingController();
    _udpExtPortCtrl = TextEditingController();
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
    _deviceNameCtrl.text = config.deviceName;
    _reportIntervalCtrl.text = config.reportIntervalSec.toString();
    _tcpAddressCtrl.text = config.tcpAddress;
    _tcpPortCtrl.text = config.tcpPort.toString();
    _udpMainAddressCtrl.text = config.udpMainAddress;
    _udpMainPortCtrl.text = config.udpMainPort.toString();
    _udpExtAddressCtrl.text = config.udpExtAddress ?? '';
    _udpExtPortCtrl.text = config.udpExtPort?.toString() ?? '';
  }

  @override
  void dispose() {
    _deviceNameCtrl.dispose();
    _reportIntervalCtrl.dispose();
    _tcpAddressCtrl.dispose();
    _tcpPortCtrl.dispose();
    _udpMainAddressCtrl.dispose();
    _udpMainPortCtrl.dispose();
    _udpExtAddressCtrl.dispose();
    _udpExtPortCtrl.dispose();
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
          // 1. Thông tin thiết bị & Gửi tin (SET,2 / SET,6 / SET,7)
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
                  controller: _deviceNameCtrl,
                  validator: Validators.validateDeviceName,
                  onChanged: (v) =>
                      widget.onChanged(d.copyWith(deviceName: v.trim())),
                ),
                SizedBox(height: 12.h),
                Text(
                  'Loại module AIS',
                  style: AppTextStyles.s12w500(color: AppColors.textSecondary),
                ),
                SizedBox(height: 6.h),
                ConfigSegmentToggle<BoardAisModuleType>(
                  value: d.aisType,
                  options: BoardAisModuleType.values
                      .map((e) => (value: e, label: e.label))
                      .toList(),
                  onChanged: (val) =>
                      widget.onChanged(d.copyWith(aisType: val)),
                ),
                SizedBox(height: 12.h),
                ConfigTextField(
                  label: 'Thời gian gửi tin định kỳ',
                  suffixText: 's',
                  hintText: '180',
                  controller: _reportIntervalCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (v) => Validators.validatePositiveInt(
                    v,
                    label: 'Thời gian gửi tin',
                  ),
                  onChanged: (v) {
                    final parsed = int.tryParse(v.trim());
                    if (parsed != null) {
                      widget.onChanged(d.copyWith(reportIntervalSec: parsed));
                    }
                  },
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),

          // 2. Cấu hình máy chủ TCP & UDP (SET,1 / SET,4 / SET,5)
          ConfigAccordionCard(
            title: 'Cấu hình máy chủ',
            isExpanded: _expandServers,
            onToggle: () => setState(() => _expandServers = !_expandServers),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // SET,1: Server TCP
                // Row(
                //   crossAxisAlignment: CrossAxisAlignment.start,
                //   children: [
                //     Expanded(
                //       flex: 3,
                //       child: ConfigTextField(
                //         label: 'Server TCP (Địa chỉ)',
                //         hintText: 'IP hoặc domain',
                //         controller: _tcpAddressCtrl,
                //         validator: (v) => Validators.validateRequired(
                //           v,
                //           label: 'Địa chỉ TCP',
                //         ),
                //         onChanged: (v) =>
                //             widget.onChanged(d.copyWith(tcpAddress: v.trim())),
                //       ),
                //     ),
                //     SizedBox(width: 10.w),
                //     Expanded(
                //       flex: 2,
                //       child: ConfigTextField(
                //         label: 'Port TCP',
                //         hintText: '5050',
                //         controller: _tcpPortCtrl,
                //         keyboardType: TextInputType.number,
                //         inputFormatters: [
                //           FilteringTextInputFormatter.digitsOnly,
                //         ],
                //         validator: (v) =>
                //             Validators.validateUdpPort(v, required: true),
                //         onChanged: (v) {
                //           final port = int.tryParse(v.trim());
                //           if (port != null) {
                //             widget.onChanged(d.copyWith(tcpPort: port));
                //           }
                //         },
                //       ),
                //     ),
                //   ],
                // ),
                // SizedBox(height: 12.h),

                // SET,4: Server UDP chính
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: ConfigTextField(
                        label: 'Server UDP chính',
                        hintText: 'IP hoặc domain',
                        controller: _udpMainAddressCtrl,
                        validator: (v) => Validators.validateRequired(
                          v,
                          label: 'Địa chỉ UDP chính',
                        ),
                        onChanged: (v) => widget.onChanged(
                          d.copyWith(udpMainAddress: v.trim()),
                        ),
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

                // SET,5: Server UDP phụ (tuỳ chọn)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: ConfigTextField(
                        label: 'Server UDP phụ',
                        trailingLabel: 'Tuỳ chọn',
                        hintText: 'Không bắt buộc',
                        controller: _udpExtAddressCtrl,
                        onChanged: (v) {
                          final trimmed = v.trim();
                          widget.onChanged(
                            trimmed.isEmpty
                                ? d.copyWith(clearUdpExtAddress: true)
                                : d.copyWith(udpExtAddress: trimmed),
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
                        controller: _udpExtPortCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => Validators.validateUdpPort(
                          v,
                          required: _udpExtAddressCtrl.text.trim().isNotEmpty,
                        ),
                        onChanged: (v) {
                          final trimmed = v.trim();
                          final port = int.tryParse(trimmed);
                          widget.onChanged(
                            trimmed.isEmpty
                                ? d.copyWith(clearUdpExtPort: true)
                                : (port != null
                                      ? d.copyWith(udpExtPort: port)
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
