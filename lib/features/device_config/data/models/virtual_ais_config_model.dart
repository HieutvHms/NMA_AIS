import '../../domain/entities/ais_module_config_entity.dart';
import '../../domain/entities/virtual_ais_config_entity.dart';

/// DTO ánh xạ dữ liệu cấu hình thiết bị AIS ảo (Virtual AtoN).
class VirtualAisConfigModel {
  final VirtualAisConfigEntity entity;

  const VirtualAisConfigModel(this.entity);

  factory VirtualAisConfigModel.fromEntity(VirtualAisConfigEntity entity) =>
      VirtualAisConfigModel(entity);

  factory VirtualAisConfigModel.fromJson(Map<String, dynamic> json) {
    final flags = _readInt(json, const ['flags', 'directionFlags']) ?? 3;
    final parsedFlags = AisModuleConfigEntity.parseFlags(flags);

    final rawMmsi = json['mmsi']?.toString().trim() ?? '';
    final normalizedMmsi = rawMmsi.isEmpty
        ? ''
        : rawMmsi.replaceAll(RegExp(r'\D'), '').padLeft(9, '0');

    return VirtualAisConfigModel(
      VirtualAisConfigEntity(
        id: json['id']?.toString().trim() ?? normalizedMmsi,
        mmsi: normalizedMmsi,
        name: json['name']?.toString().trim() ?? '',
        messageType: _readInt(json, const ['type', 'messageType']) ?? 6,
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
        dimensionA: _readInt(json, const ['dimensionA', 'dimension_a']) ?? 0,
        dimensionB: _readInt(json, const ['dimensionB', 'dimension_b']) ?? 0,
        dimensionC: _readInt(json, const ['dimensionC', 'dimension_c']) ?? 0,
        dimensionD: _readInt(json, const ['dimensionD', 'dimension_d']) ?? 0,
        interval: (_readInt(json, const ['interval']) ?? 3).clamp(
          VirtualAisConfigEntity.minIntervalMinutes,
          VirtualAisConfigEntity.maxIntervalMinutes,
        ),
        startMin: _readInt(json, const ['startMin', 'start_min']) ?? 0,
        msg21SlotA: _readInt(json, const ['msg21SlotA', 'msg21_slot_a']) ?? 0,
        msg21SlotB: _readInt(json, const ['msg21SlotB', 'msg21_slot_b']) ?? 0,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mmsi': entity.mmsi,
      'name': entity.name,
      'type': entity.messageType,
      'latitude': entity.latitude.toProtocolString(isLongitude: false),
      'longitude': entity.longitude.toProtocolString(isLongitude: true),
      'flags': entity.directionFlags,
      'dimensionA': entity.dimensionA,
      'dimensionB': entity.dimensionB,
      'dimensionC': entity.dimensionC,
      'dimensionD': entity.dimensionD,
      'interval': entity.interval,
      'startMin': entity.startMin,
      'msg21SlotA': entity.msg21SlotA,
      'msg21SlotB': entity.msg21SlotB,
    };
  }

  VirtualAisConfigEntity toEntity() => entity;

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
}
