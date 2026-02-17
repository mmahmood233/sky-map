import 'package:sky_map/domain/entities/device_orientation.dart';
import 'package:sky_map/domain/repositories/sensor_repository.dart';

class GetDeviceOrientation {
  final SensorRepository repository;

  GetDeviceOrientation(this.repository);

  Stream<DeviceOrientation> call() {
    return repository.getDeviceOrientation();
  }
}
