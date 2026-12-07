import 'package:equatable/equatable.dart';
import '../../../domain/entities/ais_module_config_entity.dart';
import '../../common/models/config_feedback.dart';

class DeviceAisConfigState extends Equatable {
  final String? imei;
  final AisModuleConfigEntity? saved;
  final AisModuleConfigEntity? draft;
  final int formRevision;
  final bool isLoading;
  final bool isSubmitting;
  final DeviceConfigFeedback? feedback;

  const DeviceAisConfigState({
    this.imei,
    this.saved,
    this.draft,
    this.formRevision = 0,
    this.isLoading = false,
    this.isSubmitting = false,
    this.feedback,
  });

  bool get isDirty => draft != null && saved != null && draft != saved;

  DeviceAisConfigState copyWith({
    String? imei,
    AisModuleConfigEntity? saved,
    AisModuleConfigEntity? draft,
    int? formRevision,
    bool? isLoading,
    bool? isSubmitting,
    DeviceConfigFeedback? feedback,
    bool clearFeedback = false,
  }) {
    return DeviceAisConfigState(
      imei: imei ?? this.imei,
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
    saved,
    draft,
    formRevision,
    isLoading,
    isSubmitting,
    feedback,
  ];
}
