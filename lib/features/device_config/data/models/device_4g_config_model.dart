import '../../domain/entities/device_4g_config_entity.dart';

/// DTO ánh xạ trực tiếp với `ConfigDevice4GFields` của BE:
/// - `CfType` (`ConfigType`: 1..5)
/// - `ServerTCP` (`string?`)
/// - `Name` (`string?`)
/// - `UDPPortMain` (`string?`)
/// - `UDPPortSup` (`string?`)
/// - `type` (`TypeAIS?`: 0 = Type1, 1 = NAN500)
/// - `TimeSend` (`string?`)
class Device4gConfigModel {
  final Device4gConfigEntity entity;

  const Device4gConfigModel(this.entity);

  factory Device4gConfigModel.fromEntity(Device4gConfigEntity entity) {
    return Device4gConfigModel(entity);
  }

  factory Device4gConfigModel.fromJson(Map<String, dynamic> json) {
    final serverTcpRaw = _readString(json, const [
      'serverTCP',
      'serverTcp',
      'ServerTCP',
    ]);
    final udpMainRaw = _readString(json, const ['udpPortMain', 'UDPPortMain']);
    final udpSupRaw = _readString(json, const ['udpPortSup', 'UDPPortSup']);
    final nameRaw = _readString(json, const ['name', 'Name']) ?? '';
    final timeSendRaw = _readString(json, const ['timeSend', 'TimeSend']);
    final typeRaw = json['type'] ?? json['Type'];

    final tcp = _parseEndpoint(serverTcpRaw, defaultPort: 5050);
    final udpMain = _parseEndpoint(udpMainRaw, defaultPort: 5000);
    final udpSup = _parseOptionalEndpoint(udpSupRaw);

    return Device4gConfigModel(
      Device4gConfigEntity(
        serverTcpHost: tcp.host,
        serverTcpPort: tcp.port,
        name: nameRaw,
        udpMainHost: udpMain.host,
        udpMainPort: udpMain.port,
        udpSupHost: udpSup?.host,
        udpSupPort: udpSup?.port,
        typeAis: BoardAisModuleType.fromDynamic(typeRaw),
        timeSend: int.tryParse(timeSendRaw ?? '') ?? 180,
      ),
    );
  }

  /// Serialize toàn bộ object theo chuẩn `ConfigDevice4GFields`.
  Map<String, dynamic> toJson({Device4gConfigType? cfType}) {
    return {
      if (cfType != null) 'cfType': cfType.value,
      'serverTCP': _formatEndpoint(entity.serverTcpHost, entity.serverTcpPort),
      'name': entity.name,
      'udpPortMain': _formatEndpoint(entity.udpMainHost, entity.udpMainPort),
      'udpPortSup': _formatOptionalEndpoint(
        entity.udpSupHost,
        entity.udpSupPort,
      ),
      'type': entity.typeAis.value,
      'timeSend': entity.timeSend.toString(),
    };
  }

  /// Sinh payload lẻ cho đúng 1 `ConfigType` theo thiết kế nullable của BE.
  Map<String, dynamic> toConfigPayload(Device4gConfigType cfType) {
    return switch (cfType) {
      Device4gConfigType.name => {'cfType': cfType.value, 'name': entity.name},
      Device4gConfigType.udpMain => {
        'cfType': cfType.value,
        'udpPortMain': _formatEndpoint(entity.udpMainHost, entity.udpMainPort),
      },
      Device4gConfigType.udpSup => {
        'cfType': cfType.value,
        'udpPortSup': _formatOptionalEndpoint(
          entity.udpSupHost,
          entity.udpSupPort,
        ),
      },
      Device4gConfigType.typeAis => {
        'cfType': cfType.value,
        'type': entity.typeAis.value,
      },
      Device4gConfigType.timeSend => {
        'cfType': cfType.value,
        'timeSend': entity.timeSend.toString(),
      },
    };
  }

  /// So sánh với cấu hình trước đó và chỉ sinh payload cho các trường thực sự thay đổi.
  List<Map<String, dynamic>> toChangedPayloads(Device4gConfigEntity previous) {
    final payloads = <Map<String, dynamic>>[];

    if (entity.name != previous.name) {
      payloads.add(toConfigPayload(Device4gConfigType.name));
    }
    if (entity.udpMainHost != previous.udpMainHost ||
        entity.udpMainPort != previous.udpMainPort) {
      payloads.add(toConfigPayload(Device4gConfigType.udpMain));
    }
    if (entity.udpSupHost != previous.udpSupHost ||
        entity.udpSupPort != previous.udpSupPort) {
      payloads.add(toConfigPayload(Device4gConfigType.udpSup));
    }
    if (entity.typeAis != previous.typeAis) {
      payloads.add(toConfigPayload(Device4gConfigType.typeAis));
    }
    if (entity.timeSend != previous.timeSend) {
      payloads.add(toConfigPayload(Device4gConfigType.timeSend));
    }

    return payloads;
  }

  Device4gConfigEntity toEntity() => entity;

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

  /// Hỗ trợ parse cả `"host:port"`, `"host,port"` hoặc chỉ `"port"`.
  static ({String host, int port}) _parseEndpoint(
    String? raw, {
    required int defaultPort,
  }) {
    if (raw == null || raw.isEmpty) return (host: '', port: defaultPort);
    final separator = raw.contains(',')
        ? ','
        : (raw.contains(':') ? ':' : null);
    if (separator != null) {
      final idx = raw.lastIndexOf(separator);
      final host = raw.substring(0, idx).trim();
      final port = int.tryParse(raw.substring(idx + 1).trim()) ?? defaultPort;
      return (host: host, port: port);
    }
    final portOnly = int.tryParse(raw);
    if (portOnly != null) return (host: '', port: portOnly);
    return (host: raw, port: defaultPort);
  }

  static ({String? host, int? port})? _parseOptionalEndpoint(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final separator = raw.contains(',')
        ? ','
        : (raw.contains(':') ? ':' : null);
    if (separator != null) {
      final idx = raw.lastIndexOf(separator);
      final host = raw.substring(0, idx).trim();
      final port = int.tryParse(raw.substring(idx + 1).trim());
      if (host.isEmpty && port == null) return null;
      return (host: host.isEmpty ? null : host, port: port);
    }
    final portOnly = int.tryParse(raw);
    if (portOnly != null) return (host: null, port: portOnly);
    return (host: raw, port: null);
  }

  static String _formatEndpoint(String host, int port) {
    final trimmedHost = host.trim();
    return trimmedHost.isEmpty ? '$port' : '$trimmedHost:$port';
  }

  static String? _formatOptionalEndpoint(String? host, int? port) {
    final trimmedHost = host?.trim() ?? '';
    if (trimmedHost.isEmpty && port == null) return null;
    if (trimmedHost.isEmpty) return '$port';
    if (port == null) return trimmedHost;
    return '$trimmedHost:$port';
  }
}
