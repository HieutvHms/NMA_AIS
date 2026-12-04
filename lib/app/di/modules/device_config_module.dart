import 'package:get_it/get_it.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/storage/local_storage.dart';
import '../../../features/device_config/data/datasources/device_config_datasource.dart';
import '../../../features/device_config/data/datasources/device_config_remote_datasource_impl.dart';
import '../../../features/device_config/data/repositories/device_config_repository_impl.dart';
import '../../../features/device_config/domain/repositories/device_config_repository.dart';
import '../../../features/device_config/domain/usecases/device_config_actions_usecase.dart';
import '../../../features/device_config/domain/usecases/get_ais_module_config_usecase.dart';
import '../../../features/device_config/domain/usecases/get_config_stations_usecase.dart';
import '../../../features/device_config/domain/usecases/get_device_4g_config_usecase.dart';
import '../../../features/device_config/domain/usecases/save_ais_module_config_usecase.dart';
import '../../../features/device_config/domain/usecases/save_device_4g_config_usecase.dart';
import '../../../features/device_config/presentation/cubit/device_config_cubit.dart';

void registerDeviceConfigModule(GetIt sl) {
  // DataSource
  sl.registerLazySingleton<DeviceConfigDataSource>(
    () => DeviceConfigRemoteDataSourceImpl(
      sl<DioClient>().dio,
      sl<LocalStorage>(),
    ),
  );

  // Repository
  sl.registerLazySingleton<DeviceConfigRepository>(
    () => DeviceConfigRepositoryImpl(sl<DeviceConfigDataSource>()),
  );

  // UseCases
  sl.registerLazySingleton(
    () => GetConfigStationsUseCase(sl<DeviceConfigRepository>()),
  );
  sl.registerLazySingleton(
    () => GetDevice4gConfigUseCase(sl<DeviceConfigRepository>()),
  );
  sl.registerLazySingleton(
    () => SaveDevice4gConfigUseCase(sl<DeviceConfigRepository>()),
  );
  sl.registerLazySingleton(
    () => GetAisModuleConfigUseCase(sl<DeviceConfigRepository>()),
  );
  sl.registerLazySingleton(
    () => SaveAisModuleConfigUseCase(sl<DeviceConfigRepository>()),
  );
  sl.registerLazySingleton(
    () => RebootDeviceUseCase(sl<DeviceConfigRepository>()),
  );

  // Cubit
  sl.registerFactory<DeviceConfigCubit>(
    () => DeviceConfigCubit(
      getStations: sl<GetConfigStationsUseCase>(),
      get4gConfig: sl<GetDevice4gConfigUseCase>(),
      save4gConfig: sl<SaveDevice4gConfigUseCase>(),
      getAisConfig: sl<GetAisModuleConfigUseCase>(),
      saveAisConfig: sl<SaveAisModuleConfigUseCase>(),
      rebootDevice: sl<RebootDeviceUseCase>(),
    ),
  );
}
