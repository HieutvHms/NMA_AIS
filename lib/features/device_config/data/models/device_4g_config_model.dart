import '../../domain/entities/device_4g_config_entity.dart';

/// DTO ánh xạ cấu hình mạch 4G AIS.PW.P sang JSON và chuỗi lệnh SET.
class Device4gConfigModel {
  final Device4gConfigEntity entity;

  const Device4gConfigModel(this.entity);

  factory Device4gConfigModel.fromEntity(Device4gConfigEntity entity) {
    return Device4gConfigModel(entity);
  }

  factory Device4gConfigModel.fromJson(Map<String, dynamic> json) {
    final extAddr = json['udp_ext_address']?.toString().trim();
    return Device4gConfigModel(
      Device4gConfigEntity(
        tcpAddress: json['tcp_address']?.toString() ?? '',
        tcpPort: (json['tcp_port'] as num?)?.toInt() ?? 5050,
        deviceName: json['device_name']?.toString() ?? '',
        udpMainAddress: json['udp_main_address']?.toString() ?? '',
        udpMainPort: (json['udp_main_port'] as num?)?.toInt() ?? 5000,
        udpExtAddress: (extAddr == null || extAddr.isEmpty) ? null : extAddr,
        udpExtPort: (json['udp_ext_port'] as num?)?.toInt(),
        aisType: BoardAisModuleType.fromCode(json['ais_type']?.toString()),
        reportIntervalSec:
            (json['report_interval_sec'] as num?)?.toInt() ?? 180,
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'tcp_address': entity.tcpAddress,
      'tcp_port': entity.tcpPort,
      'device_name': entity.deviceName,
      'udp_main_address': entity.udpMainAddress,
      'udp_main_port': entity.udpMainPort,
      'udp_ext_address': entity.udpExtAddress,
      'udp_ext_port': entity.udpExtPort,
      'ais_type': entity.aisType.code,
      'report_interval_sec': entity.reportIntervalSec,
    };
  }

  /// Sinh danh sách lệnh chuẩn mạch AIS.PW.P (SET,1 / 2 / 4 / 5 / 6 / 7).
  List<String> toSetCommands() {
    final commands = <String>[
      'SET,1,${entity.tcpAddress},${entity.tcpPort}',
      'SET,2,${entity.deviceName}',
      'SET,4,${entity.udpMainAddress},${entity.udpMainPort}',
    ];

    if (entity.udpExtAddress != null &&
        entity.udpExtAddress!.trim().isNotEmpty &&
        entity.udpExtPort != null) {
      commands.add('SET,5,${entity.udpExtAddress},${entity.udpExtPort}');
    }

    commands.addAll([
      'SET,6,${entity.aisType.code}',
      'SET,7,${entity.reportIntervalSec}',
    ]);

    return commands;
  }

  Device4gConfigEntity toEntity() => entity;
}
