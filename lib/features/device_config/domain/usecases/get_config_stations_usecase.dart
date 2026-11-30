import '../entities/config_station_entity.dart';
import '../repositories/device_config_repository.dart';

class GetConfigStationsUseCase {
  final DeviceConfigRepository _repository;

  GetConfigStationsUseCase(this._repository);

  Future<List<ConfigStationEntity>> call({
    String? ensureImei,
    String? ensureStationName,
    bool? ensureIsOnline,
  }) {
    return _repository.getStations(
      ensureImei: ensureImei,
      ensureStationName: ensureStationName,
      ensureIsOnline: ensureIsOnline,
    );
  }
}
