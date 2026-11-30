import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import '../../../../../app/theme/app_colors.dart';
import '../../../../../app/theme/text_style.dart';
import '../../../../../core/utils/validators.dart';
import '../../../domain/entities/device_4g_config_entity.dart';
import '../common/config_accordion_card.dart';
import '../common/config_form_fields.dart';

class Device4gConfigTab extends StatefulWidget {
  final Device4gConfigEntity draft;
  final int formRevision;
  final bool isRefreshing;
  final bool isRebooting;
  final ValueChanged<Device4gConfigEntity> onChanged;
  final VoidCallback onReloadConfig;
  final VoidCallback onRebootDevice;

  const Device4gConfigTab({
    super.key,
    required this.draft,
    required this.formRevision,
    required this.isRefreshing,
    required this.isRebooting,
    required this.onChanged,
    required this.onReloadConfig,
    required this.onRebootDevice,
  });

  @override
  State<Device4gConfigTab> createState() => Device4gConfigTabState();
}

class Device4gConfigTabState extends State<Device4gConfigTab> {
  final _formKey = GlobalKey<FormState>();

  // Trạng thái mở/đóng từng nhóm
  bool _expandInfo = false;
  bool _expandCellular = true;
  bool _expandServer = false;

  late final TextEditingController _apnCtrl;
  late final TextEditingController _apnUserCtrl;
  late final TextEditingController _apnPassCtrl;
  late final TextEditingController _primaryHostCtrl;
  late final TextEditingController _primaryPortCtrl;
  late final TextEditingController _backupHostCtrl;
  late final TextEditingController _backupPortCtrl;
  late final TextEditingController _heartbeatCtrl;
  late final TextEditingController _reportIntervalCtrl;
  late final TextEditingController _lowBatteryCtrl;
  late final TextEditingController _sleepCycleCtrl;

  @override
  void initState() {
    super.initState();
    _apnCtrl = TextEditingController();
    _apnUserCtrl = TextEditingController();
    _apnPassCtrl = TextEditingController();
    _primaryHostCtrl = TextEditingController();
    _primaryPortCtrl = TextEditingController();
    _backupHostCtrl = TextEditingController();
    _backupPortCtrl = TextEditingController();
    _heartbeatCtrl = TextEditingController();
    _reportIntervalCtrl = TextEditingController();
    _lowBatteryCtrl = TextEditingController();
    _sleepCycleCtrl = TextEditingController();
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
    _apnCtrl.text = config.cellular.apn;
    _apnUserCtrl.text = config.cellular.apnUsername ?? '';
    _apnPassCtrl.text = config.cellular.apnPassword ?? '';
    _primaryHostCtrl.text = config.server.primaryHost;
    _primaryPortCtrl.text = config.server.primaryPort.toString();
    _backupHostCtrl.text = config.server.backupHost ?? '';
    _backupPortCtrl.text = config.server.backupPort?.toString() ?? '';
    _heartbeatCtrl.text = config.server.heartbeatIntervalSec.toString();
    _reportIntervalCtrl.text = config.server.reportIntervalSec.toString();
    _lowBatteryCtrl.text = config.power.lowBatteryVoltage.toStringAsFixed(1);
    _sleepCycleCtrl.text = config.power.sleepCycleMin?.toString() ?? '';
  }

  @override
  void dispose() {
    _apnCtrl.dispose();
    _apnUserCtrl.dispose();
    _apnPassCtrl.dispose();
    _primaryHostCtrl.dispose();
    _primaryPortCtrl.dispose();
    _backupHostCtrl.dispose();
    _backupPortCtrl.dispose();
    _heartbeatCtrl.dispose();
    _reportIntervalCtrl.dispose();
    _lowBatteryCtrl.dispose();
    _sleepCycleCtrl.dispose();
    super.dispose();
  }

