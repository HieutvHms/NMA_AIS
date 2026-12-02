import 'package:ais/core/error/exceptions.dart';
import 'package:ais/features/device_config/data/datasources/device_config_datasource.dart';
import 'package:ais/features/device_config/data/datasources/device_config_mock_datasource_impl.dart';
import 'package:ais/features/device_config/data/models/ais_module_config_model.dart';
import 'package:ais/features/device_config/data/models/device_4g_config_model.dart';
import 'package:ais/features/device_config/data/repositories/device_config_repository_impl.dart';
import 'package:ais/features/device_config/domain/entities/ais_module_config_entity.dart';
import 'package:ais/features/device_config/domain/entities/config_station_entity.dart';
import 'package:ais/features/device_config/domain/entities/device_4g_config_entity.dart';
import 'package:ais/features/device_config/domain/usecases/device_config_actions_usecase.dart';
import 'package:ais/features/device_config/domain/usecases/get_ais_module_config_usecase.dart';
import 'package:ais/features/device_config/domain/usecases/get_config_stations_usecase.dart';
import 'package:ais/features/device_config/domain/usecases/get_device_4g_config_usecase.dart';
import 'package:ais/features/device_config/domain/usecases/save_ais_module_config_usecase.dart';
import 'package:ais/features/device_config/domain/usecases/save_device_4g_config_usecase.dart';
import 'package:ais/features/device_config/presentation/cubit/device_config_cubit.dart';
import 'package:ais/features/device_config/presentation/cubit/device_config_state.dart';
import 'package:flutter_test/flutter_test.dart';

class _EmptyMockDataSource extends DeviceConfigMockDataSourceImpl {
  _EmptyMockDataSource() : super(simulatedDelay: Duration.zero);

  @override
  Future<List<ConfigStationEntity>> getStations({
    String? ensureImei,
    String? ensureStationName,
    bool? ensureIsOnline,
  }) async {
    return const [];
  }
}

class _FailingMockDataSource extends DeviceConfigMockDataSourceImpl {
  _FailingMockDataSource() : super(simulatedDelay: Duration.zero);

  @override
  Future<List<ConfigStationEntity>> getStations({
    String? ensureImei,
    String? ensureStationName,
    bool? ensureIsOnline,
  }) async {
    throw const NetworkException();
  }
}

DeviceConfigCubit _createCubit(DeviceConfigDataSource dataSource) {
  final repo = DeviceConfigRepositoryImpl(dataSource);
  return DeviceConfigCubit(
    getStations: GetConfigStationsUseCase(repo),
    get4gConfig: GetDevice4gConfigUseCase(repo),
    save4gConfig: SaveDevice4gConfigUseCase(repo),
    getAisConfig: GetAisModuleConfigUseCase(repo),
    saveAisConfig: SaveAisModuleConfigUseCase(repo),
    rebootDevice: RebootDeviceUseCase(repo),
  );
}

