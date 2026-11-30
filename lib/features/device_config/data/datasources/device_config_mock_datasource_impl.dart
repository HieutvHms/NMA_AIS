import '../../../../core/error/exceptions.dart';
import '../../domain/entities/ais_module_config_entity.dart';
import '../../domain/entities/config_station_entity.dart';
import '../../domain/entities/device_4g_config_entity.dart';
import '../models/ais_module_config_model.dart';
import '../models/device_4g_config_model.dart';
import 'device_config_datasource.dart';

class DeviceConfigMockDataSourceImpl implements DeviceConfigDataSource {
  final Duration simulatedDelay;

  final List<ConfigStationEntity> _stations = [];
  final Map<String, Device4gConfigEntity> _fourGStore = {};
  final Map<String, AisModuleConfigEntity> _aisStore = {};

  DeviceConfigMockDataSourceImpl({
    this.simulatedDelay = const Duration(milliseconds: 450),
  }) {
    _seedInitialData();
  }

  void _seedInitialData() {
    final now = DateTime.now();

    // Trạm 1: Hòn Dấu (Online)
    const station1 = ConfigStationEntity(
      imei: '861234567890123',
      stationName: 'Trạm phao Hòn Dấu',
      isOnline: true,
    );
    _stations.add(station1);
    _fourGStore[station1.imei] = Device4gConfigEntity(
      info: Device4gReadOnlyInfo(
        imei: station1.imei,
        simIccid: '8984048000123456789',
        networkOperator: 'Viettel 4G',
        signalDbm: -71,
        firmwareVersion: 'v2.4.1',
        ipAddress: '10.12.45.18',
        lastOnlineAt: now.subtract(const Duration(minutes: 2)),
      ),
      cellular: const CellularConfig(
        apn: 'v-internet',
        authType: CellularAuthType.none,
        networkMode: CellularNetworkMode.auto,
        allowRoaming: false,
      ),
      server: const ServerConfig(
        protocol: ServerProtocol.tcp,
        primaryHost: 'ais-gw.hmstech.vn',
        primaryPort: 5050,
        backupHost: '113.190.240.12',
        backupPort: 5051,
        heartbeatIntervalSec: 60,
        reportIntervalSec: 180,
      ),
      power: const PowerConfig(
        powerMode: DevicePowerMode.normal,
        lowBatteryVoltage: 11.5,
        sleepCycleMin: null,
      ),
      alerts: const AlertConfig(
        enableOfflineAlert: true,
        enableLowBatteryAlert: true,
        enableTamperAlert: false,
        enableOffPositionAlert: true,
      ),
      system: const SystemConfig(
        timezoneOffset: 7,
        autoRebootEnabled: true,
        autoRebootHour: 3,
      ),
    );
    _aisStore[station1.imei] = const AisModuleConfigEntity(
      aisType: 1,
      mmsi: '995741001',
      name: 'TRAM PHAO HON DAU',
      messageType: 0,
      baseStationMmsi: '574000001',
      latitude: DdmCoordinate(degrees: 20, minutes: 57.9267),
      latDirection: LatDirection.north,
      longitude: DdmCoordinate(degrees: 105, minutes: 47.6323),
      lonDirection: LonDirection.east,
      mode: AisMessageMode.modeA,
      dimensionA: 2,
      dimensionB: 2,
      dimensionC: 2,
      dimensionD: 2,
      floatingRadius: 50,
      interval: 180,
      startMin: 0,
      msg21SlotA: 1000,
      msg6SlotA: 1200,
      msg21SlotB: 1500,
      msg6SlotB: 1700,
    );

    // Trạm 2: Cát Bà (Online)
    const station2 = ConfigStationEntity(
      imei: '861234567890456',
      stationName: 'Trạm phao Cát Bà',
      isOnline: true,
    );
    _stations.add(station2);
    _fourGStore[station2.imei] = Device4gConfigEntity(
      info: Device4gReadOnlyInfo(
        imei: station2.imei,
        simIccid: '8984021000987654321',
        networkOperator: 'VNPT VinaPhone',
        signalDbm: -78,
        firmwareVersion: 'v2.4.0',
        ipAddress: '10.12.48.92',
        lastOnlineAt: now.subtract(const Duration(minutes: 4)),
      ),
      cellular: const CellularConfig(
        apn: 'm3-world',
        authType: CellularAuthType.pap,
        apnUsername: 'mms',
        apnPassword: 'mms',
        networkMode: CellularNetworkMode.lteOnly,
        allowRoaming: false,
      ),
      server: const ServerConfig(
        protocol: ServerProtocol.mqtt,
        primaryHost: 'mqtt.hmstech.vn',
        primaryPort: 1883,
        backupHost: null,
        backupPort: null,
        heartbeatIntervalSec: 45,
        reportIntervalSec: 300,
      ),
      power: const PowerConfig(
        powerMode: DevicePowerMode.eco,
        lowBatteryVoltage: 11.8,
        sleepCycleMin: 15,
      ),
      alerts: const AlertConfig(
        enableOfflineAlert: true,
        enableLowBatteryAlert: true,
        enableTamperAlert: true,
        enableOffPositionAlert: true,
      ),
      system: const SystemConfig(
        timezoneOffset: 7,
        autoRebootEnabled: false,
        autoRebootHour: null,
      ),
    );
    _aisStore[station2.imei] = const AisModuleConfigEntity(
      aisType: 1,
      mmsi: '995741002',
      name: 'TRAM PHAO CAT BA',
      messageType: 19,
      baseStationMmsi: '005740002',
      latitude: DdmCoordinate(degrees: 20, minutes: 43.5120),
      latDirection: LatDirection.north,
      longitude: DdmCoordinate(degrees: 107, minutes: 02.8450),
      lonDirection: LonDirection.east,
      mode: AisMessageMode.modeB,
      dimensionA: 3,
      dimensionB: 3,
      dimensionC: 2,
      dimensionD: 2,
      floatingRadius: 75,
      interval: 180,
      startMin: 2,
      msg21SlotA: 820,
      msg6SlotA: 940,
      msg21SlotB: 1320,
      msg6SlotB: 1440,
    );

    // Trạm 3: Bạch Long Vĩ (Offline — dùng để kiểm thử luồng báo lỗi)
    const station3 = ConfigStationEntity(
      imei: '861234567890789',
      stationName: 'Trạm phao Bạch Long Vĩ',
      isOnline: false,
    );
    _stations.add(station3);
    _fourGStore[station3.imei] = Device4gConfigEntity(
      info: Device4gReadOnlyInfo(
        imei: station3.imei,
        simIccid: '8984019000555444333',
        networkOperator: 'MobiFone',
        signalDbm: -109,
        firmwareVersion: 'v2.3.5',
        ipAddress: null,
        lastOnlineAt: now.subtract(const Duration(days: 3)),
      ),
      cellular: const CellularConfig(
        apn: 'm-wap',
        authType: CellularAuthType.none,
        networkMode: CellularNetworkMode.lte3g,
        allowRoaming: true,
      ),
      server: const ServerConfig(
        protocol: ServerProtocol.tcp,
        primaryHost: 'ais-gw.hmstech.vn',
        primaryPort: 5050,
        heartbeatIntervalSec: 120,
        reportIntervalSec: 600,
      ),
      power: const PowerConfig(
        powerMode: DevicePowerMode.deepSleep,
        lowBatteryVoltage: 11.2,
        sleepCycleMin: 30,
      ),
      alerts: const AlertConfig(
        enableOfflineAlert: true,
        enableLowBatteryAlert: true,
        enableTamperAlert: true,
        enableOffPositionAlert: false,
      ),
      system: const SystemConfig(
        timezoneOffset: 7,
        autoRebootEnabled: true,
        autoRebootHour: 2,
      ),
    );
    _aisStore[station3.imei] = const AisModuleConfigEntity(
      aisType: 1,
      mmsi: '995741003',
      name: 'TRAM PHAO BACH LONG VI',
      messageType: 5,
      baseStationMmsi: '005740003',
      latitude: DdmCoordinate(degrees: 20, minutes: 08.1500),
      latDirection: LatDirection.north,
      longitude: DdmCoordinate(degrees: 107, minutes: 43.7200),
      lonDirection: LonDirection.east,
      mode: AisMessageMode.modeA,
      dimensionA: 4,
      dimensionB: 4,
      dimensionC: 3,
      dimensionD: 3,
      floatingRadius: 100,
      interval: 300,
      startMin: 5,
      msg21SlotA: 450,
      msg6SlotA: 650,
      msg21SlotB: 1150,
      msg6SlotB: 1350,
    );
  }

