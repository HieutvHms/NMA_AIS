import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/error_mapper.dart';
import '../../../domain/entities/virtual_ais_config_entity.dart';
import '../../../domain/usecases/virtual_ais_usecases.dart';
import '../../common/models/config_feedback.dart';
import 'virtual_ais_state.dart';

/// Cubit riêng cho luồng quản lý & cấu hình tối đa 10 thiết bị AIS ảo (VirtualAtoN).
class VirtualAisCubit extends Cubit<VirtualAisState> {
  final GetVirtualAisListUseCase _getVirtualAisList;
  final SaveVirtualAisUseCase _saveVirtualAis;
  final DeleteVirtualAisUseCase _deleteVirtualAis;

  int _feedbackCounter = 0;

  VirtualAisCubit({
    required GetVirtualAisListUseCase getVirtualAisList,
    required SaveVirtualAisUseCase saveVirtualAis,
    required DeleteVirtualAisUseCase deleteVirtualAis,
  }) : _getVirtualAisList = getVirtualAisList,
       _saveVirtualAis = saveVirtualAis,
       _deleteVirtualAis = deleteVirtualAis,
       super(const VirtualAisState());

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
      final list = await _getVirtualAisList(imei);
      emit(state.copyWith(isLoading: false, items: list));
    } catch (e) {
      final failure = ErrorMapper.map(e);
      emit(
        state.copyWith(
          isLoading: false,
          feedback: _nextFeedback(
            type: DeviceConfigFeedbackType.error,
            title: 'Tải danh sách AIS ảo thất bại',
            message: failure.message,
          ),
        ),
      );
    }
  }

  Future<void> save(VirtualAisConfigEntity config) async {
    final imei = state.imei;
    if (imei == null || state.isSubmitting) return;

    final isEdit = state.items.any((e) => e.id == config.id);
    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      final updated = await _saveVirtualAis(imei: imei, config: config);
      emit(
        state.copyWith(
          isSubmitting: false,
          items: updated,
          feedback: _nextFeedback(
            type: DeviceConfigFeedbackType.success,
            title: isEdit ? 'Đã cập nhật AIS ảo' : 'Đã thêm AIS ảo',
            message: isEdit
                ? 'Thông số thiết bị AIS ảo "${config.name}" đã được cập nhật.'
                : 'Đã thêm thiết bị AIS ảo "${config.name}" (${updated.length}/${VirtualAisConfigEntity.maxVirtualAisCount}).',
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
            title: 'Lưu AIS ảo thất bại',
            message: failure.message,
          ),
        ),
      );
    }
  }

  Future<void> delete(VirtualAisConfigEntity config) async {
    final imei = state.imei;
    if (imei == null || state.isSubmitting) return;

    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      final updated = await _deleteVirtualAis(
        imei: imei,
        virtualId: config.id,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          items: updated,
          feedback: _nextFeedback(
            type: DeviceConfigFeedbackType.success,
            title: 'Đã xoá AIS ảo',
            message: 'Đã xoá thiết bị AIS ảo "${config.name}".',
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
            title: 'Xoá AIS ảo thất bại',
            message: failure.message,
          ),
        ),
      );
    }
  }
}