void main() {
  group('NAN5000 Protocol Mapping (Bảng 1.1)', () {
    test('DdmCoordinate formats and parses latitude/longitude accurately', () {
      const lat = DdmCoordinate(degrees: 20, minutes: 57.9267);
      const lon = DdmCoordinate(degrees: 105, minutes: 47.6323);

      expect(lat.toProtocolString(isLongitude: false), '2057.9267');
      expect(lon.toProtocolString(isLongitude: true), '10547.6323');

      final parsedLat = DdmCoordinate.fromProtocolString(
        '2057.9267',
        isLongitude: false,
      );
      final parsedLon = DdmCoordinate.fromProtocolString(
        '10547.6323',
        isLongitude: true,
      );
      expect(parsedLat, lat);
      expect(parsedLon, lon);

      // Leading zeros
      const smallLat = DdmCoordinate(degrees: 9, minutes: 5.1234);
      expect(smallLat.toProtocolString(isLongitude: false), '0905.1234');
      expect(
        DdmCoordinate.fromProtocolString('0905.1234', isLongitude: false),
        smallLat,
      );
    });

    test('configFlags bitmask encodes and decodes all 8 combinations', () {
      for (int flags = 0; flags < 8; flags++) {
        final decoded = AisModuleConfigEntity.parseFlags(flags);
        final entity = AisModuleConfigEntity(
          aisType: 1,
          mmsi: '995741001',
          name: 'TRAM PHAO HON DAU',
          messageType: 0,
          baseStationMmsi: '005740001',
          latitude: const DdmCoordinate(degrees: 20, minutes: 57.9267),
          latDirection: decoded.lat,
          longitude: const DdmCoordinate(degrees: 105, minutes: 47.6323),
          lonDirection: decoded.lon,
          mode: decoded.mode,
          dimensionA: 2,
          dimensionB: 2,
          dimensionC: 2,
          dimensionD: 2,
          floatingRadius: 50,
          interval: 180,
          startMin: 0,
          msg21SlotA: 1000,
          msg6SlotA: 1200,
          msg21SlotB: 1500,
          msg6SlotB: 1700,
        );
        expect(entity.configFlags, flags);
      }
    });

    test('AisModuleConfigModel round-trips 21 NAN5000 fields with zero-padded BaseStationMMSI', () {
      const entity = AisModuleConfigEntity(
        aisType: 1,
        mmsi: '995741002',
        name: 'TRAM PHAO CAT BA',
        messageType: 19,
        baseStationMmsi: '005740002',
        latitude: DdmCoordinate(degrees: 20, minutes: 43.512),
        latDirection: LatDirection.north,
        longitude: DdmCoordinate(degrees: 107, minutes: 2.845),
        lonDirection: LonDirection.east,
        mode: AisMessageMode.modeB,
        dimensionA: 3,
        dimensionB: 3,
        dimensionC: 2,
        dimensionD: 2,
        floatingRadius: 75,
        interval: 180,
        startMin: 2,
        msg21SlotA: 820,
        msg6SlotA: 940,
        msg21SlotB: 1320,
        msg6SlotB: 1440,
      );

      final payload = AisModuleConfigModel.fromEntity(entity).toProtocolJson();
      expect(payload['header'], 'HMS');
      expect(payload['message_code'], 6);
      expect(payload['latitude'], '2043.5120');
      expect(payload['longitude'], '10702.8450');
      expect(payload['config_flags'], 3); // N(1) | E(2) | ModeB(0)
      expect(payload['base_station_mmsi'], 5740002);

      final roundTripped = AisModuleConfigModel.fromJson(payload).toEntity();
      expect(roundTripped, entity);
      expect(roundTripped.baseStationMmsi, '005740002');
    });
  });

  group('ConfigDevice4GFields Mapping (BE Model)', () {
    test('parses and serializes ConfigDevice4GFields and generates changed CfType payloads', () {
      final model = Device4gConfigModel.fromJson(const {
        'ServerTCP': 'ais-gw.hmstech.vn:5050',
        'Name': 'TRAM PHAO HON DAU',
        'UDPPortMain': '113.190.240.12:5001',
        'UDPPortSup': '113.190.240.15:5002',
        'type': 1,
        'TimeSend': '180',
      });

      final entity = model.toEntity();
      expect(entity.serverTcpHost, 'ais-gw.hmstech.vn');
      expect(entity.serverTcpPort, 5050);
      expect(entity.name, 'TRAM PHAO HON DAU');
      expect(entity.typeAis, BoardAisModuleType.nan5000);
      expect(entity.timeSend, 180);

      final updated = entity.copyWith(
        typeAis: BoardAisModuleType.type1,
        timeSend: 300,
      );
      final payloads = Device4gConfigModel.fromEntity(
        updated,
      ).toChangedPayloads(entity);

      expect(payloads, [
        {'cfType': 4, 'type': 0},
        {'cfType': 5, 'timeSend': '300'},
      ]);
    });
  });

  group('DeviceConfigCubit', () {
    test('loads stations and configs on initialize', () async {
      final cubit = _createCubit(
        DeviceConfigMockDataSourceImpl(simulatedDelay: Duration.zero),
      );
      addTearDown(cubit.close);

      await cubit.initialize();

      expect(cubit.state.loadStatus, DeviceConfigLoadStatus.loaded);
      expect(cubit.state.stations.length, 3);
      expect(cubit.state.selectedImei, '861234567890123');
      expect(cubit.state.saved4g?.serverTcpHost, 'ais-gw.hmstech.vn');
      expect(cubit.state.saved4g?.name, 'TRAM PHAO HON DAU');
      expect(cubit.state.savedAis?.mmsi, '995741001');
      expect(cubit.state.isActiveTabDirty, isFalse);
    });

    test('emits empty status when no stations are available', () async {
      final cubit = _createCubit(_EmptyMockDataSource());
      addTearDown(cubit.close);

      await cubit.initialize();
      expect(cubit.state.loadStatus, DeviceConfigLoadStatus.empty);
    });

    test('emits error status mapped by ErrorMapper when load fails', () async {
      final cubit = _createCubit(_FailingMockDataSource());
      addTearDown(cubit.close);

      await cubit.initialize();
      expect(cubit.state.loadStatus, DeviceConfigLoadStatus.error);
      expect(cubit.state.errorMessage, contains('Không có kết nối mạng'));
    });

    test('tracks dirty state, reverts, saves, and reloads config', () async {
      final cubit = _createCubit(
        DeviceConfigMockDataSourceImpl(simulatedDelay: Duration.zero),
      );
      addTearDown(cubit.close);

      await cubit.initialize();
      final original4g = cubit.state.draft4g!;

      // Edit name -> dirty
      cubit.updateDraft4g(original4g.copyWith(name: 'TRAM PHAO MOI'));
      expect(cubit.state.is4gDirty, isTrue);

      // Revert -> clean
      cubit.revertActiveTab();
      expect(cubit.state.is4gDirty, isFalse);
      expect(cubit.state.draft4g?.name, 'TRAM PHAO HON DAU');

      // Edit again and save
      cubit.updateDraft4g(original4g.copyWith(timeSend: 240));
      await cubit.saveActiveConfig();

      expect(cubit.state.saved4g?.timeSend, 240);
      expect(cubit.state.is4gDirty, isFalse);
      expect(cubit.state.feedback?.type, DeviceConfigFeedbackType.success);

      // Reload config
      await cubit.reloadActiveConfig();
      expect(cubit.state.saved4g?.timeSend, 240);
      expect(cubit.state.feedback?.type, DeviceConfigFeedbackType.success);
    });

    test('emits error feedback when saving on offline station', () async {
      final cubit = _createCubit(
        DeviceConfigMockDataSourceImpl(simulatedDelay: Duration.zero),
      );
      addTearDown(cubit.close);

      await cubit.initialize();
      await cubit.selectStation('861234567890789'); // Trạm ngoại tuyến
      cubit.switchTab(DeviceConfigTab.ais);

      final ais = cubit.state.draftAis!;
      cubit.updateDraftAis(ais.copyWith(interval: 240));
      await cubit.saveActiveConfig();

      expect(cubit.state.feedback?.type, DeviceConfigFeedbackType.error);
      expect(cubit.state.feedback?.message, contains('ngoại tuyến'));
    });
  });
}
