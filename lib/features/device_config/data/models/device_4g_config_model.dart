import '../../domain/entities/device_4g_config_entity.dart';

class Device4gConfigModel {
  final Device4gConfigEntity entity;

  const Device4gConfigModel(this.entity);

  factory Device4gConfigModel.fromEntity(Device4gConfigEntity entity) {
    return Device4gConfigModel(entity);
  }

  factory Device4gConfigModel.fromJson(Map<String, dynamic> json) {
    final infoJson = (json['info'] as Map<String, dynamic>?) ?? const {};
    final cellularJson =
        (json['cellular'] as Map<String, dynamic>?) ?? const {};
    final serverJson = (json['server'] as Map<String, dynamic>?) ?? const {};
    final powerJson = (json['power'] as Map<String, dynamic>?) ?? const {};
    final alertsJson = (json['alerts'] as Map<String, dynamic>?) ?? const {};
    final systemJson = (json['system'] as Map<String, dynamic>?) ?? const {};

    return Device4gConfigModel(
      Device4gConfigEntity(
        info: Device4gReadOnlyInfo(
          imei: infoJson['imei']?.toString() ?? '',
          simIccid: infoJson['sim_iccid']?.toString() ?? '',
          networkOperator: infoJson['network_operator']?.toString() ?? '',
          signalDbm: (infoJson['signal_dbm'] as num?)?.toInt() ?? -90,
          firmwareVersion: infoJson['firmware_version']?.toString() ?? '',
          ipAddress: infoJson['ip_address']?.toString(),
          lastOnlineAt: infoJson['last_online_at'] != null
              ? DateTime.tryParse(infoJson['last_online_at'].toString())
              : null,
        ),
        cellular: CellularConfig(
          apn: cellularJson['apn']?.toString() ?? '',
          authType: CellularAuthType.fromCode(
            cellularJson['auth_type']?.toString(),
          ),
          apnUsername: cellularJson['apn_username']?.toString(),
          apnPassword: cellularJson['apn_password']?.toString(),
          networkMode: CellularNetworkMode.fromCode(
            cellularJson['network_mode']?.toString(),
          ),
          allowRoaming: cellularJson['allow_roaming'] == true,
        ),
        server: ServerConfig(
          protocol: ServerProtocol.fromCode(serverJson['protocol']?.toString()),
          primaryHost: serverJson['primary_host']?.toString() ?? '',
          primaryPort: (serverJson['primary_port'] as num?)?.toInt() ?? 5000,
          backupHost: serverJson['backup_host']?.toString(),
          backupPort: (serverJson['backup_port'] as num?)?.toInt(),
          heartbeatIntervalSec:
              (serverJson['heartbeat_interval_sec'] as num?)?.toInt() ?? 60,
          reportIntervalSec:
              (serverJson['report_interval_sec'] as num?)?.toInt() ?? 300,
        ),
        power: PowerConfig(
          powerMode: DevicePowerMode.fromCode(
            powerJson['power_mode']?.toString(),
          ),
          lowBatteryVoltage:
              (powerJson['low_battery_voltage'] as num?)?.toDouble() ?? 11.5,
          sleepCycleMin: (powerJson['sleep_cycle_min'] as num?)?.toInt(),
        ),
        alerts: AlertConfig(
          enableOfflineAlert: alertsJson['enable_offline_alert'] != false,
          enableLowBatteryAlert:
              alertsJson['enable_low_battery_alert'] != false,
          enableTamperAlert: alertsJson['enable_tamper_alert'] == true,
          enableOffPositionAlert: alertsJson['enable_off_position_alert'] != false,
        ),
        system: SystemConfig(
          timezoneOffset: (systemJson['timezone_offset'] as num?)?.toInt() ?? 7,
          autoRebootEnabled: systemJson['auto_reboot_enabled'] == true,
          autoRebootHour: (systemJson['auto_reboot_hour'] as num?)?.toInt(),
        ),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'cellular': {
        'apn': entity.cellular.apn,
        'auth_type': entity.cellular.authType.code,
        'apn_username': entity.cellular.apnUsername,
        'apn_password': entity.cellular.apnPassword,
        'network_mode': entity.cellular.networkMode.code,
        'allow_roaming': entity.cellular.allowRoaming,
      },
      'server': {
        'protocol': entity.server.protocol.code,
        'primary_host': entity.server.primaryHost,
        'primary_port': entity.server.primaryPort,
        'backup_host': entity.server.backupHost,
        'backup_port': entity.server.backupPort,
        'heartbeat_interval_sec': entity.server.heartbeatIntervalSec,
        'report_interval_sec': entity.server.reportIntervalSec,
      },
      'power': {
        'power_mode': entity.power.powerMode.code,
        'low_battery_voltage': entity.power.lowBatteryVoltage,
        'sleep_cycle_min': entity.power.sleepCycleMin,
      },
      'alerts': {
        'enable_offline_alert': entity.alerts.enableOfflineAlert,
        'enable_low_battery_alert': entity.alerts.enableLowBatteryAlert,
        'enable_tamper_alert': entity.alerts.enableTamperAlert,
        'enable_off_position_alert': entity.alerts.enableOffPositionAlert,
      },
      'system': {
        'timezone_offset': entity.system.timezoneOffset,
        'auto_reboot_enabled': entity.system.autoRebootEnabled,
        'auto_reboot_hour': entity.system.autoRebootHour,
      },
    };
  }

  Device4gConfigEntity toEntity() => entity;
}
