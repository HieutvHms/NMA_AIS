import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../core/error/error_mapper.dart';
import '../../../domain/entities/virtual_ais_config_entity.dart';
import '../../../domain/usecases/virtual_ais_usecases.dart';
import '../../common/models/config_feedback.dart';
import 'virtual_ais_state.dart';

/// Cubit riêng cho luồng quản lý & gửi cả danh sách thiết bị AIS ảo (tối đa 10).
class VirtualAisCubit extends Cubit<VirtualAisState> {
  final GetVirtualAisListUseCase _getVirtualAisList;
  final SubmitVirtualAisListUseCase _submitVirtualAisList;

  int _feedbackCounter = 0;

  VirtualAisCubit({
    required GetVirtualAisListUseCase getVirtualAisList,
    required SubmitVirtualAisListUseCase submitVirtualAisList,
  }) : _getVirtualAisList = getVirtualAisList,
       _submitVirtualAisList = submitVirtualAisList,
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
      emit(state.copyWith(isLoading: false, savedItems: list, items: list));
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

  /// Thêm hoặc cập nhật 1 thiết bị AIS ảo vào danh sách nháp trước khi gửi cả danh sách.
  void upsertDraft(VirtualAisConfigEntity config) {
    final next = List<VirtualAisConfigEntity>.of(state.items);
    final idx = next.indexWhere((e) => e.id == config.id);
    if (idx != -1) {
      next[idx] = config;
    } else {
      if (next.length >= VirtualAisConfigEntity.maxVirtualAisCount) return;
      next.add(config);
    }
    emit(state.copyWith(items: List.unmodifiable(next), clearFeedback: true));
  }

  /// Xoá 1 thiết bị AIS ảo khỏi danh sách nháp.
  void removeDraft(VirtualAisConfigEntity config) {
    final next = List<VirtualAisConfigEntity>.of(state.items)
      ..removeWhere((e) => e.id == config.id);
    emit(state.copyWith(items: List.unmodifiable(next), clearFeedback: true));
  }

  /// Hoàn tác danh sách nháp về danh sách đã gửi gần nhất.
  void revert({bool showFeedback = true}) {
    emit(
      state.copyWith(
        items: state.savedItems,
        feedback: showFeedback
            ? _nextFeedback(
                type: DeviceConfigFeedbackType.info,
                message: 'Đã hoàn tác các thay đổi danh sách AIS ảo.',
              )
            : null,
        clearFeedback: !showFeedback,
      ),
    );
  }

  /// Gửi toàn bộ danh sách thiết bị AIS ảo hiện tại lên BE.
  Future<void> submitAll() async {
    final imei = state.imei;
    if (imei == null || state.isSubmitting) return;

    emit(state.copyWith(isSubmitting: true, clearFeedback: true));
    try {
      final saved = await _submitVirtualAisList(imei: imei, items: state.items);
      emit(
        state.copyWith(
          isSubmitting: false,
          savedItems: saved,
          items: saved,
          feedback: _nextFeedback(
            type: DeviceConfigFeedbackType.success,
            title: 'Đã gửi cấu hình AIS ảo',
            message:
                'Đã gửi danh sách ${saved.length} thiết bị AIS ảo xuống trạm.',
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
            title: 'Gửi cấu hình AIS ảo thất bại',
            message: failure.message,
          ),
        ),
      );
    }
  }
}
