import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/error_mapper.dart';
import '../../../domain/entities/ais_module_config_entity.dart';
import '../../../domain/usecases/get_ais_module_config_usecase.dart';
import '../../../domain/usecases/save_ais_module_config_usecase.dart';
import '../../common/models/config_feedback.dart';
import 'device_ais_config_state.dart';

/// Cubit riêng cho luồng cấu hình thiết bị AIS thật (NAN5000, `typeDevice: 1`).
class DeviceAisConfigCubit extends Cubit<DeviceAisConfigState> {
  final GetAisModuleConfigUseCase _getAisConfig;
  final SaveAisModuleConfigUseCase _saveAisConfig;

  int _feedbackCounter = 0;

  DeviceAisConfigCubit({
    required GetAisModuleConfigUseCase getAisConfig,
    required SaveAisModuleConfigUseCase saveAisConfig,
  }) : _getAisConfig = getAisConfig,
       _saveAisConfig = saveAisConfig,
       super(const DeviceAisConfigState());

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
      final config = await _getAisConfig(imei);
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
            title: 'Tải cấu hình AIS thất bại',
            message: failure.message,
          ),
        ),
      );
    }
  }

  void updateDraft(AisModuleConfigEntity updated) {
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
                message: 'Đã hoàn tác các thay đổi cấu hình AIS.',
              )
            : null,
        clearFeedback: !showFeedback,
      ),
    );
  }

  Future<void> save() async {
    final imei = state.imei;
    final draft = state.draft;
    if (imei == null || draft == null || state.isSubmitting) return;

    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      final saved = await _saveAisConfig(
        imei: imei,
        config: draft,
        previousConfig: state.saved,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          saved: saved,
          draft: saved,
          formRevision: state.formRevision + 1,
          feedback: _nextFeedback(
            type: DeviceConfigFeedbackType.success,
            title: 'Đã gửi cấu hình AIS',
            message: 'Bản tin cấu hình NAN5000 đã được gửi xuống thiết bị.',
          ),
        ),
      );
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
}
