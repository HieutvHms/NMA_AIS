import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/error/error_mapper.dart';
import '../../domain/entities/ais_module_config_entity.dart';
import '../../domain/entities/config_station_entity.dart';
import '../../domain/entities/device_4g_config_entity.dart';
import '../../domain/usecases/device_config_actions_usecase.dart';
import '../../domain/usecases/get_ais_module_config_usecase.dart';
import '../../domain/usecases/get_config_stations_usecase.dart';
import '../../domain/usecases/get_device_4g_config_usecase.dart';
import '../../domain/usecases/save_ais_module_config_usecase.dart';
import '../../domain/usecases/save_device_4g_config_usecase.dart';
import 'device_config_state.dart';

class DeviceConfigCubit extends Cubit<DeviceConfigState> {
  final GetConfigStationsUseCase _getStations;
  final GetDevice4gConfigUseCase _get4gConfig;
  final SaveDevice4gConfigUseCase _save4gConfig;
  final GetAisModuleConfigUseCase _getAisConfig;
  final SaveAisModuleConfigUseCase _saveAisConfig;
  final RebootDeviceUseCase _rebootDevice;

  int _feedbackCounter = 0;

  DeviceConfigCubit({
    required GetConfigStationsUseCase getStations,
    required GetDevice4gConfigUseCase get4gConfig,
    required SaveDevice4gConfigUseCase save4gConfig,
    required GetAisModuleConfigUseCase getAisConfig,
    required SaveAisModuleConfigUseCase saveAisConfig,
    required RebootDeviceUseCase rebootDevice,
  }) : _getStations = getStations,
       _get4gConfig = get4gConfig,
       _save4gConfig = save4gConfig,
       _getAisConfig = getAisConfig,
       _saveAisConfig = saveAisConfig,
       _rebootDevice = rebootDevice,
       super(const DeviceConfigState());

  DeviceConfigFeedback _nextFeedback({
    required DeviceConfigFeedbackType type,
    String title = '',
    required String message,
  }) {
    _feedbackCounter++;
    return DeviceConfigFeedback(
      id: _feedbackCounter,
      type: type,
      title: title,
      message: message,
    );
  }

  /// Tải danh sách trạm (IMEI) và nạp cấu hình 4G + AIS cho trạm mặc định / được chọn.
  Future<void> initialize({
    String? initialImei,
    String? initialStationName,
    bool? initialIsOnline,
    DeviceConfigTab initialTab = DeviceConfigTab.fourG,
  }) async {
    emit(
      state.copyWith(
        loadStatus: DeviceConfigLoadStatus.loading,
        activeTab: initialTab,
        clearErrorMessage: true,
        clearFeedback: true,
      ),
    );

    try {
      final stations = await _getStations(
        ensureImei: initialImei,
        ensureStationName: initialStationName,
        ensureIsOnline: initialIsOnline,
      );

      if (stations.isEmpty) {
        emit(
          state.copyWith(
            loadStatus: DeviceConfigLoadStatus.empty,
            stations: const [],
          ),
        );
        return;
      }

      final targetImei =
          (initialImei != null && stations.any((s) => s.imei == initialImei))
          ? initialImei
          : stations.first.imei;

      final results = await Future.wait([
        _get4gConfig(targetImei),
        _getAisConfig(targetImei),
      ]);

      final config4g = results[0] as Device4gConfigEntity;
      final configAis = results[1] as AisModuleConfigEntity;

      emit(
        state.copyWith(
          loadStatus: DeviceConfigLoadStatus.loaded,
          stations: stations,
          selectedImei: targetImei,
          saved4g: config4g,
          draft4g: config4g,
          savedAis: configAis,
          draftAis: configAis,
          formRevision: state.formRevision + 1,
        ),
      );
    } catch (e) {
      final failure = ErrorMapper.map(e);
      emit(
        state.copyWith(
          loadStatus: DeviceConfigLoadStatus.error,
          errorMessage: failure.message,
        ),
      );
    }
  }

