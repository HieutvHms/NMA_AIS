import 'package:equatable/equatable.dart';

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
