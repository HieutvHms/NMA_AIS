import '../../domain/entities/ais_module_config_entity.dart';
import '../../domain/entities/virtual_ais_config_entity.dart';

/// DTO ánh xạ cấu hình thiết bị AIS ảo (Virtual AtoN) với API `/device/config` (`typeDevice: 2`).
class VirtualAisConfigModel {
  static const int typeDeviceVirtualAis = 2;

  final VirtualAisConfigEntity entity;

  const VirtualAisConfigModel(this.entity);

  factory VirtualAisConfigModel.fromEntity(VirtualAisConfigEntity entity) =>
      VirtualAisConfigModel(entity);

  factory VirtualAisConfigModel.fromJson(Map<String, dynamic> json) {
    final flags = _readInt(json, 'flags') ?? 3;
    final parsedFlags = AisModuleConfigEntity.parseFlags(flags);

    final rawMmsi = _readString(json, 'mmsi') ?? '';
    final normalizedMmsi = rawMmsi.isEmpty
        ? ''
        : rawMmsi.replaceAll(RegExp(r'\D'), '').padLeft(9, '0');
    final position = _readInt(json, 'position') ?? 0;

    return VirtualAisConfigModel(
      VirtualAisConfigEntity(
        id: normalizedMmsi.isNotEmpty ? normalizedMmsi : 'virtual_$position',
        aisType: _readInt(json, 'aisType') ?? 1,
        position: position,
        mmsi: normalizedMmsi,
        name: _readString(json, 'name') ?? '',
        messageType: _readInt(json, 'type') ?? 6,
        latitude: DdmCoordinate.fromProtocolString(
          _readString(json, 'latitude') ?? '0000.0000',
          isLongitude: false,
        ),
        latDirection: parsedFlags.lat,
        longitude: DdmCoordinate.fromProtocolString(
          _readString(json, 'longitude') ?? '00000.0000',
          isLongitude: true,
        ),
        lonDirection: parsedFlags.lon,
        dimensionA: _readInt(json, 'dimensionA') ?? 0,
        dimensionB: _readInt(json, 'dimensionB') ?? 0,
        dimensionC: _readInt(json, 'dimensionC') ?? 0,
        dimensionD: _readInt(json, 'dimensionD') ?? 0,
        interval: (_readInt(json, 'interval') ?? 3).clamp(
          VirtualAisConfigEntity.minIntervalMinutes,
          VirtualAisConfigEntity.maxIntervalMinutes,
        ),
        startMin: _readInt(json, 'startMin') ?? 0,
        msg21SlotA: _readInt(json, 'msg21SlotA') ?? 0,
        msg21SlotB: _readInt(json, 'msg21SlotB') ?? 0,
      ),
    );
  }

  /// Chuyển 1 thiết bị AIS ảo thành phần tử trong mảng `configVirtual`.
  Map<String, dynamic> toJson({int? aisType, int? position}) {
    return {
      'aisType': aisType ?? entity.aisType,
      'position': position ?? entity.position,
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

  /// Sinh body đầy đủ gửi lên `POST /device/config` (`typeDevice: 2`).
  static Map<String, dynamic> toRequestBody(
    String imei,
    List<VirtualAisConfigEntity> items, {
    int? aisType,
  }) {
    return {
      'imei': imei,
      'typeDevice': typeDeviceVirtualAis,
      'configVirtual': [
        for (var i = 0; i < items.length; i++)
          VirtualAisConfigModel.fromEntity(
            items[i],
          ).toJson(aisType: aisType, position: i + 1),
      ],
    };
  }

  VirtualAisConfigEntity toEntity() => entity;

  static int? _readInt(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is num) return value.toInt();
    if (value != null) {
      return int.tryParse(value.toString().trim());
    }
    return null;
  }

  static String? _readString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value != null) {
      final text = value.toString().trim();
      if (text.isNotEmpty) return text;
    }
    return null;
  }
}
