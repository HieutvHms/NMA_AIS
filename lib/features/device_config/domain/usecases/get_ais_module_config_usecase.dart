import '../entities/ais_module_config_entity.dart';
import '../repositories/device_config_repository.dart';

class GetAisModuleConfigUseCase {
  final DeviceConfigRepository _repository;

  GetAisModuleConfigUseCase(this._repository);

  Future<AisModuleConfigEntity> call(String imei) {
    return _repository.getAisModuleConfig(imei);
  }
}
