import 'package:equatable/equatable.dart';
import '../../../domain/entities/device_4g_config_entity.dart';
import '../../common/models/config_feedback.dart';

class Device4gConfigState extends Equatable {
  final String? imei;
  final Device4gConfigType selectedConfigType;
  final Device4gConfigEntity? saved;
  final Device4gConfigEntity? draft;
  final int formRevision;
  final bool isLoading;
  final bool isSubmitting;
  final DeviceConfigFeedback? feedback;

  const Device4gConfigState({
    this.imei,
    this.selectedConfigType = Device4gConfigType.name,
    this.saved,
    this.draft,
    this.formRevision = 0,
    this.isLoading = false,
    this.isSubmitting = false,
    this.feedback,
  });

  bool get isDirty {
    final d = draft;
    final s = saved;
    if (d == null || s == null) return false;
    return switch (selectedConfigType) {
      Device4gConfigType.name => d.name != s.name,
      Device4gConfigType.udpMain =>
        d.udpMainHost != s.udpMainHost || d.udpMainPort != s.udpMainPort,
      Device4gConfigType.udpSup =>
        d.udpSupHost != s.udpSupHost || d.udpSupPort != s.udpSupPort,
      Device4gConfigType.typeAis => d.typeAis != s.typeAis,
      Device4gConfigType.timeSend => d.timeSend != s.timeSend,
    };
  }

  Device4gConfigState copyWith({
    String? imei,
    Device4gConfigType? selectedConfigType,
    Device4gConfigEntity? saved,
    Device4gConfigEntity? draft,
    int? formRevision,
    bool? isLoading,
    bool? isSubmitting,
    DeviceConfigFeedback? feedback,
    bool clearFeedback = false,
  }) {
    return Device4gConfigState(
      imei: imei ?? this.imei,
      selectedConfigType: selectedConfigType ?? this.selectedConfigType,
      saved: saved ?? this.saved,
      draft: draft ?? this.draft,
      formRevision: formRevision ?? this.formRevision,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
    );
  }

  @override
  List<Object?> get props => [
    imei,
    selectedConfigType,
    saved,
    draft,
    formRevision,
    isLoading,
    isSubmitting,
    feedback,
  ];
}
