import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/error_mapper.dart';
import '../../../domain/entities/config_station_entity.dart';
import '../../../domain/usecases/get_config_stations_usecase.dart';
import 'config_station_state.dart';

/// Cubit quản lý danh sách trạm (IMEI), trạm đang chọn và tab/chế độ hiển thị.
class ConfigStationCubit extends Cubit<ConfigStationState> {
  final GetConfigStationsUseCase _getStations;

  ConfigStationCubit({required GetConfigStationsUseCase getStations})
    : _getStations = getStations,
      super(const ConfigStationState());

  Future<String?> initialize({
    String? initialImei,
    String? initialStationName,
    DeviceConfigTab initialTab = DeviceConfigTab.fourG,
  }) async {
    emit(
      state.copyWith(
        loadStatus: ConfigStationLoadStatus.loading,
        activeTab: initialTab,
        clearErrorMessage: true,
      ),
    );

    try {
      final stations = await _getStations(
        ensureImei: initialImei,
        ensureStationName: initialStationName,
      );

      if (stations.isEmpty) {
        emit(
          state.copyWith(
            loadStatus: ConfigStationLoadStatus.empty,
            stations: const [],
          ),
        );
        return null;
      }

      final targetImei =
          (initialImei != null && stations.any((s) => s.imei == initialImei))
          ? initialImei
          : stations.first.imei;

      emit(
        state.copyWith(
          loadStatus: ConfigStationLoadStatus.loaded,
          stations: stations,
          selectedImei: targetImei,
        ),
      );
      return targetImei;
    } catch (e) {
      final failure = ErrorMapper.map(e);
      emit(
        state.copyWith(
          loadStatus: ConfigStationLoadStatus.error,
          errorMessage: failure.message,
        ),
      );
      return null;
    }
  }

  /// Làm mới danh sách trạm từ API `/device/query` mà không làm mất bản nháp đang sửa.
  Future<List<ConfigStationEntity>> refreshStations() async {
    try {
      final stations = await _getStations();
      if (!isClosed) {
        emit(state.copyWith(stations: stations));
      }
      return stations;
    } catch (_) {
      return state.stations;
    }
  }

  void selectStation(String imei) {
    if (imei == state.selectedImei) return;
    emit(state.copyWith(selectedImei: imei));
  }

  void switchTab(DeviceConfigTab tab) {
    if (tab == state.activeTab) return;
    emit(state.copyWith(activeTab: tab));
  }

  void switchAisMode(AisConfigMode mode) {
    if (mode == state.aisMode) return;
    emit(state.copyWith(aisMode: mode));
  }

  /// Đồng bộ lại tên trạm trên selector sau khi đổi tên thiết bị 4G thành công.
  void updateStationName(String imei, String newName) {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;
    final updated = state.stations
        .map(
          (s) => s.imei == imei
              ? ConfigStationEntity(imei: s.imei, stationName: trimmed)
              : s,
        )
        .toList();
    emit(state.copyWith(stations: updated));
  }
}