  void _ensureStationExists({
    required String imei,
    String? stationName,
    bool? isOnline,
  }) {
    final trimmed = imei.trim();
    if (trimmed.isEmpty) return;

    final exists = _stations.any((s) => s.imei == trimmed);
    if (exists) return;

    final now = DateTime.now();
    final safeName = (stationName ?? '').trim().isNotEmpty
        ? stationName!.trim()
        : 'Trạm $trimmed';

    _stations.insert(
      0,
      ConfigStationEntity(
        imei: trimmed,
        stationName: safeName,
        isOnline: isOnline ?? true,
      ),
    );

    _fourGStore[trimmed] = Device4gConfigEntity(
      info: Device4gReadOnlyInfo(
        imei: trimmed,
        simIccid: '8984048000000000001',
        networkOperator: 'Viettel 4G',
        signalDbm: -75,
        firmwareVersion: 'v2.4.1',
        ipAddress: '10.12.50.10',
        lastOnlineAt: now.subtract(const Duration(minutes: 5)),
      ),
      cellular: const CellularConfig(
        apn: 'v-internet',
        authType: CellularAuthType.none,
        networkMode: CellularNetworkMode.auto,
        allowRoaming: false,
      ),
      server: const ServerConfig(
        protocol: ServerProtocol.tcp,
        primaryHost: 'ais-gw.hmstech.vn',
        primaryPort: 5050,
        heartbeatIntervalSec: 60,
        reportIntervalSec: 180,
      ),
      power: const PowerConfig(
        powerMode: DevicePowerMode.normal,
        lowBatteryVoltage: 11.5,
      ),
      alerts: const AlertConfig(
        enableOfflineAlert: true,
        enableLowBatteryAlert: true,
        enableTamperAlert: false,
        enableOffPositionAlert: true,
      ),
      system: const SystemConfig(timezoneOffset: 7, autoRebootEnabled: false),
      // cellular: const CellularConfig(
      //   apn: 'v-internet',
      //   authType: CellularAuthType.none,
      //   networkMode: CellularNetworkMode.auto,
      //   allowRoaming: false,
      // ),
      // server: const ServerConfig(
      //   protocol: ServerProtocol.tcp,
      //   primaryHost: 'ais-gw.hmstech.vn',
      //   primaryPort: 5050,
      //   heartbeatIntervalSec: 60,
      //   reportIntervalSec: 180,
      // ),
      // power: const PowerConfig(
      //   powerMode: DevicePowerMode.normal,
      //   lowBatteryVoltage: 11.5,
      // ),
      // alerts: const AlertConfig(
      //   enableOfflineAlert: true,
      //   enableLowBatteryAlert: true,
      //   enableTamperAlert: false,
      //   enableOffPositionAlert: true,
      // ),
      // system: const SystemConfig(
      //   timezoneOffset: 7,
      //   autoRebootEnabled: false,
      // ),
    );

    _aisStore[trimmed] = const AisModuleConfigEntity(
      aisType: 1,
      mmsi: '995741099',
      name: 'TRAM PHAO AIS',
      messageType: 19,
      baseStationMmsi: '005740001',
      latitude: DdmCoordinate(degrees: 20, minutes: 50.0000),
      latDirection: LatDirection.north,
      longitude: DdmCoordinate(degrees: 106, minutes: 40.0000),
      lonDirection: LonDirection.east,
      mode: AisMessageMode.modeA,
      dimensionA: 2,
      dimensionB: 2,
      dimensionC: 2,
      dimensionD: 2,
      floatingRadius: 50,
      interval: 180,
      startMin: 0,
      msg21SlotA: 1000,
      msg6SlotA: 1200,
      msg21SlotB: 1500,
      msg6SlotB: 1700,
    );
  }

