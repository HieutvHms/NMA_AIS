import 'package:equatable/equatable.dart';
import '../../../device/domain/entities/device_entity.dart';
import '../../../monitoring/domain/entities/ais_target_entity.dart';

class OverviewState extends Equatable {
  final bool isLoading;
  final bool isRefreshing;
  final List<DeviceEntity> devices;
  final List<AisTargetEntity> aisTargets;

  // Các giá trị tổng hợp được tính sẵn 1 lần trong Cubit để UI đọc O(1)
  final int onlineDevices;
  final int stationOrAtonCount;
  final List<DeviceEntity> offlineDeviceList;
  final List<AisTargetEntity> abnormalAtonList;

  final String? devicesError;
  final String? aisError;
  final DateTime? lastUpdatedAt;

  const OverviewState({
    this.isLoading = true,
    this.isRefreshing = false,
    this.devices = const [],
    this.aisTargets = const [],
    this.onlineDevices = 0,
    this.stationOrAtonCount = 0,
    this.offlineDeviceList = const [],
    this.abnormalAtonList = const [],
    this.devicesError,
    this.aisError,
    this.lastUpdatedAt,
  });

  int get totalDevices => devices.length;
  int get offlineDevices => offlineDeviceList.length;

  int get totalAisTargets => aisTargets.length;
  int get vesselCount => totalAisTargets - stationOrAtonCount;

  int get totalAlerts => offlineDeviceList.length + abnormalAtonList.length;

  bool get hasBothErrors =>
      devicesError != null &&
      aisError != null &&
      devices.isEmpty &&
      aisTargets.isEmpty;

  String get formattedLastUpdated {
    final dt = lastUpdatedAt;
    if (dt == null) return '--:--';
    final local = dt.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  OverviewState copyWith({
    bool? isLoading,
    bool? isRefreshing,
    List<DeviceEntity>? devices,
    List<AisTargetEntity>? aisTargets,
    int? onlineDevices,
    int? stationOrAtonCount,
    List<DeviceEntity>? offlineDeviceList,
    List<AisTargetEntity>? abnormalAtonList,
    String? devicesError,
    bool clearDevicesError = false,
    String? aisError,
    bool clearAisError = false,
    DateTime? lastUpdatedAt,
  }) {
    return OverviewState(
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      devices: devices ?? this.devices,
      aisTargets: aisTargets ?? this.aisTargets,
      onlineDevices: onlineDevices ?? this.onlineDevices,
      stationOrAtonCount: stationOrAtonCount ?? this.stationOrAtonCount,
      offlineDeviceList: offlineDeviceList ?? this.offlineDeviceList,
      abnormalAtonList: abnormalAtonList ?? this.abnormalAtonList,
      devicesError: clearDevicesError
          ? null
          : (devicesError ?? this.devicesError),
      aisError: clearAisError ? null : (aisError ?? this.aisError),
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isRefreshing,
    devices,
    aisTargets,
    onlineDevices,
    stationOrAtonCount,
    offlineDeviceList,
    abnormalAtonList,
    devicesError,
    aisError,
    lastUpdatedAt,
  ];
}
