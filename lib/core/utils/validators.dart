import '../constants/app_constants.dart';

class Validators {
  Validators._();

  static String? validateDeviceName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Tên thiết bị không được để trống';
    }
    if (value.trim().length > AppConstants.maxDeviceNameLength) {
      return 'Tên thiết bị tối đa ${AppConstants.maxDeviceNameLength} ký tự';
    }
    return null;
  }

  static String? validateUdpPort(String? value, {bool required = true}) {
    if (value == null || value.trim().isEmpty) {
      return required ? 'UDP Port không được để trống' : null;
    }
    final port = int.tryParse(value.trim());
    if (port == null ||
        port < AppConstants.minUdpPort ||
        port > AppConstants.maxUdpPort) {
      return 'Port phải là số từ ${AppConstants.minUdpPort} đến ${AppConstants.maxUdpPort}';
    }
    return null;
  }

  static String? validateMmsi(String? value, {String label = 'MMSI'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label không được để trống';
    }
    final trimmed = value.trim();
    if (!RegExp(r'^\d+$').hasMatch(trimmed)) {
      return '$label chỉ được chứa ký tự số';
    }
    if (trimmed.length != AppConstants.mmsiLength) {
      return '$label phải gồm đúng ${AppConstants.mmsiLength} chữ số';
    }
    return null;
  }

  static String? validateAisName(String? value, {int maxLength = 34}) {
    if (value == null || value.trim().isEmpty) {
      return 'Tên thiết bị không được để trống';
    }
    final trimmed = value.trim();
    if (trimmed.length > maxLength) {
      return 'Tên thiết bị tối đa $maxLength ký tự';
    }
    if (!RegExp(r'^[\x20-\x7E]+$').hasMatch(trimmed)) {
      return 'Chỉ hỗ trợ ký tự ASCII không dấu';
    }
    return null;
  }

  static String? validateRequired(String? value, {required String label}) {
    if (value == null || value.trim().isEmpty) {
      return '$label không được để trống';
    }
    return null;
  }

  static String? validateIntRange(
    String? value, {
    required String label,
    required int min,
    required int max,
    bool required = true,
  }) {
    if (value == null || value.trim().isEmpty) {
      return required ? '$label không được để trống' : null;
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null || parsed < min || parsed > max) {
      return '$label phải từ $min đến $max';
    }
    return null;
  }

  static String? validatePositiveInt(
    String? value, {
    required String label,
    bool allowZero = false,
  }) {
    if (value == null || value.trim().isEmpty) {
      return '$label không được để trống';
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null || (allowZero ? parsed < 0 : parsed <= 0)) {
      return allowZero ? '$label phải ≥ 0' : '$label phải > 0';
    }
    return null;
  }

  static String? validateTimeSend(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Thời gian gửi tin không được để trống';
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null) {
      return 'Thời gian gửi tin không hợp lệ';
    }
    if (parsed < AppConstants.minTimeSendSeconds) {
      return 'Thời gian gửi tin không được nhỏ hơn ${AppConstants.minTimeSendSeconds}s';
    }
    if (parsed > AppConstants.maxTimeSendSeconds) {
      return 'Thời gian gửi tin không được lớn hơn ${AppConstants.maxTimeSendSeconds}s';
    }
    return null;
  }

  static String? validateDdmDegrees(
    String? value, {
    required bool isLongitude,
  }) {
    final maxDeg = isLongitude ? 180 : 90;
    return validateIntRange(
      value,
      label: 'Độ',
      min: 0,
      max: maxDeg,
    );
  }

  static String? validateDdmMinutes(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Phút không được để trống';
    }
    final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
    if (parsed == null || parsed < 0 || parsed >= 60) {
      return 'Phút từ 0 đến < 60';
    }
    return null;
  }

  static String? validateDoubleRange(
    String? value, {
    required String label,
    required double min,
    required double max,
    bool required = true,
  }) {
    if (value == null || value.trim().isEmpty) {
      return required ? '$label không được để trống' : null;
    }
    final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
    if (parsed == null || parsed < min || parsed > max) {
      return '$label phải từ $min đến $max';
    }
    return null;
  }
}

