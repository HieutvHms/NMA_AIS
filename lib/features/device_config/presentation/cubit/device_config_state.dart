import 'package:equatable/equatable.dart';
import '../../domain/entities/ais_module_config_entity.dart';
import '../../domain/entities/config_station_entity.dart';
import '../../domain/entities/device_4g_config_entity.dart';

enum DeviceConfigTab { fourG, ais }

enum DeviceConfigLoadStatus { initial, loading, loaded, empty, error }

enum DeviceConfigFeedbackType { success, error, info }

class DeviceConfigFeedback extends Equatable {
  final int id;
  final DeviceConfigFeedbackType type;
  final String title;
  final String message;

  const DeviceConfigFeedback({
    required this.id,
    required this.type,
    this.title = '',
    required this.message,
  });

  @override
  List<Object?> get props => [id, type, title, message];
}

class DeviceConfigState extends Equatable {
  final DeviceConfigLoadStatus loadStatus;
  final String? errorMessage;
  final List<ConfigStationEntity> stations;
  final String? selectedImei;
  final DeviceConfigTab activeTab;
  final Device4gConfigType selected4gConfigType;
  final bool isSwitchingStation;
  final Device4gConfigEntity? saved4g;
  final Device4gConfigEntity? draft4g;
  final AisModuleConfigEntity? savedAis;
  final AisModuleConfigEntity? draftAis;
  final int formRevision;
  final bool isSubmitting;
  final bool isRefreshing;
  final bool isRebooting;
  final DeviceConfigFeedback? feedback;

  const DeviceConfigState({
    this.loadStatus = DeviceConfigLoadStatus.initial,
    this.errorMessage,
    this.stations = const [],
    this.selectedImei,
    this.activeTab = DeviceConfigTab.fourG,
    this.selected4gConfigType = Device4gConfigType.name,
    this.isSwitchingStation = false,
    this.saved4g,
    this.draft4g,
    this.savedAis,
    this.draftAis,
    this.formRevision = 0,
    this.isSubmitting = false,
    this.isRefreshing = false,
    this.isRebooting = false,
    this.feedback,
  });

  ConfigStationEntity? get selectedStation {
    if (selectedImei == null) return null;
    for (final s in stations) {
      if (s.imei == selectedImei) return s;
    }
    return null;
  }

  bool get is4gDirty {
    final draft = draft4g;
    final saved = saved4g;
    if (draft == null || saved == null) return false;
    return switch (selected4gConfigType) {
      Device4gConfigType.name => draft.name != saved.name,
      Device4gConfigType.udpMain =>
        draft.udpMainHost != saved.udpMainHost ||
            draft.udpMainPort != saved.udpMainPort,
      Device4gConfigType.udpSup =>
        draft.udpSupHost != saved.udpSupHost ||
            draft.udpSupPort != saved.udpSupPort,
      Device4gConfigType.typeAis => draft.typeAis != saved.typeAis,
      Device4gConfigType.timeSend => draft.timeSend != saved.timeSend,
    };
  }

  bool get isAisDirty =>
      draftAis != null && savedAis != null && draftAis != savedAis;

  bool get isActiveTabDirty =>
      activeTab == DeviceConfigTab.fourG ? is4gDirty : isAisDirty;

  bool get hasAnyUnsavedChanges => is4gDirty || isAisDirty;

  bool get isBusy => isSubmitting || isRefreshing || isRebooting;

  DeviceConfigState copyWith({
    DeviceConfigLoadStatus? loadStatus,
    String? errorMessage,
    bool clearErrorMessage = false,
    List<ConfigStationEntity>? stations,
    String? selectedImei,
    DeviceConfigTab? activeTab,
    Device4gConfigType? selected4gConfigType,
    bool? isSwitchingStation,
    Device4gConfigEntity? saved4g,
    Device4gConfigEntity? draft4g,
    AisModuleConfigEntity? savedAis,
    AisModuleConfigEntity? draftAis,
    int? formRevision,
    bool? isSubmitting,
    bool? isRefreshing,
    bool? isRebooting,
    DeviceConfigFeedback? feedback,
    bool clearFeedback = false,
  }) {
    return DeviceConfigState(
      loadStatus: loadStatus ?? this.loadStatus,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      stations: stations ?? this.stations,
      selectedImei: selectedImei ?? this.selectedImei,
      activeTab: activeTab ?? this.activeTab,
      selected4gConfigType: selected4gConfigType ?? this.selected4gConfigType,
      isSwitchingStation: isSwitchingStation ?? this.isSwitchingStation,
      saved4g: saved4g ?? this.saved4g,
      draft4g: draft4g ?? this.draft4g,
      savedAis: savedAis ?? this.savedAis,
      draftAis: draftAis ?? this.draftAis,
      formRevision: formRevision ?? this.formRevision,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      isRebooting: isRebooting ?? this.isRebooting,
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
    );
  }

  @override
  List<Object?> get props => [
    loadStatus,
    errorMessage,
    stations,
    selectedImei,
    activeTab,
    selected4gConfigType,
    isSwitchingStation,
    saved4g,
    draft4g,
    savedAis,
    draftAis,
    formRevision,
    isSubmitting,
    isRefreshing,
    isRebooting,
    feedback,
  ];
}
