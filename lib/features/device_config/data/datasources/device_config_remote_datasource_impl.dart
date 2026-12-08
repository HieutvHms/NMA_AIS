import 'package:dio/dio.dart';
import '../../../../core/base/base_remote_datasource.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../../domain/entities/ais_module_config_entity.dart';
import '../../domain/entities/config_station_entity.dart';
import '../../domain/entities/device_4g_config_entity.dart';
import '../../domain/entities/virtual_ais_config_entity.dart';
import '../models/ais_module_config_model.dart';
import '../models/device_4g_config_model.dart';
import '../models/virtual_ais_config_model.dart';
import 'device_config_datasource.dart';

/// Remote DataSource gọi API thật từ BE cho luồng cấu hình thiết bị 4G & AIS:
/// - Lấy danh sách thiết bị/trạm từ `POST /device/query`.
/// - Gửi cấu hình 4G (`typeDevice: 0`, `config4G: {type, value, server}`) và AIS (`typeDevice: 1`, `config: {...}`)
///   qua `POST /device/config`.
class DeviceConfigRemoteDataSourceImpl extends BaseRemoteDataSource
    implements DeviceConfigDataSource {
  final LocalStorage _localStorage;

  final Map<String, ConfigStationEntity> _stationsByImei = {};
  final Map<String, Device4gConfigEntity> _fourGStore = {};
  final Map<String, AisModuleConfigEntity> _aisStore = {};
  final Map<String, List<VirtualAisConfigEntity>> _virtualAisStore = {};

  DeviceConfigRemoteDataSourceImpl(super.dio, this._localStorage);

  int get _currentUserId {
    final rawUserId = _localStorage.getUserId();
    return int.tryParse(rawUserId ?? '') ?? 0;
  }

  Future<dynamic> _safePost(String url, Map<String, dynamic> body) async {
    try {
      return await post(url, data: body);
    } on DioException catch (e) {
      throw _mapDioException(e);
    }
  }

  Exception _mapDioException(DioException e) {
    final data = e.response?.data;
    if (data is Map &&
        data['message'] != null &&
        data['message'].toString().trim().isNotEmpty) {
      return ServerException(
        message: data['message'].toString().trim(),
        statusCode: e.response?.statusCode,
      );
    }
    if (data is String && data.trim().isNotEmpty) {
      return ServerException(
        message: data.trim(),
        statusCode: e.response?.statusCode,
      );
    }
    return e;
  }

  @override
  Future<List<ConfigStationEntity>> getStations({
    String? ensureImei,
    String? ensureStationName,
    bool? ensureIsOnline,
  }) async {
    final queryResponse = await _safePost(AppConfig.deviceQueryUrl, {
      'type': 2,
      'userId': _currentUserId,
    });

    final stations = <ConfigStationEntity>[];
    _stationsByImei.clear();

    if (queryResponse is Map<String, dynamic>) {
      final rawList = queryResponse['data'];
      if (rawList is List) {
        for (final item in rawList.whereType<Map<String, dynamic>>()) {
          final imei = item['imei']?.toString().trim() ?? '';
          if (imei.isEmpty) continue;

          final rawName = item['name']?.toString().trim() ?? '';
          final stationName = rawName.isNotEmpty ? rawName : 'Trạm $imei';

          final station = ConfigStationEntity(
            imei: imei,
            stationName: stationName,
          );
          stations.add(station);
          _stationsByImei[imei] = station;

          _fourGStore[imei] = Device4gConfigModel.fromJson(item).toEntity();
          _aisStore[imei] = AisModuleConfigModel.fromJson(item).toEntity();
          final rawVirtual = item['configVirtual'];
          if (rawVirtual is List) {
            _virtualAisStore[imei] = rawVirtual
                .whereType<Map<String, dynamic>>()
                .map((e) => VirtualAisConfigModel.fromJson(e).toEntity())
                .toList(growable: false);
          }
        }
      }
    }

    // Đảm bảo trạm được điều hướng trực tiếp từ màn hình chi tiết luôn có trong danh sách
    final trimmedEnsure = ensureImei?.trim() ?? '';
    if (trimmedEnsure.isNotEmpty &&
        !_stationsByImei.containsKey(trimmedEnsure)) {
      final safeName = (ensureStationName ?? '').trim().isNotEmpty
          ? ensureStationName!.trim()
          : 'Trạm $trimmedEnsure';
      final station = ConfigStationEntity(
        imei: trimmedEnsure,
        stationName: safeName,
      );
      stations.insert(0, station);
      _stationsByImei[trimmedEnsure] = station;

      final minimalJson = <String, dynamic>{'name': safeName};
      _fourGStore[trimmedEnsure] = Device4gConfigModel.fromJson(
        minimalJson,
      ).toEntity();
      _aisStore[trimmedEnsure] = AisModuleConfigModel.fromJson(
        minimalJson,
      ).toEntity();
    }

    return List.unmodifiable(stations);
  }

  @override
  Future<Device4gConfigEntity> getDevice4gConfig(String imei) async {
    if (!_fourGStore.containsKey(imei)) {
      await getStations(ensureImei: imei);
    }
    final config = _fourGStore[imei];
    if (config == null) {
      throw const NotFoundException(
        message: 'Không tìm thấy cấu hình thiết bị 4G cho trạm này.',
      );
    }
    return config;
  }

  @override
  Future<Device4gConfigEntity> saveDevice4gConfig(
    String imei,
    Device4gConfigEntity config, {
    required Device4gConfigType cfType,
  }) async {
    final body = Device4gConfigModel.fromEntity(
      config,
    ).toRequestBody(imei, cfType);

    await _safePost(AppConfig.deviceConfigUrl, body);

    _fourGStore[imei] = config;
    final existingStation = _stationsByImei[imei];
    if (cfType == Device4gConfigType.name &&
        existingStation != null &&
        config.name.trim().isNotEmpty) {
      _stationsByImei[imei] = ConfigStationEntity(
        imei: existingStation.imei,
        stationName: config.name.trim(),
      );
    }

    return config;
  }

  @override
  Future<AisModuleConfigEntity> getAisModuleConfig(String imei) async {
    if (!_aisStore.containsKey(imei)) {
      await getStations(ensureImei: imei);
    }
    final config = _aisStore[imei];
    if (config == null) {
      throw const NotFoundException(
        message: 'Không tìm thấy cấu hình module AIS cho trạm này.',
      );
    }
    return config;
  }

  @override
  Future<AisModuleConfigEntity> saveAisModuleConfig(
    String imei,
    AisModuleConfigEntity config, {
    AisModuleConfigEntity? previousConfig,
  }) async {
    final body = AisModuleConfigModel.fromEntity(config).toRequestBody(imei);

    await _safePost(AppConfig.deviceConfigUrl, body);
    _aisStore[imei] = config;
    return config;
  }

  @override
  Future<List<VirtualAisConfigEntity>> getVirtualAisList(String imei) async {
    return List.unmodifiable(_virtualAisStore[imei] ?? const []);
  }

  @override
  Future<List<VirtualAisConfigEntity>> saveVirtualAis(
    String imei,
    VirtualAisConfigEntity config,
  ) async {
    final current = List<VirtualAisConfigEntity>.of(
      _virtualAisStore[imei] ?? const [],
    );
    final existingIdx = current.indexWhere((e) => e.id == config.id);
    if (existingIdx != -1) {
      current[existingIdx] = config;
    } else {
      if (current.length >= VirtualAisConfigEntity.maxVirtualAisCount) {
        throw const ValidationException(
          message:
              'Mỗi thiết bị AIS thật chỉ hỗ trợ tối đa ${VirtualAisConfigEntity.maxVirtualAisCount} thiết bị ảo.',
        );
      }
      current.add(config);
    }

    // Chuẩn bị sẵn payload model cho API cấu hình VirtualAtoN từ BE.
    VirtualAisConfigModel.fromEntity(config).toJson();
    _virtualAisStore[imei] = current;
    return List.unmodifiable(current);
  }

  @override
  Future<List<VirtualAisConfigEntity>> deleteVirtualAis(
    String imei,
    String virtualId,
  ) async {
    final current = List<VirtualAisConfigEntity>.of(
      _virtualAisStore[imei] ?? const [],
    )..removeWhere((e) => e.id == virtualId);
    _virtualAisStore[imei] = current;
    return List.unmodifiable(current);
  }

  @override
  Future<List<VirtualAisConfigEntity>> submitVirtualAisList(
    String imei,
    List<VirtualAisConfigEntity> items,
  ) async {
    if (items.length > VirtualAisConfigEntity.maxVirtualAisCount) {
      throw const ValidationException(
        message:
            'Mỗi thiết bị AIS thật chỉ hỗ trợ tối đa ${VirtualAisConfigEntity.maxVirtualAisCount} thiết bị ảo.',
      );
    }

    final body = VirtualAisConfigModel.toRequestBody(
      imei,
      items,
      aisType: _aisStore[imei]?.aisType,
    );
    await _safePost(AppConfig.deviceConfigUrl, body);

    final saved = List<VirtualAisConfigEntity>.unmodifiable(items);
    _virtualAisStore[imei] = saved;
    return saved;
  }

  @override
  Future<void> rebootDevice(String imei) async {
    throw const ServerException(
      message: 'Chức năng khởi động lại thiết bị chưa được hỗ trợ.',
    );
  }
}
