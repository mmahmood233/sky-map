import 'package:equatable/equatable.dart';

class SkyPosition extends Equatable {
  final double azimuth;
  final double altitude;
  final double x;
  final double y;
  final bool isVisible;

  const SkyPosition({
    required this.azimuth,
    required this.altitude,
    required this.x,
    required this.y,
    required this.isVisible,
  });

  @override
  List<Object?> get props => [azimuth, altitude, x, y, isVisible];
}
