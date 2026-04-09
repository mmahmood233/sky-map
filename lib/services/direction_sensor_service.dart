import 'dart:async';
import 'package:flutter_compass/flutter_compass.dart';

class DirectionSensorService {

  final double dampFactor = 0.3;

  double _filteredHeading = 0.0;
  bool _firstSample = true;

  Stream<double>? readHeading() {
    return FlutterCompass.events?.map((event) {
      double rawHeading = event.heading ?? 0.0;

      if (_firstSample) {
        _filteredHeading = rawHeading;
        _firstSample = false;
        return _filteredHeading;
      }

      double diff = rawHeading - _filteredHeading;
      if (diff > 180) {
        diff -= 360;
      } else if (diff < -180) {
        diff += 360;
      }

      _filteredHeading = _filteredHeading + dampFactor * diff;

      if (_filteredHeading < 0) {
        _filteredHeading += 360;
      } else if (_filteredHeading >= 360) {
        _filteredHeading -= 360;
      }

      return _filteredHeading;
    });
  }

  Future<bool> checkAvailability() async {
    try {
      final hasCompass = await FlutterCompass.events?.first != null;
      return hasCompass;
    } catch (e) {
      return false;
    }
  }
}
