import '../../domain/entities/device_4g_config_entity.dart';

/// DTO ánh xạ cấu hình thiết bị 4G với API `/device/config` (`typeDevice: 0`).
/// Mỗi lần cấu hình chỉ gửi đúng 1 `type` + `value` + `server`:
/// 1 = Name, 2 = UDPMain, 3 = UDPSup, 4 = TypeAIS, 5 = TimeSend.
/// - `UDPMain` / `UDPSup`: `value` = port, `server` = IP/domain.
/// - Các cấu hình còn lại: `server` để trống `""`.
class Device4gConfigModel {
  static const int typeDevice4g = 0;

  final Device4gConfigEntity entity;

  const Device4gConfigModel(this.entity);

  factory Device4gConfigModel.fromEntity(Device4gConfigEntity entity) =>
      Device4gConfigModel(entity);

  factory Device4gConfigModel.fromJson(Map<String, dynamic> json) {
    final udpMain = _parseEndpoint(json['udpPortMain']?.toString().trim());
    final udpSup = _parseEndpoint(json['udpPortSup']?.toString().trim());
    final rawServerMain = json['udpServerMain']?.toString().trim() ?? '';
    final rawServerSup = json['udpServerSup']?.toString().trim() ?? '';

    return Device4gConfigModel(
      Device4gConfigEntity(
        name: json['name']?.toString().trim() ?? '',
        udpMainHost: rawServerMain.isNotEmpty
            ? rawServerMain
            : (udpMain?.host ?? ''),
        udpMainPort: udpMain?.port ?? 0,
        udpSupHost: rawServerSup.isNotEmpty ? rawServerSup : udpSup?.host,
        udpSupPort: udpSup?.port,
        typeAis: BoardAisModuleType.fromDynamic(json['type']),
        timeSend:
            int.tryParse(json['timeSend']?.toString().trim() ?? '') ?? 180,
      ),
    );
  }

  /// Sinh body `POST /device/config` (`typeDevice: 0`) cho đúng 1 [cfType].
  Map<String, dynamic> toRequestBody(String imei, Device4gConfigType cfType) {
    final value = switch (cfType) {
      Device4gConfigType.name => entity.name.trim(),
      Device4gConfigType.udpMain =>
        entity.udpMainPort > 0 ? entity.udpMainPort.toString() : '',
      Device4gConfigType.udpSup =>
        (entity.udpSupPort != null && entity.udpSupPort! > 0)
            ? entity.udpSupPort.toString()
            : '',
      Device4gConfigType.typeAis => entity.typeAis.value.toString(),
      Device4gConfigType.timeSend => entity.timeSend.toString(),
    };

    final server = switch (cfType) {
      Device4gConfigType.udpMain => entity.udpMainHost.trim(),
      Device4gConfigType.udpSup => entity.udpSupHost?.trim() ?? '',
      Device4gConfigType.name ||
      Device4gConfigType.typeAis ||
      Device4gConfigType.timeSend => '',
    };

    return {
      'imei': imei,
      'typeDevice': typeDevice4g,
      'config4G': {'type': cfType.value, 'value': value, 'server': server},
    };
  }

  Device4gConfigEntity toEntity() => entity;

  /// Hỗ trợ parse `"host:port"`, `"host,port"` hoặc chỉ `"port"`.
  static ({String? host, int? port})? _parseEndpoint(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final sep = raw.contains(',') ? ',' : (raw.contains(':') ? ':' : null);
    if (sep != null) {
      final idx = raw.lastIndexOf(sep);
      final host = raw.substring(0, idx).trim();
      final port = int.tryParse(raw.substring(idx + 1).trim());
      if (host.isEmpty && port == null) return null;
      return (host: host.isEmpty ? null : host, port: port);
    }
    final portOnly = int.tryParse(raw);
    return portOnly != null
        ? (host: null, port: portOnly)
        : (host: raw, port: null);
  }
}
