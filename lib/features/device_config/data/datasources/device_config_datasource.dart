import '../../domain/entities/ais_module_config_entity.dart';
import '../../domain/entities/config_station_entity.dart';
import '../../domain/entities/device_4g_config_entity.dart';

abstract class DeviceConfigDataSource {
  Future<List<ConfigStationEntity>> getStations({
    String? ensureImei,
    String? ensureStationName,
    bool? ensureIsOnline,
  });

  Future<Device4gConfigEntity> getDevice4gConfig(String imei);

  Future<Device4gConfigEntity> saveDevice4gConfig(
    String imei,
    Device4gConfigEntity config, {
    required Device4gConfigType cfType,
  });

  Future<AisModuleConfigEntity> getAisModuleConfig(String imei);

  Future<AisModuleConfigEntity> saveAisModuleConfig(
    String imei,
    AisModuleConfigEntity config, {
    AisModuleConfigEntity? previousConfig,
  });

  Future<void> rebootDevice(String imei);
}
