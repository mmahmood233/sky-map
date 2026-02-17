import 'package:equatable/equatable.dart';

class DeviceOrientation extends Equatable {
  final double azimuth;
  final double pitch;
  final double roll;
  final DateTime timestamp;

  const DeviceOrientation({
    required this.azimuth,
    required this.pitch,
    required this.roll,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [azimuth, pitch, roll, timestamp];
}
