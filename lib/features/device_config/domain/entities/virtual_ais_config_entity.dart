import 'package:equatable/equatable.dart';
import 'ais_module_config_entity.dart';

/// Entity cấu hình 1 thiết bị AIS ảo (Virtual AtoN) gắn với 1 trạm AIS thật.
/// Mỗi thiết bị AIS thật hỗ trợ tối đa [maxVirtualAisCount] (10) thiết bị ảo.
class VirtualAisConfigEntity extends Equatable {
  static const int maxVirtualAisCount = 10;
  static const int minIntervalMinutes = 3;
  static const int maxIntervalMinutes = 60;

  final String id;
  final String mmsi; // 9 chữ số
  final String name; // Tối đa 34 ký tự ASCII in hoa
  final int messageType; // Loại báo hiệu AtoN (0–31)
  final DdmCoordinate latitude; // Vĩ độ (ddmm.mmmm)
  final LatDirection latDirection; // N / S
  final DdmCoordinate longitude; // Kinh độ (dddmm.mmmm)
  final LonDirection lonDirection; // E / W
  final int dimensionA; // 0–511 m
  final int dimensionB; // 0–511 m
  final int dimensionC; // 0–63 m
  final int dimensionD; // 0–63 m
  final int interval; // 3–60 phút
  final int startMin; // 0–59 phút
  final int msg21SlotA; // 0–2249
  final int msg21SlotB; // 0–2249

  const VirtualAisConfigEntity({
    required this.id,
    required this.mmsi,
    required this.name,
    required this.messageType,
    required this.latitude,
    required this.latDirection,
    required this.longitude,
    required this.lonDirection,
    required this.dimensionA,
    required this.dimensionB,
    required this.dimensionC,
    required this.dimensionD,
    required this.interval,
    required this.startMin,
    required this.msg21SlotA,
    required this.msg21SlotB,
  });

  factory VirtualAisConfigEntity.empty({required String id}) {
    return VirtualAisConfigEntity(
      id: id,
      mmsi: '',
      name: '',
      messageType: 6,
      latitude: const DdmCoordinate(degrees: 0, minutes: 0),
      latDirection: LatDirection.north,
      longitude: const DdmCoordinate(degrees: 0, minutes: 0),
      lonDirection: LonDirection.east,
      dimensionA: 0,
      dimensionB: 0,
      dimensionC: 0,
      dimensionD: 0,
      interval: 3,
      startMin: 0,
      msg21SlotA: 0,
      msg21SlotB: 0,
    );
  }

  /// Bitmask hướng toạ độ (Bit 0: N/S, Bit 1: E/W).
  int get directionFlags =>
      latDirection.bitValue | (lonDirection.bitValue << 1);

  String get formattedCoordinate =>
      '${latitude.toProtocolString(isLongitude: false)} ${latDirection.label} · '
      '${longitude.toProtocolString(isLongitude: true)} ${lonDirection.label}';

  VirtualAisConfigEntity copyWith({
    String? id,
    String? mmsi,
    String? name,
    int? messageType,
    DdmCoordinate? latitude,
    LatDirection? latDirection,
    DdmCoordinate? longitude,
    LonDirection? lonDirection,
    int? dimensionA,
    int? dimensionB,
    int? dimensionC,
    int? dimensionD,
    int? interval,
    int? startMin,
    int? msg21SlotA,
    int? msg21SlotB,
  }) {
    return VirtualAisConfigEntity(
      id: id ?? this.id,
      mmsi: mmsi ?? this.mmsi,
      name: name ?? this.name,
      messageType: messageType ?? this.messageType,
      latitude: latitude ?? this.latitude,
      latDirection: latDirection ?? this.latDirection,
      longitude: longitude ?? this.longitude,
      lonDirection: lonDirection ?? this.lonDirection,
      dimensionA: dimensionA ?? this.dimensionA,
      dimensionB: dimensionB ?? this.dimensionB,
      dimensionC: dimensionC ?? this.dimensionC,
      dimensionD: dimensionD ?? this.dimensionD,
      interval: interval ?? this.interval,
      startMin: startMin ?? this.startMin,
      msg21SlotA: msg21SlotA ?? this.msg21SlotA,
      msg21SlotB: msg21SlotB ?? this.msg21SlotB,
    );
  }

  @override
  List<Object?> get props => [
    id,
    mmsi,
    name,
    messageType,
    latitude,
    latDirection,
    longitude,
    lonDirection,
    dimensionA,
    dimensionB,
    dimensionC,
    dimensionD,
    interval,
    startMin,
    msg21SlotA,
    msg21SlotB,
  ];
}