  ConfigStationEntity _requireStation(String imei) {
    final index = _stations.indexWhere((s) => s.imei == imei);
    if (index == -1) {
      throw const NotFoundException(
        message: 'Không tìm thấy trạm cấu hình theo IMEI đã chọn.',
      );
    }
    return _stations[index];
  }

  @override
  Future<List<ConfigStationEntity>> getStations({
    String? ensureImei,
    String? ensureStationName,
    bool? ensureIsOnline,
  }) async {
    await Future<void>.delayed(simulatedDelay);
    if (ensureImei != null && ensureImei.trim().isNotEmpty) {
      _ensureStationExists(
        imei: ensureImei,
        stationName: ensureStationName,
        isOnline: ensureIsOnline,
      );
    }
    return List.unmodifiable(_stations);
  }

  @override
  Future<Device4gConfigEntity> getDevice4gConfig(String imei) async {
    await Future<void>.delayed(simulatedDelay);
    final config = _fourGStore[imei];
    if (config == null) {
      throw const NotFoundException(
        message: 'Không tìm thấy cấu hình thiết bị 4G cho trạm này.',
      );
    }
    return config;
  }

  @override
  Future<Device4gConfigEntity> saveDevice4gConfig(
    String imei,
    Device4gConfigEntity config,
  ) async {
    await Future<void>.delayed(simulatedDelay);
    final station = _requireStation(imei);
    if (!station.isOnline) {
      throw const ConfigTimeoutException(
        message:
            'Thiết bị đang ngoại tuyến. Không thể gửi cấu hình 4G xuống trạm.',
      );
    }

    Device4gConfigModel.fromEntity(config).toJson();
    _fourGStore[imei] = config;
    return config;
  }

