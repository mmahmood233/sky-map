import 'package:equatable/equatable.dart';
import 'package:sky_map/domain/entities/device_orientation.dart';

abstract class SkyMapEvent extends Equatable {
  const SkyMapEvent();

  @override
  List<Object?> get props => [];
}

class LoadCelestialData extends SkyMapEvent {
  const LoadCelestialData();
}

class UpdateDeviceOrientation extends SkyMapEvent {
  final DeviceOrientation orientation;

  const UpdateDeviceOrientation(this.orientation);

  @override
  List<Object?> get props => [orientation];
}

class UpdateLocation extends SkyMapEvent {
  const UpdateLocation();
}

class SelectCelestialObject extends SkyMapEvent {
  final String? objectId;

  const SelectCelestialObject(this.objectId);

  @override
  List<Object?> get props => [objectId];
}

class RequestPermissions extends SkyMapEvent {
  const RequestPermissions();
}
