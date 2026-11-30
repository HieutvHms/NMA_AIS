import 'package:equatable/equatable.dart';

enum CellularAuthType {
  none('none', 'Không'),
  pap('pap', 'PAP'),
  chap('chap', 'CHAP');

  final String code;
  final String label;
  const CellularAuthType(this.code, this.label);

  static CellularAuthType fromCode(String? code) {
    return CellularAuthType.values.firstWhere(
      (e) => e.code == code?.toLowerCase(),
      orElse: () => CellularAuthType.none,
    );
  }
}

enum CellularNetworkMode {
  auto('auto', 'Tự động'),
  lteOnly('lte_only', 'Chỉ 4G (LTE)'),
  lte3g('lte_3g', '4G / 3G');

  final String code;
  final String label;
  const CellularNetworkMode(this.code, this.label);

  static CellularNetworkMode fromCode(String? code) {
    return CellularNetworkMode.values.firstWhere(
      (e) => e.code == code?.toLowerCase(),
      orElse: () => CellularNetworkMode.auto,
    );
  }
}

enum ServerProtocol {
  tcp('tcp', 'TCP'),
  mqtt('mqtt', 'MQTT'),
  http('http', 'HTTP');

  final String code;
  final String label;
  const ServerProtocol(this.code, this.label);

  static ServerProtocol fromCode(String? code) {
    return ServerProtocol.values.firstWhere(
      (e) => e.code == code?.toLowerCase(),
      orElse: () => ServerProtocol.tcp,
    );
  }
}

enum DevicePowerMode {
  normal('normal', 'Tiêu chuẩn'),
  eco('eco', 'Tiết kiệm điện'),
  deepSleep('deep_sleep', 'Ngủ sâu');

  final String code;
  final String label;
  const DevicePowerMode(this.code, this.label);

  static DevicePowerMode fromCode(String? code) {
    return DevicePowerMode.values.firstWhere(
      (e) => e.code == code?.toLowerCase(),
      orElse: () => DevicePowerMode.normal,
    );
  }
}

class Device4gReadOnlyInfo extends Equatable {
  final String imei;
  final String simIccid;
  final String networkOperator;
  final int signalDbm;
  final String firmwareVersion;
  final String? ipAddress;
  final DateTime? lastOnlineAt;

  const Device4gReadOnlyInfo({
    required this.imei,
    required this.simIccid,
    required this.networkOperator,
    required this.signalDbm,
    required this.firmwareVersion,
    this.ipAddress,
    this.lastOnlineAt,
  });

  @override
  List<Object?> get props => [
    imei,
    simIccid,
    networkOperator,
    signalDbm,
    firmwareVersion,
    ipAddress,
    lastOnlineAt,
  ];
}

class CellularConfig extends Equatable {
  final String apn;
  final CellularAuthType authType;
  final String? apnUsername;
  final String? apnPassword;
  final CellularNetworkMode networkMode;
  final bool allowRoaming;

  const CellularConfig({
    required this.apn,
    required this.authType,
    this.apnUsername,
    this.apnPassword,
    required this.networkMode,
    required this.allowRoaming,
  });

  CellularConfig copyWith({
    String? apn,
    CellularAuthType? authType,
    String? apnUsername,
    String? apnPassword,
    CellularNetworkMode? networkMode,
    bool? allowRoaming,
  }) {
    return CellularConfig(
      apn: apn ?? this.apn,
      authType: authType ?? this.authType,
      apnUsername: apnUsername ?? this.apnUsername,
      apnPassword: apnPassword ?? this.apnPassword,
      networkMode: networkMode ?? this.networkMode,
      allowRoaming: allowRoaming ?? this.allowRoaming,
    );
  }

  @override
  List<Object?> get props => [
    apn,
    authType,
    apnUsername,
    apnPassword,
    networkMode,
    allowRoaming,
  ];
}

class ServerConfig extends Equatable {
  final ServerProtocol protocol;
  final String primaryHost;
  final int primaryPort;
  final String? backupHost;
  final int? backupPort;
  final int heartbeatIntervalSec;
  final int reportIntervalSec;

  const ServerConfig({
    required this.protocol,
    required this.primaryHost,
    required this.primaryPort,
    this.backupHost,
    this.backupPort,
    required this.heartbeatIntervalSec,
    required this.reportIntervalSec,
  });