  @override
  Future<AisModuleConfigEntity> getAisModuleConfig(String imei) async {
    await Future<void>.delayed(simulatedDelay);
    final config = _aisStore[imei];
    if (config == null) {
      throw const NotFoundException(
        message: 'Không tìm thấy cấu hình module AIS NAN5000 cho trạm này.',
      );
    }
    return config;
  }

  @override
  Future<AisModuleConfigEntity> saveAisModuleConfig(
    String imei,
    AisModuleConfigEntity config,
  ) async {
    await Future<void>.delayed(simulatedDelay);
    final station = _requireStation(imei);
    if (!station.isOnline) {
      throw const ConfigTimeoutException(
        message:
            'Thiết bị đang ngoại tuyến. Không thể gửi cấu hình AIS xuống trạm.',
      );
    }

    final payload = AisModuleConfigModel.fromEntity(config).toProtocolJson();
    final normalizedEntity = AisModuleConfigModel.fromJson(payload).toEntity();
    _aisStore[imei] = normalizedEntity;
    return normalizedEntity;
  }

  @override
  Future<void> rebootDevice(String imei) async {
    await Future<void>.delayed(simulatedDelay);
    final station = _requireStation(imei);
    if (!station.isOnline) {
      throw const ConfigTimeoutException(
        message: 'Thiết bị đang ngoại tuyến. Không thể gửi lệnh khởi động lại.',
      );
    }
  }
}
