import '../../domain/entities/ais_module_config_entity.dart';

/// DTO ánh xạ trực tiếp với Bảng 1.1: Bản tin cấu hình thông tin NAN5000.
class AisModuleConfigModel {
  static const String protocolHeader = 'HMS'; // Trường 1
  static const int protocolMessageCode = 6; // Trường 2

  final AisModuleConfigEntity entity;

  const AisModuleConfigModel(this.entity);

  factory AisModuleConfigModel.fromEntity(AisModuleConfigEntity entity) {
    return AisModuleConfigModel(entity);
  }

  factory AisModuleConfigModel.fromJson(Map<String, dynamic> json) {
    final flags = (json['config_flags'] as num?)?.toInt() ?? 7;
    final parsedFlags = AisModuleConfigEntity.parseFlags(flags);

    final rawBaseMmsi = json['base_station_mmsi']?.toString() ?? '0';
    final normalizedBaseMmsi = rawBaseMmsi.replaceAll(RegExp(r'\D'), '').padLeft(
      9,
      '0',
    );

    return AisModuleConfigModel(
      AisModuleConfigEntity(
        aisType: (json['ais_type'] as num?)?.toInt() ?? 1,
        mmsi: (json['mmsi']?.toString() ?? '').padLeft(9, '0'),
        name: json['name']?.toString() ?? '',
        messageType: (json['type'] as num?)?.toInt() ?? 0,
        baseStationMmsi: normalizedBaseMmsi,
        latitude: DdmCoordinate.fromProtocolString(
          json['latitude']?.toString() ?? '0000.0000',
          isLongitude: false,
        ),
        latDirection: parsedFlags.lat,
        longitude: DdmCoordinate.fromProtocolString(
          json['longitude']?.toString() ?? '00000.0000',
          isLongitude: true,
        ),
        lonDirection: parsedFlags.lon,
        mode: parsedFlags.mode,
        dimensionA: (json['dimension_a'] as num?)?.toInt() ?? 0,
        dimensionB: (json['dimension_b'] as num?)?.toInt() ?? 0,
        dimensionC: (json['dimension_c'] as num?)?.toInt() ?? 0,
        dimensionD: (json['dimension_d'] as num?)?.toInt() ?? 0,
        floatingRadius: (json['floating_radius'] as num?)?.toInt() ?? 0,
        interval: (json['interval'] as num?)?.toInt() ?? 180,
        startMin: (json['start_min'] as num?)?.toInt() ?? 0,
        msg21SlotA: (json['msg21_slot_a'] as num?)?.toInt() ?? 0,
        msg6SlotA: (json['msg6_slot_a'] as num?)?.toInt() ?? 0,
        msg21SlotB: (json['msg21_slot_b'] as num?)?.toInt() ?? 0,
        msg6SlotB: (json['msg6_slot_b'] as num?)?.toInt() ?? 0,
      ),
    );
  }

  /// Đóng gói payload đầy đủ 21 trường theo Bảng 1.1 NAN5000 để gửi API BE.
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
}
