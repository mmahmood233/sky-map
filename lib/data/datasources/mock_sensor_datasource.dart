import 'dart:async';
import 'dart:math' as math;
import 'package:sky_map/data/datasources/sensor_datasource.dart';
import 'package:sky_map/domain/entities/device_orientation.dart';
import 'package:sky_map/domain/entities/location_data.dart';

class MockSensorDataSource implements SensorDataSource {
  final StreamController<DeviceOrientation> _orientationController = 
      StreamController<DeviceOrientation>.broadcast();
  
  Timer? _timer;
  double _azimuth = 0.0;
  double _pitch = 0.0;

  MockSensorDataSource() {
    _startMockSensorUpdates();
  }

  void _startMockSensorUpdates() {
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      _azimuth = (_azimuth + 1.0) % 360.0;
      _pitch = 30.0 * math.sin(_azimuth * math.pi / 180.0);
      
      _orientationController.add(DeviceOrientation(
        azimuth: _azimuth,
        pitch: _pitch,
        roll: 0.0,
        timestamp: DateTime.now(),
      ));
    });
  }

  Stream<DeviceOrientation> getDeviceOrientation() {
    return _orientationController.stream;
  }

  Future<LocationData> getCurrentLocation() async {
    return LocationData(
      latitude: 37.7749,
      longitude: -122.4194,
      altitude: 0.0,
      timestamp: DateTime.now(),
    );
  }

  Future<bool> requestLocationPermission() async {
    return true;
  }

  void dispose() {
    _timer?.cancel();
    _orientationController.close();
  }
}