  /// Chuyển sang trạm IMEI khác và tải cấu hình 4G + AIS tương ứng.
  Future<void> selectStation(String imei) async {
    if (imei == state.selectedImei || state.isSwitchingStation) return;

    emit(
      state.copyWith(
        selectedImei: imei,
        isSwitchingStation: true,
        clearFeedback: true,
      ),
    );

    try {
      final results = await Future.wait([
        _get4gConfig(imei),
        _getAisConfig(imei),
      ]);

      final config4g = results[0] as Device4gConfigEntity;
      final configAis = results[1] as AisModuleConfigEntity;

      emit(
        state.copyWith(
          isSwitchingStation: false,
          saved4g: config4g,
          draft4g: config4g,
          savedAis: configAis,
          draftAis: configAis,
          formRevision: state.formRevision + 1,
        ),
      );
    } catch (e) {
      final failure = ErrorMapper.map(e);
      emit(
        state.copyWith(
          isSwitchingStation: false,
          feedback: _nextFeedback(
            type: DeviceConfigFeedbackType.error,
            title: 'Tải cấu hình thất bại',
            message: failure.message,
          ),
        ),
      );
    }
  }

  void switchTab(DeviceConfigTab tab) {
    if (tab == state.activeTab) return;
    emit(state.copyWith(activeTab: tab, clearFeedback: true));
  }

  /// Chọn 1 loại cấu hình 4G duy nhất (đặt lại draft về saved để chỉ gửi đúng 1 lệnh cfType).
  void select4gConfigType(Device4gConfigType cfType) {
    if (cfType == state.selected4gConfigType) return;
    emit(
      state.copyWith(
        selected4gConfigType: cfType,
        draft4g: state.saved4g,
        formRevision: state.formRevision + 1,
        clearFeedback: true,
      ),
    );
  }

  void updateDraft4g(Device4gConfigEntity updated) {
    emit(state.copyWith(draft4g: updated, clearFeedback: true));
  }

  void updateDraftAis(AisModuleConfigEntity updated) {
    emit(state.copyWith(draftAis: updated, clearFeedback: true));
  }

  /// Hoàn tác bản nháp của tab đang mở về giá trị đã lưu gần nhất.
  void revertActiveTab() {
    if (state.activeTab == DeviceConfigTab.fourG && state.saved4g != null) {
      emit(
        state.copyWith(
          draft4g: state.saved4g,
          formRevision: state.formRevision + 1,
          feedback: _nextFeedback(
            type: DeviceConfigFeedbackType.info,
            message: 'Đã hoàn tác các thay đổi cấu hình 4G.',
          ),
        ),
      );
    } else if (state.activeTab == DeviceConfigTab.ais &&
        state.savedAis != null) {
      emit(
        state.copyWith(
          draftAis: state.savedAis,
          formRevision: state.formRevision + 1,
          feedback: _nextFeedback(
            type: DeviceConfigFeedbackType.info,
            message: 'Đã hoàn tác các thay đổi cấu hình AIS.',
          ),
        ),
      );
    }
  }

