import 'package:equatable/equatable.dart';

enum LatDirection {
  north(1, 'N'),
  south(0, 'S');

  final int bitValue;
  final String label;
  const LatDirection(this.bitValue, this.label);
}

enum LonDirection {
  east(1, 'E'),
  west(0, 'W');

  final int bitValue;
  final String label;
  const LonDirection(this.bitValue, this.label);
}

enum AisMessageMode {
  modeA(1, 'Mode A'),
  modeB(0, 'Mode B');

  final int bitValue;
  final String label;
  const AisMessageMode(this.bitValue, this.label);
}

class AisOptionItem extends Equatable {
  final int value;
  final String label;

  const AisOptionItem(this.value, this.label);

  @override
  List<Object?> get props => [value, label];
}

// Danh mục giá trị tham chiếu cho module AIS NAN5000.
class AisConfigOptions {
  AisConfigOptions._();

  static const List<AisOptionItem> aisModuleTypes = [
    AisOptionItem(1, '1 · NAN5000 (AtoN)'),
    AisOptionItem(2, '2 · NAN5000-S (AtoN Dual)'),
    AisOptionItem(3, '3 · AIS Base Station'),
  ];

  static const List<AisOptionItem> messageTypes = [
    AisOptionItem(0, '0 · Mặc định (Chưa chỉ định)'),
    AisOptionItem(1, '1 · Điểm tham chiếu (Reference)'),
    AisOptionItem(5, '5 · Đèn hiệu / Hải đăng'),
    AisOptionItem(14, '14 · Phao tiêu cố định'),
    AisOptionItem(19, '19 · Phao báo hiệu hàng hải'),
    AisOptionItem(20, '20 · Phao hướng Bắc (Cardinal N)'),
    AisOptionItem(21, '21 · Phao hướng Đông (Cardinal E)'),
    AisOptionItem(22, '22 · Phao hướng Nam (Cardinal S)'),
    AisOptionItem(23, '23 · Phao hướng Tây (Cardinal W)'),
    AisOptionItem(24, '24 · Phao mạn trái (Port hand)'),
    AisOptionItem(25, '25 · Phao mạn phải (Starboard hand)'),
    AisOptionItem(28, '28 · Phao chướng ngại độc lập'),
    AisOptionItem(29, '29 · Phao vùng nước an toàn'),
    AisOptionItem(30, '30 · Phao dấu hiệu đặc biệt'),
  ];
}

class DdmCoordinate extends Equatable {
  final int degrees;
  final double minutes;

  const DdmCoordinate({required this.degrees, required this.minutes});

  String toProtocolString({required bool isLongitude}) {
    final degWidth = isLongitude ? 3 : 2;
    final degStr = degrees.toString().padLeft(degWidth, '0');
    final fixedMin = minutes.toStringAsFixed(4);
    final parts = fixedMin.split('.');
    final minInt = parts[0].padLeft(2, '0');
    final minFrac = parts.length > 1 ? parts[1] : '0000';
    return '$degStr$minInt.$minFrac';
  }

  static DdmCoordinate fromProtocolString(
    String raw, {
    required bool isLongitude,
  }) {
    final cleaned = raw.trim();
    final degWidth = isLongitude ? 3 : 2;
    if (cleaned.length <= degWidth) {
      return const DdmCoordinate(degrees: 0, minutes: 0);
    }

    final dotIndex = cleaned.indexOf('.');
    final intPart = dotIndex == -1 ? cleaned : cleaned.substring(0, dotIndex);
    final fracPart = dotIndex == -1 ? '0000' : cleaned.substring(dotIndex + 1);

    if (intPart.length < 3) {
      return DdmCoordinate(
        degrees: 0,
        minutes: double.tryParse('$intPart.$fracPart') ?? 0,
      );
    }

    final splitAt = intPart.length - 2;
    final deg = int.tryParse(intPart.substring(0, splitAt)) ?? 0;
    final minStr = '${intPart.substring(splitAt)}.$fracPart';
    final min = double.tryParse(minStr) ?? 0;
    return DdmCoordinate(degrees: deg, minutes: min);
  }

  String get formattedMinutes => minutes.toStringAsFixed(4);

  @override
  List<Object?> get props => [degrees, minutes];
}

