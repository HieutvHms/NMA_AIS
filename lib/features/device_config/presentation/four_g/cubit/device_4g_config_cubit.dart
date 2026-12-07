import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/error_mapper.dart';
import '../../../domain/entities/device_4g_config_entity.dart';
import '../../../domain/usecases/get_device_4g_config_usecase.dart';
import '../../../domain/usecases/save_device_4g_config_usecase.dart';
import '../../common/models/config_feedback.dart';
import 'device_4g_config_state.dart';

/// Cubit riêng cho luồng cấu hình thiết bị 4G (`typeDevice: 0`).
class Device4gConfigCubit extends Cubit<Device4gConfigState> {
  final GetDevice4gConfigUseCase _get4gConfig;
  final SaveDevice4gConfigUseCase _save4gConfig;

  int _feedbackCounter = 0;

  Device4gConfigCubit({
    required GetDevice4gConfigUseCase get4gConfig,
    required SaveDevice4gConfigUseCase save4gConfig,
  }) : _get4gConfig = get4gConfig,
       _save4gConfig = save4gConfig,
       super(const Device4gConfigState());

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

  Future<void> loadForImei(String imei) async {
    emit(state.copyWith(imei: imei, isLoading: true, clearFeedback: true));
    try {
      final config = await _get4gConfig(imei);
      emit(
        state.copyWith(
          isLoading: false,
          saved: config,
          draft: config,
          formRevision: state.formRevision + 1,
        ),
      );
    } catch (e) {
      final failure = ErrorMapper.map(e);
      emit(
        state.copyWith(
          isLoading: false,
          feedback: _nextFeedback(
            type: DeviceConfigFeedbackType.error,
            title: 'Tải cấu hình 4G thất bại',
            message: failure.message,
          ),
        ),
      );
    }
  }

  void selectConfigType(Device4gConfigType cfType) {
    if (cfType == state.selectedConfigType) return;
    emit(
      state.copyWith(
        selectedConfigType: cfType,
        draft: state.saved,
        formRevision: state.formRevision + 1,
        clearFeedback: true,
      ),
    );
  }

  void updateDraft(Device4gConfigEntity updated) {
    emit(state.copyWith(draft: updated, clearFeedback: true));
  }

  void revert({bool showFeedback = true}) {
    if (state.saved == null) return;
    emit(
      state.copyWith(
        draft: state.saved,
        formRevision: state.formRevision + 1,
        feedback: showFeedback
            ? _nextFeedback(
                type: DeviceConfigFeedbackType.info,
                message: 'Đã hoàn tác các thay đổi cấu hình 4G.',
              )
            : null,
        clearFeedback: !showFeedback,
      ),
    );
  }

  /// Trả về `Device4gConfigEntity` đã lưu nếu thành công (để shell đồng bộ tên trạm nếu cần).
  Future<Device4gConfigEntity?> save() async {
    final imei = state.imei;
    final draft = state.draft;
    if (imei == null || draft == null || state.isSubmitting) return null;

    final cfType = state.selectedConfigType;
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));

    try {
      final saved = await _save4gConfig(
        imei: imei,
        config: draft,
        cfType: cfType,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          saved: saved,
          draft: saved,
          formRevision: state.formRevision + 1,
          feedback: _nextFeedback(
            type: DeviceConfigFeedbackType.success,
            title: 'Đã lưu cấu hình 4G',
            message: 'Đã cập nhật ${cfType.label.toLowerCase()} thành công.',
          ),
        ),
      );
      return saved;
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
      return null;
    }
  }
}
