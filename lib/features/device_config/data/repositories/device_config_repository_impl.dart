import '../../domain/entities/ais_module_config_entity.dart';
import '../../domain/entities/config_station_entity.dart';
import '../../domain/entities/device_4g_config_entity.dart';
import '../../domain/repositories/device_config_repository.dart';
import '../datasources/device_config_datasource.dart';

class DeviceConfigRepositoryImpl implements DeviceConfigRepository {
  final DeviceConfigDataSource _dataSource;

  DeviceConfigRepositoryImpl(this._dataSource);

  @override
  Future<List<ConfigStationEntity>> getStations({
    String? ensureImei,
    String? ensureStationName,
    bool? ensureIsOnline,
  }) {
    return _dataSource.getStations(
      ensureImei: ensureImei,
      ensureStationName: ensureStationName,
      ensureIsOnline: ensureIsOnline,
    );
  }

  @override
  Future<Device4gConfigEntity> getDevice4gConfig(String imei) {
    return _dataSource.getDevice4gConfig(imei);
  }

  @override
  Future<Device4gConfigEntity> saveDevice4gConfig(
    String imei,
    Device4gConfigEntity config,
  ) {
    return _dataSource.saveDevice4gConfig(imei, config);
  }

  @override
  Future<AisModuleConfigEntity> getAisModuleConfig(String imei) {
    return _dataSource.getAisModuleConfig(imei);
  }

  @override
  Future<AisModuleConfigEntity> saveAisModuleConfig(
    String imei,
    AisModuleConfigEntity config,
  ) {
    return _dataSource.saveAisModuleConfig(imei, config);
  }

  @override
  Future<void> rebootDevice(String imei) {
    return _dataSource.rebootDevice(imei);
  }
}
