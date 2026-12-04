import '../../domain/entities/ais_module_config_entity.dart';

/// DTO ánh xạ cấu hình module AIS (NAN5000) với API `/device/config` (`typeDevice: 1`)
/// và chuẩn giao thức Bảng 1.1.
class AisModuleConfigModel {
  static const int typeDeviceAis = 1;
  static const String protocolHeader = 'HMS'; // Trường 1
  static const int protocolMessageCode = 6; // Trường 2

  final AisModuleConfigEntity entity;

  const AisModuleConfigModel(this.entity);

  factory AisModuleConfigModel.fromEntity(AisModuleConfigEntity entity) {
    return AisModuleConfigModel(entity);
  }

  factory AisModuleConfigModel.fromJson(Map<String, dynamic> json) {
    final flags =
        _readInt(json, const ['flags', 'config_flags', 'configFlags']) ?? 7;
    final parsedFlags = AisModuleConfigEntity.parseFlags(flags);

    final rawMmsi = _readString(json, const ['mmsi', 'MMSI']) ?? '';
    final normalizedMmsi = rawMmsi.isEmpty
        ? ''
        : rawMmsi.replaceAll(RegExp(r'\D'), '').padLeft(9, '0');

    final rawBaseMmsi =
        _readString(json, const ['baseStationMmsi', 'base_station_mmsi']) ??
        '0';
    final normalizedBaseMmsi = rawBaseMmsi
        .replaceAll(RegExp(r'\D'), '')
        .padLeft(9, '0');

    return AisModuleConfigModel(
      AisModuleConfigEntity(
        aisType: _readInt(json, const ['aisType', 'ais_type']) ?? 1,
        mmsi: normalizedMmsi,
        name: _readString(json, const ['name', 'Name', 'deviceName']) ?? '',
        messageType: _readInt(json, const ['type', 'messageType']) ?? 0,
        baseStationMmsi: normalizedBaseMmsi,
        latitude: DdmCoordinate.fromProtocolString(
          _readString(json, const ['latitude']) ?? '0000.0000',
          isLongitude: false,
        ),
        latDirection: parsedFlags.lat,
        longitude: DdmCoordinate.fromProtocolString(
          _readString(json, const ['longitude']) ?? '00000.0000',
          isLongitude: true,
        ),
        lonDirection: parsedFlags.lon,
        mode: parsedFlags.mode,
        dimensionA: _readInt(json, const ['dimensionA', 'dimension_a']) ?? 0,
        dimensionB: _readInt(json, const ['dimensionB', 'dimension_b']) ?? 0,
        dimensionC: _readInt(json, const ['dimensionC', 'dimension_c']) ?? 0,
        dimensionD: _readInt(json, const ['dimensionD', 'dimension_d']) ?? 0,
        floatingRadius:
            _readInt(json, const ['floatingRadius', 'floating_radius']) ?? 0,
        interval: _readInt(json, const ['interval']) ?? 180,
        startMin: _readInt(json, const ['startMin', 'start_min']) ?? 0,
        msg21SlotA: _readInt(json, const ['msg21SlotA', 'msg21_slot_a']) ?? 0,
        msg6SlotA: _readInt(json, const ['msg6SlotA', 'msg6_slot_a']) ?? 0,
        msg21SlotB: _readInt(json, const ['msg21SlotB', 'msg21_slot_b']) ?? 0,
        msg6SlotB: _readInt(json, const ['msg6SlotB', 'msg6_slot_b']) ?? 0,
      ),
    );
  }