  /// Kiểm tra toàn bộ form. Nếu có lỗi ở section đang đóng, tự mở để user thấy ngay.
  bool validateForm() {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      setState(() {
        _expandCellular = true;
        _expandServer = true;
      });
    }
    return isValid;
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.draft;
    final info = d.info;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Thông tin thiết bị
          ConfigAccordionCard(
            title: 'Thông tin thiết bị',
            isExpanded: _expandInfo,
            onToggle: () => setState(() => _expandInfo = !_expandInfo),
            child: Column(
              children: [
                _ReadOnlyInfoRow(label: 'IMEI', value: info.imei),
                _ReadOnlyInfoRow(label: 'SIM ICCID', value: info.simIccid),
                _ReadOnlyInfoRow(
                  label: 'Nhà mạng',
                  value: info.networkOperator,
                ),
                _ReadOnlyInfoRow(
                  label: 'Cường độ sóng',
                  value: '${info.signalDbm} dBm',
                ),
                _ReadOnlyInfoRow(
                  label: 'Firmware',
                  value: info.firmwareVersion,
                ),
                _ReadOnlyInfoRow(
                  label: 'Địa chỉ IP',
                  value: info.ipAddress ?? 'Chưa cấp phát',
                ),
                _ReadOnlyInfoRow(
                  label: 'Hoạt động gần nhất',
                  value: info.lastOnlineAt != null
                      ? DateFormat(
                          'dd/MM/yyyy HH:mm',
                        ).format(info.lastOnlineAt!)
                      : 'Chưa có dữ liệu',
                  isLast: true,
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),

          // 2. Mạng di động
          ConfigAccordionCard(
            title: 'Mạng di động',
            isExpanded: _expandCellular,
            onToggle: () => setState(() => _expandCellular = !_expandCellular),
            child: Column(
              children: [
                ConfigTextField(
                  label: 'APN',
                  hintText: 'v-internet',
                  controller: _apnCtrl,
                  validator: (v) =>
                      Validators.validateRequired(v, label: 'APN'),
                  onChanged: (v) => widget.onChanged(
                    d.copyWith(cellular: d.cellular.copyWith(apn: v.trim())),
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: ConfigDropdownField<CellularAuthType>(
                        label: 'Xác thực',
                        value: d.cellular.authType,
                        items: CellularAuthType.values
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(
                                  e.label,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val == null) return;
                          widget.onChanged(
                            d.copyWith(
                              cellular: d.cellular.copyWith(authType: val),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ConfigDropdownField<CellularNetworkMode>(
                        label: 'Chế độ mạng',
                        value: d.cellular.networkMode,
                        items: CellularNetworkMode.values
                            .map(
                              (e) => DropdownMenuItem(
                                value: e,
                                child: Text(
                                  e.label,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                        onChanged: (val) {
                          if (val == null) return;
                          widget.onChanged(
                            d.copyWith(
                              cellular: d.cellular.copyWith(networkMode: val),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
                if (d.cellular.authType != CellularAuthType.none) ...[
                  SizedBox(height: 12.h),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ConfigTextField(
                          label: 'Tên đăng nhập APN',
                          controller: _apnUserCtrl,
                          validator: (v) => Validators.validateRequired(
                            v,
                            label: 'Tên đăng nhập',
                          ),
                          onChanged: (v) => widget.onChanged(
                            d.copyWith(
                              cellular: d.cellular.copyWith(
                                apnUsername: v.trim(),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      Expanded(
                        child: ConfigTextField(
                          label: 'Mật khẩu APN',
                          controller: _apnPassCtrl,
                          obscureText: true,
                          validator: (v) =>
                              Validators.validateRequired(v, label: 'Mật khẩu'),
                          onChanged: (v) => widget.onChanged(
                            d.copyWith(
                              cellular: d.cellular.copyWith(
                                apnPassword: v.trim(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
                SizedBox(height: 10.h),
                ConfigSwitchRow(
                  label: 'Cho phép roaming',
                  value: d.cellular.allowRoaming,
                  onChanged: (val) => widget.onChanged(
                    d.copyWith(
                      cellular: d.cellular.copyWith(allowRoaming: val),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 10.h),

          // 3. Máy chủ
          ConfigAccordionCard(
            title: 'Máy chủ',
            isExpanded: _expandServer,
            onToggle: () => setState(() => _expandServer = !_expandServer),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Giao thức truyền dữ liệu',
                  style: AppTextStyles.s12w500(color: AppColors.textSecondary),
                ),
                SizedBox(height: 6.h),
                ConfigSegmentToggle<ServerProtocol>(
                  value: d.server.protocol,
                  options: ServerProtocol.values
                      .map((e) => (value: e, label: e.label))
                      .toList(),
                  onChanged: (val) => widget.onChanged(
                    d.copyWith(server: d.server.copyWith(protocol: val)),
                  ),
                ),
                SizedBox(height: 12.h),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 3,
                      child: ConfigTextField(
                        label: 'Máy chủ chính',
                        hintText: 'IP hoặc domain',
                        controller: _primaryHostCtrl,
                        validator: (v) => Validators.validateRequired(
                          v,
                          label: 'Máy chủ chính',
                        ),
                        onChanged: (v) => widget.onChanged(
                          d.copyWith(
                            server: d.server.copyWith(primaryHost: v.trim()),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      flex: 2,
                      child: ConfigTextField(
                        label: 'Cổng chính',
                        controller: _primaryPortCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) =>
                            Validators.validateUdpPort(v, required: true),
                        onChanged: (v) {
                          final port = int.tryParse(v.trim());
                          if (port != null) {
                            widget.onChanged(
                              d.copyWith(
                                server: d.server.copyWith(primaryPort: port),
                              ),
                            );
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
                        label: 'Máy chủ dự phòng',
                        trailingLabel: 'Tuỳ chọn',
                        hintText: 'Không bắt buộc',
                        controller: _backupHostCtrl,
                        onChanged: (v) {
                          final trimmed = v.trim();
                          widget.onChanged(
                            d.copyWith(
                              server: trimmed.isEmpty
                                  ? d.server.copyWith(clearBackupHost: true)
                                  : d.server.copyWith(backupHost: trimmed),
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      flex: 2,
                      child: ConfigTextField(
                        label: 'Cổng dự phòng',
                        controller: _backupPortCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => Validators.validateUdpPort(
                          v,
                          required: _backupHostCtrl.text.trim().isNotEmpty,
                        ),
                        onChanged: (v) {
                          final trimmed = v.trim();
                          final port = int.tryParse(trimmed);
                          widget.onChanged(
                            d.copyWith(
                              server: trimmed.isEmpty
                                  ? d.server.copyWith(clearBackupPort: true)
                                  : (port != null
                                        ? d.server.copyWith(backupPort: port)
                                        : d.server),
                            ),
                          );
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
                        label: 'Heartbeat',
                        suffixText: 's',
                        controller: _heartbeatCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => Validators.validateIntRange(
                          v,
                          label: 'Heartbeat',
                          min: 10,
                          max: 3600,
                        ),
                        onChanged: (v) {
                          final parsed = int.tryParse(v.trim());
                          if (parsed != null) {
                            widget.onChanged(
                              d.copyWith(
                                server: d.server.copyWith(
                                  heartbeatIntervalSec: parsed,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ),
                    SizedBox(width: 10.w),
                    Expanded(
                      child: ConfigTextField(
                        label: 'Chu kỳ gửi tin',
                        suffixText: 's',
                        controller: _reportIntervalCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (v) => Validators.validateIntRange(
                          v,
                          label: 'Chu kỳ gửi tin',
                          min: 10,
                          max: 86400,
                        ),
                        onChanged: (v) {
                          final parsed = int.tryParse(v.trim());
                          if (parsed != null) {
                            widget.onChanged(
                              d.copyWith(
                                server: d.server.copyWith(
                                  reportIntervalSec: parsed,
                                ),
                              ),
                            );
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
        ],
      ),
    );
  }
}

class _ReadOnlyInfoRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isLast;

  const _ReadOnlyInfoRow({
    required this.label,
    required this.value,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: isLast
          ? null
          : const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.divider, width: 1),
              ),
            ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: AppTextStyles.s12w500(color: AppColors.textSecondary),
            ),
          ),
          SizedBox(width: 8.w),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.s12w500(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}
