import 'package:sky_map/data/datasources/sensor_datasource.dart';
import 'package:sky_map/domain/entities/device_orientation.dart';
import 'package:sky_map/domain/entities/location_data.dart';
import 'package:sky_map/domain/repositories/sensor_repository.dart';

class SensorRepositoryImpl implements SensorRepository {
  final SensorDataSource dataSource;

  SensorRepositoryImpl({required this.dataSource});

  @override
  Stream<DeviceOrientation> getDeviceOrientation() {
    return dataSource.getDeviceOrientation();
  }

  @override
  Future<LocationData> getCurrentLocation() async {
    return await dataSource.getCurrentLocation();
  }

  @override
  Future<bool> requestLocationPermission() async {
    return await dataSource.requestLocationPermission();
  }
}