  /// Tạo map `config` theo contract `/device/config` (`typeDevice: 1`).
  /// Trường không thay đổi so với [previous] sẽ được bỏ khỏi payload.
  Map<String, dynamic> toConfigJson({AisModuleConfigEntity? previous}) {
    final map = <String, dynamic>{};

    void putIfChanged<T>(String key, T current, T? prev) {
      if (previous == null || current != prev) {
        map[key] = current;
      }
    }

    putIfChanged('aisType', entity.aisType, previous?.aisType);
    putIfChanged('mmsi', entity.mmsi, previous?.mmsi);
    putIfChanged('name', entity.name, previous?.name);
    putIfChanged('type', entity.messageType, previous?.messageType);
    putIfChanged(
      'baseStationMmsi',
      entity.baseStationMmsi,
      previous?.baseStationMmsi,
    );
    putIfChanged(
      'latitude',
      entity.latitude.toProtocolString(isLongitude: false),
      previous?.latitude.toProtocolString(isLongitude: false),
    );
    putIfChanged(
      'longitude',
      entity.longitude.toProtocolString(isLongitude: true),
      previous?.longitude.toProtocolString(isLongitude: true),
    );
    putIfChanged('flags', entity.configFlags, previous?.configFlags);
    putIfChanged('dimensionA', entity.dimensionA, previous?.dimensionA);
    putIfChanged('dimensionB', entity.dimensionB, previous?.dimensionB);
    putIfChanged('dimensionC', entity.dimensionC, previous?.dimensionC);
    putIfChanged('dimensionD', entity.dimensionD, previous?.dimensionD);
    putIfChanged(
      'floatingRadius',
      entity.floatingRadius,
      previous?.floatingRadius,
    );
    putIfChanged('interval', entity.interval, previous?.interval);
    putIfChanged('startMin', entity.startMin, previous?.startMin);
    putIfChanged('msg21SlotA', entity.msg21SlotA, previous?.msg21SlotA);
    putIfChanged('msg6SlotA', entity.msg6SlotA, previous?.msg6SlotA);
    putIfChanged('msg21SlotB', entity.msg21SlotB, previous?.msg21SlotB);
    putIfChanged('msg6SlotB', entity.msg6SlotB, previous?.msg6SlotB);

    return map;
  }

  /// Sinh body đầy đủ gửi lên `POST /device/config` (`typeDevice: 1`).
  Map<String, dynamic> toRequestBody(
    String imei, {
    AisModuleConfigEntity? previous,
  }) {
    return {
      'imei': imei,
      'typeDevice': typeDeviceAis,
      'config': toConfigJson(previous: previous),
    };
  }

  /// Đóng gói payload đầy đủ 21 trường theo Bảng 1.1 NAN5000.
  Map<String, dynamic> toProtocolJson() {
    return {
      'header': protocolHeader, // 1
      'message_code': protocolMessageCode, // 2
      'ais_type': entity.aisType, // 3
      'mmsi': entity.mmsi, // 4
      'name': entity.name, // 5
      'type': entity.messageType, // 6
      'base_station_mmsi': int.tryParse(entity.baseStationMmsi) ?? 0, // 7
      'latitude': entity.latitude.toProtocolString(isLongitude: false), // 8
      'longitude': entity.longitude.toProtocolString(isLongitude: true), // 9
      'config_flags': entity.configFlags, // 10
      'dimension_a': entity.dimensionA, // 11
      'dimension_b': entity.dimensionB, // 12
      'dimension_c': entity.dimensionC, // 13
      'dimension_d': entity.dimensionD, // 14
      'floating_radius': entity.floatingRadius, // 15
      'interval': entity.interval, // 16
      'start_min': entity.startMin, // 17
      'msg21_slot_a': entity.msg21SlotA, // 18
      'msg6_slot_a': entity.msg6SlotA, // 19
      'msg21_slot_b': entity.msg21SlotB, // 20
      'msg6_slot_b': entity.msg6SlotB, // 21
    };
  }

  AisModuleConfigEntity toEntity() => entity;

  static int? _readInt(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value is num) return value.toInt();
      if (value != null) {
        final parsed = int.tryParse(value.toString().trim());
        if (parsed != null) return parsed;
      }
    }
    return null;
  }

  static String? _readString(Map<String, dynamic> json, List<String> keys) {
    for (final key in keys) {
      final value = json[key];
      if (value != null) {
        final text = value.toString().trim();
        if (text.isNotEmpty) return text;
      }
    }
    return null;
  }
}
