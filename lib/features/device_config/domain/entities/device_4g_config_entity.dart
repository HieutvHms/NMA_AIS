import 'package:equatable/equatable.dart';

/// Loại module AIS gắn với mạch 4G — khớp `enum TypeAIS` từ BE:
/// `Type1 = 0`, `NAN500 = 1`.
enum BoardAisModuleType {
  type1(0, 'Type1', 'Type1'),
  nan5000(1, 'NAN500', 'NAN5000');

  final int value;
  final String code;
  final String label;
  const BoardAisModuleType(this.value, this.code, this.label);

  static BoardAisModuleType fromValue(int? value) {
    return switch (value) {
      0 => BoardAisModuleType.type1,
      1 => BoardAisModuleType.nan5000,
      _ => BoardAisModuleType.nan5000,
    };
  }

  static BoardAisModuleType fromCode(String? code) {
    final normalized = code?.trim().toLowerCase();
    if (normalized == '0' ||
        normalized == 'type1' ||
        normalized == 'type 1' ||
        (normalized != null &&
            (normalized.contains('type1') || normalized.contains('type 1')))) {
      return BoardAisModuleType.type1;
    }
    return BoardAisModuleType.nan5000;
  }

  static BoardAisModuleType fromDynamic(dynamic raw) {
    if (raw is num) return fromValue(raw.toInt());
    return fromCode(raw?.toString());
  }
}

/// Mã loại cấu hình thiết bị 4G — khớp `enum ConfigType` từ BE.
enum Device4gConfigType {
  name(1, 'Tên thiết bị'),
  udpMain(2, 'Server UDP chính'),
  udpSup(3, 'Server UDP phụ'),
  typeAis(4, 'Loại module AIS'),
  timeSend(5, 'Thời gian gửi tin định kỳ');

  final int value;
  final String label;
  const Device4gConfigType(this.value, this.label);

  static Device4gConfigType? fromValue(int? value) {
    for (final item in Device4gConfigType.values) {
      if (item.value == value) return item;
    }
    return null;
  }
}

class Device4gConfigEntity extends Equatable {
  final String name;
  final String udpMainHost;
  final int udpMainPort;
  final String? udpSupHost;
  final int? udpSupPort;
  final BoardAisModuleType typeAis;
  final int timeSend;

  const Device4gConfigEntity({
    required this.name,
    required this.udpMainHost,
    required this.udpMainPort,
    this.udpSupHost,
    this.udpSupPort,
    required this.typeAis,
    required this.timeSend,
  });

  Device4gConfigEntity copyWith({
    String? name,
    String? udpMainHost,
    int? udpMainPort,
    String? udpSupHost,
    bool clearUdpSupHost = false,
    int? udpSupPort,
    bool clearUdpSupPort = false,
    BoardAisModuleType? typeAis,
    int? timeSend,
  }) {
    return Device4gConfigEntity(
      name: name ?? this.name,
      udpMainHost: udpMainHost ?? this.udpMainHost,
      udpMainPort: udpMainPort ?? this.udpMainPort,
      udpSupHost: clearUdpSupHost ? null : (udpSupHost ?? this.udpSupHost),
      udpSupPort: clearUdpSupPort ? null : (udpSupPort ?? this.udpSupPort),
      typeAis: typeAis ?? this.typeAis,
      timeSend: timeSend ?? this.timeSend,
    );
  }

  @override
  List<Object?> get props => [
    name,
    udpMainHost,
    udpMainPort,
    udpSupHost,
    udpSupPort,
    typeAis,
    timeSend,
  ];
}