/// Entity cấu hình module AIS NAN5000 (19 trường UI từ Bảng 1.1;
class AisModuleConfigEntity extends Equatable {
  final int aisType; // Trường 3: Loại AIS
  final String mmsi; // Trường 4: MMSI (9 chữ số)
  final String name; // Trường 5: Tên thiết bị (tối đa 34 ký tự)
  final int messageType; // Trường 6: Type (Loại bản tin)
  final String baseStationMmsi; // Trường 7: BaseStationMMSI (9 chữ số)
  final DdmCoordinate latitude; // Trường 8: Vĩ độ (ddmm.mmmm)
  final LatDirection latDirection; // Trường 10 - Bit 0 (1: N, 0: S)
  final DdmCoordinate longitude; // Trường 9: Kinh độ (dddmm.mmmm)
  final LonDirection lonDirection; // Trường 10 - Bit 1 (1: E, 0: W)
  final AisMessageMode mode; // Trường 10 - Bit 2 (1: Mode A, 0: Mode B)
  final int dimensionA; // Trường 11 (0-511)
  final int dimensionB; // Trường 12 (0-511)
  final int dimensionC; // Trường 13 (0-63)
  final int dimensionD; // Trường 14 (0-63)
  final int floatingRadius; // Trường 15 (m)
  final int interval; // Trường 16 (s)
  final int startMin; // Trường 17 (0-59)
  final int msg21SlotA; // Trường 18 (0-2249)
  final int msg6SlotA; // Trường 19 (0-2249)
  final int msg21SlotB; // Trường 20 (0-2249)
  final int msg6SlotB; // Trường 21 (0-2249)

  const AisModuleConfigEntity({
    required this.aisType,
    required this.mmsi,
    required this.name,
    required this.messageType,
    required this.baseStationMmsi,
    required this.latitude,
    required this.latDirection,
    required this.longitude,
    required this.lonDirection,
    required this.mode,
    required this.dimensionA,
    required this.dimensionB,
    required this.dimensionC,
    required this.dimensionD,
    required this.floatingRadius,
    required this.interval,
    required this.startMin,
    required this.msg21SlotA,
    required this.msg6SlotA,
    required this.msg21SlotB,
    required this.msg6SlotB,
  });

  /// Trường 10: Đóng gói bitmask (Bit 0: N/S, Bit 1: E/W, Bit 2: Mode A/B).
  int get configFlags =>
      latDirection.bitValue |
      (lonDirection.bitValue << 1) |
      (mode.bitValue << 2);

  /// Giải mã bitmask Trường 10 thành hướng vĩ độ, hướngthiết kế nav kinh độ và mode bản tin.
  static ({LatDirection lat, LonDirection lon, AisMessageMode mode}) parseFlags(
    int flags,
  ) {
    return (
      lat: (flags & 1) == 1 ? LatDirection.north : LatDirection.south,
      lon: ((flags >> 1) & 1) == 1 ? LonDirection.east : LonDirection.west,
      mode: ((flags >> 2) & 1) == 1
          ? AisMessageMode.modeA
          : AisMessageMode.modeB,
    );
  }

  AisModuleConfigEntity copyWith({
    int? aisType,
    String? mmsi,
    String? name,
    int? messageType,
    String? baseStationMmsi,
    DdmCoordinate? latitude,
    LatDirection? latDirection,
    DdmCoordinate? longitude,
    LonDirection? lonDirection,
    AisMessageMode? mode,
    int? dimensionA,
    int? dimensionB,
    int? dimensionC,
    int? dimensionD,
    int? floatingRadius,
    int? interval,
    int? startMin,
    int? msg21SlotA,
    int? msg6SlotA,
    int? msg21SlotB,
    int? msg6SlotB,
  }) {
    return AisModuleConfigEntity(
      aisType: aisType ?? this.aisType,
      mmsi: mmsi ?? this.mmsi,
      name: name ?? this.name,
      messageType: messageType ?? this.messageType,
      baseStationMmsi: baseStationMmsi ?? this.baseStationMmsi,
      latitude: latitude ?? this.latitude,
      latDirection: latDirection ?? this.latDirection,
      longitude: longitude ?? this.longitude,
      lonDirection: lonDirection ?? this.lonDirection,
      mode: mode ?? this.mode,
      dimensionA: dimensionA ?? this.dimensionA,
      dimensionB: dimensionB ?? this.dimensionB,
      dimensionC: dimensionC ?? this.dimensionC,
      dimensionD: dimensionD ?? this.dimensionD,
      floatingRadius: floatingRadius ?? this.floatingRadius,
      interval: interval ?? this.interval,
      startMin: startMin ?? this.startMin,
      msg21SlotA: msg21SlotA ?? this.msg21SlotA,
      msg6SlotA: msg6SlotA ?? this.msg6SlotA,
      msg21SlotB: msg21SlotB ?? this.msg21SlotB,
      msg6SlotB: msg6SlotB ?? this.msg6SlotB,
    );
  }

  @override
  List<Object?> get props => [
    aisType,
    mmsi,
    name,
    messageType,
    baseStationMmsi,
    latitude,
    latDirection,
    longitude,
    lonDirection,
    mode,
    dimensionA,
    dimensionB,
    dimensionC,
    dimensionD,
    floatingRadius,
    interval,
    startMin,
    msg21SlotA,
    msg6SlotA,
    msg21SlotB,
    msg6SlotB,
  ];
}
