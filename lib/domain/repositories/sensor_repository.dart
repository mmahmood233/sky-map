import 'package:sky_map/domain/entities/device_orientation.dart';
import 'package:sky_map/domain/entities/location_data.dart';

abstract class SensorRepository {
  Stream<DeviceOrientation> getDeviceOrientation();
  Future<LocationData> getCurrentLocation();
  Future<bool> requestLocationPermission();
}
