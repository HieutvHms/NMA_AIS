import 'package:equatable/equatable.dart';
import '../../../domain/entities/config_station_entity.dart';

enum DeviceConfigTab { fourG, ais }

enum AisConfigMode { real, virtual }

enum ConfigStationLoadStatus { initial, loading, loaded, empty, error }

class ConfigStationState extends Equatable {
  final ConfigStationLoadStatus loadStatus;
  final String? errorMessage;
  final List<ConfigStationEntity> stations;
  final String? selectedImei;
  final DeviceConfigTab activeTab;
  final AisConfigMode aisMode;

  const ConfigStationState({
    this.loadStatus = ConfigStationLoadStatus.initial,
    this.errorMessage,
    this.stations = const [],
    this.selectedImei,
    this.activeTab = DeviceConfigTab.fourG,
    this.aisMode = AisConfigMode.real,
  });

  ConfigStationEntity? get selectedStation {
    if (selectedImei == null) return null;
    for (final s in stations) {
      if (s.imei == selectedImei) return s;
    }
    return null;
  }

  ConfigStationState copyWith({
    ConfigStationLoadStatus? loadStatus,
    String? errorMessage,
    bool clearErrorMessage = false,
    List<ConfigStationEntity>? stations,
    String? selectedImei,
    DeviceConfigTab? activeTab,
    AisConfigMode? aisMode,
  }) {
    return ConfigStationState(
      loadStatus: loadStatus ?? this.loadStatus,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      stations: stations ?? this.stations,
      selectedImei: selectedImei ?? this.selectedImei,
      activeTab: activeTab ?? this.activeTab,
      aisMode: aisMode ?? this.aisMode,
    );
  }

  @override
  List<Object?> get props => [
    loadStatus,
    errorMessage,
    stations,
    selectedImei,
    activeTab,
    aisMode,
  ];
}
