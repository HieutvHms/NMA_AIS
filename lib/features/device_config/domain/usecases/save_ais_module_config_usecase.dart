import '../entities/ais_module_config_entity.dart';
import '../repositories/device_config_repository.dart';

class SaveAisModuleConfigUseCase {
  final DeviceConfigRepository _repository;

  SaveAisModuleConfigUseCase(this._repository);

  Future<AisModuleConfigEntity> call({
    required String imei,
    required AisModuleConfigEntity config,
  }) {
    return _repository.saveAisModuleConfig(imei, config);
  }
}
