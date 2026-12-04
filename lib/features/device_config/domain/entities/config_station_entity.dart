import 'package:equatable/equatable.dart';

class ConfigStationEntity extends Equatable {
  final String imei;
  final String stationName;

  const ConfigStationEntity({required this.imei, required this.stationName});

  String get displayLabel =>
      stationName.isNotEmpty ? '$stationName ($imei)' : imei;

  @override
  List<Object?> get props => [imei, stationName];
}
