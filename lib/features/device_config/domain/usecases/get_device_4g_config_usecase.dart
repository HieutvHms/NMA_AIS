import '../entities/device_4g_config_entity.dart';
import '../repositories/device_config_repository.dart';

class GetDevice4gConfigUseCase {
  final DeviceConfigRepository _repository;

  GetDevice4gConfigUseCase(this._repository);

  Future<Device4gConfigEntity> call(String imei) {
    return _repository.getDevice4gConfig(imei);
  }
}
