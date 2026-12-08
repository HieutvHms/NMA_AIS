import '../../domain/entities/ais_module_config_entity.dart';

/// DTO ánh xạ cấu hình module AIS thật với API `/device/config` (`typeDevice: 1`).
class AisModuleConfigModel {
  static const int typeDeviceAis = 1;

  final AisModuleConfigEntity entity;

  const AisModuleConfigModel(this.entity);

  factory AisModuleConfigModel.fromEntity(AisModuleConfigEntity entity) {
    return AisModuleConfigModel(entity);
  }

  factory AisModuleConfigModel.fromJson(Map<String, dynamic> json) {
    final flags = _readInt(json, 'flags') ?? 7;
    final parsedFlags = AisModuleConfigEntity.parseFlags(flags);

    final rawMmsi = _readString(json, 'mmsi') ?? '';
    final normalizedMmsi = rawMmsi.isEmpty
        ? ''
        : rawMmsi.replaceAll(RegExp(r'\D'), '').padLeft(9, '0');

    final rawBaseMmsi = _readString(json, 'baseStationMMSI') ?? '0';
    final normalizedBaseMmsi = rawBaseMmsi
        .replaceAll(RegExp(r'\D'), '')
        .padLeft(9, '0');

    return AisModuleConfigModel(
      AisModuleConfigEntity(
        aisType: _readInt(json, 'aisType') ?? 1,
        mmsi: normalizedMmsi,
        name: _readString(json, 'name') ?? '',
        messageType: _readInt(json, 'type') ?? 0,
        baseStationMmsi: normalizedBaseMmsi,
        latitude: DdmCoordinate.fromProtocolString(
          _readString(json, 'latitude') ?? '0000.0000',
          isLongitude: false,
        ),
        latDirection: parsedFlags.lat,
        longitude: DdmCoordinate.fromProtocolString(
          _readString(json, 'longitude') ?? '0000.0000',
          isLongitude: true,
        ),
        lonDirection: parsedFlags.lon,
        mode: parsedFlags.mode,
        dimensionA: _readInt(json, 'dimensionA') ?? 0,
        dimensionB: _readInt(json, 'dimensionB') ?? 0,
        dimensionC: _readInt(json, 'dimensionC') ?? 0,
        dimensionD: _readInt(json, 'dimensionD') ?? 0,
        floatingRadius: _readInt(json, 'floatingRadius') ?? 0,
        interval: _readInt(json, 'interval') ?? 180,
        startMin: _readInt(json, 'startMin') ?? 0,
        msg21SlotA: _readInt(json, 'msg21SlotA') ?? 0,
        msg6SlotA: _readInt(json, 'msg6SlotA') ?? 0,
        msg21SlotB: _readInt(json, 'msg21SlotB') ?? 0,
        msg6SlotB: _readInt(json, 'msg6SlotB') ?? 0,
      ),
    );
  }

  /// Tạo map `config` đầy đủ 19 trường theo contract `/device/config` (`typeDevice: 1`).
  Map<String, dynamic> toConfigJson() {
    return {
      'aisType': entity.aisType,
      'mmsi': entity.mmsi,
      'name': entity.name,
      'type': entity.messageType,
      'baseStationMMSI': int.tryParse(entity.baseStationMmsi) ?? 0,
      'latitude': entity.latitude.toProtocolString(isLongitude: false),
      'longitude': entity.longitude.toProtocolString(isLongitude: true),
      'flags': entity.configFlags,
      'dimensionA': entity.dimensionA,
      'dimensionB': entity.dimensionB,
      'dimensionC': entity.dimensionC,
      'dimensionD': entity.dimensionD,
      'floatingRadius': entity.floatingRadius,
      'interval': entity.interval,
      'startMin': entity.startMin,
      'msg21SlotA': entity.msg21SlotA,
      'msg6SlotA': entity.msg6SlotA,
      'msg21SlotB': entity.msg21SlotB,
      'msg6SlotB': entity.msg6SlotB,
    };
  }

  /// Sinh body đầy đủ gửi lên `POST /device/config` (`typeDevice: 1`).
  Map<String, dynamic> toRequestBody(String imei) {
    return {
      'imei': imei,
      'typeDevice': typeDeviceAis,
      'config': toConfigJson(),
    };
  }

  AisModuleConfigEntity toEntity() => entity;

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
