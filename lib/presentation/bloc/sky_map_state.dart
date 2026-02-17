import 'package:equatable/equatable.dart';
import 'package:sky_map/domain/entities/celestial_object.dart';
import 'package:sky_map/domain/entities/constellation.dart';
import 'package:sky_map/domain/entities/device_orientation.dart';
import 'package:sky_map/domain/entities/location_data.dart';

enum SkyMapStatus {
  initial,
  loading,
  loaded,
  error,
  permissionDenied,
}

class SkyMapState extends Equatable {
  final SkyMapStatus status;
  final List<CelestialObject> celestialObjects;
  final List<Constellation> constellations;
  final DeviceOrientation? deviceOrientation;
  final LocationData? location;
  final String? selectedObjectId;
  final String? errorMessage;

  const SkyMapState({
    this.status = SkyMapStatus.initial,
    this.celestialObjects = const [],
    this.constellations = const [],
    this.deviceOrientation,
    this.location,
    this.selectedObjectId,
    this.errorMessage,
  });

  SkyMapState copyWith({
    SkyMapStatus? status,
    List<CelestialObject>? celestialObjects,
    List<Constellation>? constellations,
    DeviceOrientation? deviceOrientation,
    LocationData? location,
    String? selectedObjectId,
    bool clearSelection = false,
    String? errorMessage,
  }) {
    return SkyMapState(
      status: status ?? this.status,
      celestialObjects: celestialObjects ?? this.celestialObjects,
      constellations: constellations ?? this.constellations,
      deviceOrientation: deviceOrientation ?? this.deviceOrientation,
      location: location ?? this.location,
      selectedObjectId: clearSelection ? null : (selectedObjectId ?? this.selectedObjectId),
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  CelestialObject? get selectedObject {
    if (selectedObjectId == null) return null;
    try {
      return celestialObjects.firstWhere((obj) => obj.id == selectedObjectId);
    } catch (e) {
      return null;
    }
  }

  @override
  List<Object?> get props => [
        status,
        celestialObjects,
        constellations,
        deviceOrientation,
        location,
        selectedObjectId,
        errorMessage,
      ];
}
