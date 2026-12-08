import 'package:equatable/equatable.dart';
import '../../../domain/entities/virtual_ais_config_entity.dart';
import '../../common/models/config_feedback.dart';

class VirtualAisState extends Equatable {
  final String? imei;
  final List<VirtualAisConfigEntity> savedItems;
  final List<VirtualAisConfigEntity> items;
  final bool isLoading;
  final bool isSubmitting;
  final DeviceConfigFeedback? feedback;

  const VirtualAisState({
    this.imei,
    this.savedItems = const [],
    this.items = const [],
    this.isLoading = false,
    this.isSubmitting = false,
    this.feedback,
  });

  bool get canAdd => items.length < VirtualAisConfigEntity.maxVirtualAisCount;

  bool get isDirty {
    if (items.length != savedItems.length) return true;
    for (int i = 0; i < items.length; i++) {
      if (items[i] != savedItems[i]) return true;
    }
    return false;
  }

  VirtualAisState copyWith({
    String? imei,
    List<VirtualAisConfigEntity>? savedItems,
    List<VirtualAisConfigEntity>? items,
    bool? isLoading,
    bool? isSubmitting,
    DeviceConfigFeedback? feedback,
    bool clearFeedback = false,
  }) {
    return VirtualAisState(
      imei: imei ?? this.imei,
      savedItems: savedItems ?? this.savedItems,
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      feedback: clearFeedback ? null : (feedback ?? this.feedback),
    );
  }

  @override
  List<Object?> get props => [
    imei,
    savedItems,
    items,
    isLoading,
    isSubmitting,
    feedback,
  ];
}
