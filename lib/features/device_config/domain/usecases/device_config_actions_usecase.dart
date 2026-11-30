import '../repositories/device_config_repository.dart';

class RebootDeviceUseCase {
  final DeviceConfigRepository _repository;

  RebootDeviceUseCase(this._repository);

  Future<void> call(String imei) {
    return _repository.rebootDevice(imei);
  }
}
