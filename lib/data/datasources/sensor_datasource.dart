import 'dart:async';
import 'dart:math' as math;
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:sky_map/domain/entities/device_orientation.dart';
import 'package:sky_map/domain/entities/location_data.dart';

abstract class SensorDataSource {
  Stream<DeviceOrientation> getDeviceOrientation();
  Future<LocationData> getCurrentLocation();
  Future<bool> requestLocationPermission();
}

class SensorDataSourceImpl implements SensorDataSource {
  final StreamController<DeviceOrientation> _orientationController = StreamController<DeviceOrientation>.broadcast();
  
  double _azimuth = 0.0;
  double _pitch = 0.0;
  double _roll = 0.0;
  
  final List<double> _gravity = [0.0, 0.0, 0.0];
  final List<double> _geomagnetic = [0.0, 0.0, 0.0];
  
  SensorDataSourceImpl() {
    _initSensors();
  }

  void _initSensors() {
    accelerometerEventStream().listen((AccelerometerEvent event) {
      const double alpha = 0.8;
      _gravity[0] = alpha * _gravity[0] + (1 - alpha) * event.x;
      _gravity[1] = alpha * _gravity[1] + (1 - alpha) * event.y;
      _gravity[2] = alpha * _gravity[2] + (1 - alpha) * event.z;
      _calculateOrientation();
    });

    magnetometerEventStream().listen((MagnetometerEvent event) {
      _geomagnetic[0] = event.x;
      _geomagnetic[1] = event.y;
      _geomagnetic[2] = event.z;
      _calculateOrientation();
    });
  }

  void _calculateOrientation() {
    final List<double> R = List.filled(9, 0.0);
    final List<double> I = List.filled(9, 0.0);
    
    if (_getRotationMatrix(R, I, _gravity, _geomagnetic)) {
      final List<double> orientation = List.filled(3, 0.0);
      _getOrientation(R, orientation);
      
      _azimuth = orientation[0] * (180 / math.pi);
      _pitch = orientation[1] * (180 / math.pi);
      _roll = orientation[2] * (180 / math.pi);
      
      if (_azimuth < 0) {
        _azimuth += 360;
      }
      
      _orientationController.add(DeviceOrientation(
        azimuth: _azimuth,
        pitch: _pitch,
        roll: _roll,
        timestamp: DateTime.now(),
      ));
    }
  }

  bool _getRotationMatrix(List<double> R, List<double> I, List<double> gravity, List<double> geomagnetic) {
    final double Ax = gravity[0];
    final double Ay = gravity[1];
    final double Az = gravity[2];
    
    final double normsqA = (Ax * Ax + Ay * Ay + Az * Az);
    final double g = math.sqrt(normsqA);
    final double freeFallGravitySquared = 0.01 * 9.81 * 9.81;
    
    if (normsqA < freeFallGravitySquared) {
      return false;
    }
    
    final double Ex = geomagnetic[0];
    final double Ey = geomagnetic[1];
    final double Ez = geomagnetic[2];
    
    double Hx = Ey * Az - Ez * Ay;
    double Hy = Ez * Ax - Ex * Az;
    double Hz = Ex * Ay - Ey * Ax;
    final double normH = math.sqrt(Hx * Hx + Hy * Hy + Hz * Hz);
    
    if (normH < 0.1) {
      return false;
    }
    
    final double invH = 1.0 / normH;
    Hx *= invH;
    Hy *= invH;
    Hz *= invH;
    
    final double invA = 1.0 / g;
    final double Mx = Ay * Hz - Az * Hy;
    final double My = Az * Hx - Ax * Hz;
    final double Mz = Ax * Hy - Ay * Hx;
    
    R[0] = Hx;     R[1] = Hy;     R[2] = Hz;
    R[3] = Mx;     R[4] = My;     R[5] = Mz;
    R[6] = Ax * invA; R[7] = Ay * invA; R[8] = Az * invA;
    
    return true;
  }

  void _getOrientation(List<double> R, List<double> values) {
    values[0] = math.atan2(R[1], R[4]);
    values[1] = math.asin(-R[7]);
    values[2] = math.atan2(-R[6], R[8]);
  }

  @override
  Stream<DeviceOrientation> getDeviceOrientation() {
    return _orientationController.stream;
  }

  @override
  Future<LocationData> getCurrentLocation() async {
    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    
    return LocationData(
      latitude: position.latitude,
      longitude: position.longitude,
      altitude: position.altitude,
      timestamp: DateTime.now(),
    );
  }

  @override
  Future<bool> requestLocationPermission() async {
    LocationPermission permission = await Geolocator.checkPermission();
    
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }
    
    if (permission == LocationPermission.deniedForever) {
      return false;
    }
    
    return true;
  }

  void dispose() {
    _orientationController.close();
  }
}