  ServerConfig copyWith({
    ServerProtocol? protocol,
    String? primaryHost,
    int? primaryPort,
    String? backupHost,
    int? backupPort,
    bool clearBackupHost = false,
    bool clearBackupPort = false,
    int? heartbeatIntervalSec,
    int? reportIntervalSec,
  }) {
    return ServerConfig(
      protocol: protocol ?? this.protocol,
      primaryHost: primaryHost ?? this.primaryHost,
      primaryPort: primaryPort ?? this.primaryPort,
      backupHost: clearBackupHost ? null : (backupHost ?? this.backupHost),
      backupPort: clearBackupPort ? null : (backupPort ?? this.backupPort),
      heartbeatIntervalSec: heartbeatIntervalSec ?? this.heartbeatIntervalSec,
      reportIntervalSec: reportIntervalSec ?? this.reportIntervalSec,
    );
  }

  @override
  List<Object?> get props => [
    protocol,
    primaryHost,
    primaryPort,
    backupHost,
    backupPort,
    heartbeatIntervalSec,
    reportIntervalSec,
  ];
}

class PowerConfig extends Equatable {
  final DevicePowerMode powerMode;
  final double lowBatteryVoltage;
  final int? sleepCycleMin;

  const PowerConfig({
    required this.powerMode,
    required this.lowBatteryVoltage,
    this.sleepCycleMin,
  });

  PowerConfig copyWith({
    DevicePowerMode? powerMode,
    double? lowBatteryVoltage,
    int? sleepCycleMin,
    bool clearSleepCycle = false,
  }) {
    return PowerConfig(
      powerMode: powerMode ?? this.powerMode,
      lowBatteryVoltage: lowBatteryVoltage ?? this.lowBatteryVoltage,
      sleepCycleMin: clearSleepCycle
          ? null
          : (sleepCycleMin ?? this.sleepCycleMin),
    );
  }

  @override
  List<Object?> get props => [powerMode, lowBatteryVoltage, sleepCycleMin];
}

class AlertConfig extends Equatable {
  final bool enableOfflineAlert;
  final bool enableLowBatteryAlert;
  final bool enableTamperAlert;
  final bool enableOffPositionAlert;

  const AlertConfig({
    required this.enableOfflineAlert,
    required this.enableLowBatteryAlert,
    required this.enableTamperAlert,
    required this.enableOffPositionAlert,
  });

  AlertConfig copyWith({
    bool? enableOfflineAlert,
    bool? enableLowBatteryAlert,
    bool? enableTamperAlert,
    bool? enableOffPositionAlert,
  }) {
    return AlertConfig(
      enableOfflineAlert: enableOfflineAlert ?? this.enableOfflineAlert,
      enableLowBatteryAlert:
          enableLowBatteryAlert ?? this.enableLowBatteryAlert,
      enableTamperAlert: enableTamperAlert ?? this.enableTamperAlert,
      enableOffPositionAlert:
          enableOffPositionAlert ?? this.enableOffPositionAlert,
    );
  }

  @override
  List<Object?> get props => [
    enableOfflineAlert,
    enableLowBatteryAlert,
    enableTamperAlert,
    enableOffPositionAlert,
  ];
}

class SystemConfig extends Equatable {
  final int timezoneOffset;
  final bool autoRebootEnabled;
  final int? autoRebootHour;

  const SystemConfig({
    required this.timezoneOffset,
    required this.autoRebootEnabled,
    this.autoRebootHour,
  });

  SystemConfig copyWith({
    int? timezoneOffset,
    bool? autoRebootEnabled,
    int? autoRebootHour,
    bool clearAutoRebootHour = false,
  }) {
    return SystemConfig(
      timezoneOffset: timezoneOffset ?? this.timezoneOffset,
      autoRebootEnabled: autoRebootEnabled ?? this.autoRebootEnabled,
      autoRebootHour: clearAutoRebootHour
          ? null
          : (autoRebootHour ?? this.autoRebootHour),
    );
  }

  @override
  List<Object?> get props => [timezoneOffset, autoRebootEnabled, autoRebootHour];
}

class Device4gConfigEntity extends Equatable {
  final Device4gReadOnlyInfo info;
  final CellularConfig cellular;
  final ServerConfig server;
  final PowerConfig power;
  final AlertConfig alerts;
  final SystemConfig system;

  const Device4gConfigEntity({
    required this.info,
    required this.cellular,
    required this.server,
    required this.power,
    required this.alerts,
    required this.system,
  });

  Device4gConfigEntity copyWith({
    Device4gReadOnlyInfo? info,
    CellularConfig? cellular,
    ServerConfig? server,
    PowerConfig? power,
    AlertConfig? alerts,
    SystemConfig? system,
  }) {
    return Device4gConfigEntity(
      info: info ?? this.info,
      cellular: cellular ?? this.cellular,
      server: server ?? this.server,
      power: power ?? this.power,
      alerts: alerts ?? this.alerts,
      system: system ?? this.system,
    );
  }

  @override
  List<Object?> get props => [info, cellular, server, power, alerts, system];
}