  /// Lưu cấu hình của tab đang mở (4G hoặc AIS NAN5000).
  Future<void> saveActiveConfig() async {
    final imei = state.selectedImei;
    if (imei == null || state.isBusy) return;

    emit(state.copyWith(isSubmitting: true, clearFeedback: true));

    try {
      if (state.activeTab == DeviceConfigTab.fourG) {
        final draft = state.draft4g;
        if (draft == null) return;
        final cfType = state.selected4gConfigType;
        final saved = await _save4gConfig(
          imei: imei,
          config: draft,
          cfType: cfType,
        );
        final updatedStations = state.stations
            .map(
              (s) =>
                  cfType == Device4gConfigType.name &&
                      s.imei == imei &&
                      saved.name.trim().isNotEmpty
                  ? ConfigStationEntity(
                      imei: s.imei,
                      stationName: saved.name.trim(),
                    )
                  : s,
            )
            .toList();
        emit(
          state.copyWith(
            isSubmitting: false,
            stations: updatedStations,
            saved4g: saved,
            draft4g: saved,
            formRevision: state.formRevision + 1,
            feedback: _nextFeedback(
              type: DeviceConfigFeedbackType.success,
              title: 'Đã lưu cấu hình 4G',
              message:
                  'Đã cập nhật ${cfType.label.toLowerCase()} thành công.',
            ),
          ),
        );
      } else {
        final draft = state.draftAis;
        if (draft == null) return;
        final saved = await _saveAisConfig(
          imei: imei,
          config: draft,
          previousConfig: state.savedAis,
        );
        emit(
          state.copyWith(
            isSubmitting: false,
            savedAis: saved,
            draftAis: saved,
            formRevision: state.formRevision + 1,
            feedback: _nextFeedback(
              type: DeviceConfigFeedbackType.success,
              title: 'Đã gửi cấu hình AIS',
              message: 'Bản tin cấu hình NAN5000 đã được gửi xuống thiết bị.',
            ),
          ),
        );
      }
    } catch (e) {
      final failure = ErrorMapper.map(e);
      emit(
        state.copyWith(
          isSubmitting: false,
          feedback: _nextFeedback(
            type: DeviceConfigFeedbackType.error,
            title: 'Lưu cấu hình thất bại',
            message: failure.message,
          ),
        ),
      );
    }
  }

  /// Đọc lại cấu hình hiện tại từ thiết bị cho tab đang mở.
  Future<void> reloadActiveConfig() async {
    final imei = state.selectedImei;
    if (imei == null || state.isBusy) return;

    emit(state.copyWith(isRefreshing: true, clearFeedback: true));

    try {
      if (state.activeTab == DeviceConfigTab.fourG) {
        final latest = await _get4gConfig(imei);
        emit(
          state.copyWith(
            isRefreshing: false,
            saved4g: latest,
            draft4g: latest,
            formRevision: state.formRevision + 1,
            feedback: _nextFeedback(
              type: DeviceConfigFeedbackType.success,
              message: 'Đã đọc lại cấu hình thiết bị 4G.',
            ),
          ),
        );
      } else {
        final latest = await _getAisConfig(imei);
        emit(
          state.copyWith(
            isRefreshing: false,
            savedAis: latest,
            draftAis: latest,
            formRevision: state.formRevision + 1,
            feedback: _nextFeedback(
              type: DeviceConfigFeedbackType.success,
              message: 'Đã đọc lại cấu hình module AIS.',
            ),
          ),
        );
      }
    } catch (e) {
      final failure = ErrorMapper.map(e);
      emit(
        state.copyWith(
          isRefreshing: false,
          feedback: _nextFeedback(
            type: DeviceConfigFeedbackType.error,
            title: 'Đọc cấu hình thất bại',
            message: failure.message,
          ),
        ),
      );
    }
  }

  /// Gửi lệnh khởi động lại thiết bị 4G độc lập (không đi qua nút Lưu).
  Future<void> rebootSelectedDevice() async {
    final imei = state.selectedImei;
    if (imei == null || state.isBusy) return;

    emit(state.copyWith(isRebooting: true, clearFeedback: true));

    try {
      await _rebootDevice(imei);
      emit(
        state.copyWith(
          isRebooting: false,
          feedback: _nextFeedback(
            type: DeviceConfigFeedbackType.success,
            title: 'Đã gửi lệnh khởi động lại',
            message: 'Trạm $imei sẽ khởi động lại trong giây lát.',
          ),
        ),
      );
    } catch (e) {
      final failure = ErrorMapper.map(e);
      emit(
        state.copyWith(
          isRebooting: false,
          feedback: _nextFeedback(
            type: DeviceConfigFeedbackType.error,
            title: 'Không thể khởi động lại',
            message: failure.message,
          ),
        ),
      );
    }
  }
}
