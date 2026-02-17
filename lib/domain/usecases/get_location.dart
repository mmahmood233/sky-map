import 'package:sky_map/domain/entities/location_data.dart';
import 'package:sky_map/domain/repositories/sensor_repository.dart';

class GetLocation {
  final SensorRepository repository;

  GetLocation(this.repository);

  Future<LocationData> call() async {
    return await repository.getCurrentLocation();
  }
}
