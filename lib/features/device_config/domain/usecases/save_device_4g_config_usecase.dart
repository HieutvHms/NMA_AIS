import '../entities/device_4g_config_entity.dart';
import '../repositories/device_config_repository.dart';

class SaveDevice4gConfigUseCase {
  final DeviceConfigRepository _repository;

  SaveDevice4gConfigUseCase(this._repository);

  Future<Device4gConfigEntity> call({
    required String imei,
    required Device4gConfigEntity config,
    required Device4gConfigType cfType,
  }) {
    return _repository.saveDevice4gConfig(imei, config, cfType: cfType);
  }
}
