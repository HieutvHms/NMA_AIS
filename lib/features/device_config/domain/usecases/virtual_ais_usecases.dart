import '../entities/virtual_ais_config_entity.dart';
import '../repositories/device_config_repository.dart';

class GetVirtualAisListUseCase {
  final DeviceConfigRepository _repository;

  GetVirtualAisListUseCase(this._repository);

  Future<List<VirtualAisConfigEntity>> call(String imei) {
    return _repository.getVirtualAisList(imei);
  }
}

class SaveVirtualAisUseCase {
  final DeviceConfigRepository _repository;

  SaveVirtualAisUseCase(this._repository);

  Future<List<VirtualAisConfigEntity>> call({
    required String imei,
    required VirtualAisConfigEntity config,
  }) {
    return _repository.saveVirtualAis(imei, config);
  }
}

class DeleteVirtualAisUseCase {
  final DeviceConfigRepository _repository;

  DeleteVirtualAisUseCase(this._repository);

  Future<List<VirtualAisConfigEntity>> call({
    required String imei,
    required String virtualId,
  }) {
    return _repository.deleteVirtualAis(imei, virtualId);
  }
}

class SubmitVirtualAisListUseCase {
  final DeviceConfigRepository _repository;

  SubmitVirtualAisListUseCase(this._repository);

  Future<List<VirtualAisConfigEntity>> call({
    required String imei,
    required List<VirtualAisConfigEntity> items,
  }) {
    return _repository.submitVirtualAisList(imei, items);
  }
}
