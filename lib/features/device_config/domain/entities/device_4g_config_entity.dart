import 'package:equatable/equatable.dart';

/// Loại module AIS kết nối với mạch AIS.PW.P (SET,6,AISType).
enum BoardAisModuleType {
  type1('Type1', 'Type1'),
  nan5000('NAN5000', 'NAN5000');

  final String code;
  final String label;
  const BoardAisModuleType(this.code, this.label);

  static BoardAisModuleType fromCode(String? code) {
    final normalized = code?.trim().toLowerCase();
    if (normalized == 'type1' || normalized == 'type 1') {
      return BoardAisModuleType.type1;
    }
    return BoardAisModuleType.nan5000;
  }
}

/// Entity cấu hình mạch 4G AIS.PW.P gồm 6 lệnh cấu hình chuẩn:
/// 1. SET,1,TCPAddress,Port
/// 2. SET,2,DeviceName
/// 3. SET,4,UDPmainAddress,Port
/// 4. SET,5,UDPextAddress,Port
/// 5. SET,6,AISType (Type1 | NAN5000)
/// 6. SET,7,ThoiGianGuiTin
class Device4gConfigEntity extends Equatable {
  final String tcpAddress; // SET,1
  final int tcpPort; // SET,1
  final String deviceName; // SET,2
  final String udpMainAddress; // SET,4
  final int udpMainPort; // SET,4
  final String? udpExtAddress; // SET,5 (tuỳ chọn)
  final int? udpExtPort; // SET,5 (tuỳ chọn)
  final BoardAisModuleType aisType; // SET,6
  final int reportIntervalSec; // SET,7 (Thời gian gửi tin định kỳ, giây)

  const Device4gConfigEntity({
    required this.tcpAddress,
    required this.tcpPort,
    required this.deviceName,
    required this.udpMainAddress,
    required this.udpMainPort,
    this.udpExtAddress,
    this.udpExtPort,
    required this.aisType,
    required this.reportIntervalSec,
  });

  Device4gConfigEntity copyWith({
    String? tcpAddress,
    int? tcpPort,
    String? deviceName,
    String? udpMainAddress,
    int? udpMainPort,
    String? udpExtAddress,
    bool clearUdpExtAddress = false,
    int? udpExtPort,
    bool clearUdpExtPort = false,
    BoardAisModuleType? aisType,
    int? reportIntervalSec,
  }) {
    return Device4gConfigEntity(
      tcpAddress: tcpAddress ?? this.tcpAddress,
      tcpPort: tcpPort ?? this.tcpPort,
      deviceName: deviceName ?? this.deviceName,
      udpMainAddress: udpMainAddress ?? this.udpMainAddress,
      udpMainPort: udpMainPort ?? this.udpMainPort,
      udpExtAddress: clearUdpExtAddress
          ? null
          : (udpExtAddress ?? this.udpExtAddress),
      udpExtPort: clearUdpExtPort ? null : (udpExtPort ?? this.udpExtPort),
      aisType: aisType ?? this.aisType,
      reportIntervalSec: reportIntervalSec ?? this.reportIntervalSec,
    );
  }

  @override
  List<Object?> get props => [
    tcpAddress,
    tcpPort,
    deviceName,
    udpMainAddress,
    udpMainPort,
    udpExtAddress,
    udpExtPort,
    aisType,
    reportIntervalSec,
  ];
}
