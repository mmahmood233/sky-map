import 'dart:async';
import 'package:sensors_plus/sensors_plus.dart';
import 'dart:math' as Math;
import 'package:flutter/material.dart';

class MotionSensorService {

  final double dampFactor = 0.5;

  double _filteredPitch = 0.0;
  double _filteredRoll = 0.0;
  bool _firstSample = true;

  Stream<RawSensorData> rawMotion() {
    return accelerometerEventStream().map((event) {
      return RawSensorData(
        x: event.x,
        y: event.y,
        z: event.z,
      );
    });
  }

  Stream<MotionAngles> motionAngles() {
    return accelerometerEventStream().map((event) {

      double pitch = Math.atan2(
        event.z,
        Math.sqrt(event.x * event.x + event.y * event.y),
      );
      pitch = (pitch * 180 / Math.pi).clamp(-80.0, 80.0);

      double roll = Math.atan2(
        event.x,
        Math.sqrt(event.y * event.y + event.z * event.z),
      );
      roll = (roll * 180 / Math.pi).clamp(-80.0, 80.0);

      if (_firstSample) {
        _filteredPitch = pitch;
        _filteredRoll = roll;
        _firstSample = false;
      } else {
        // Shortest-path smoothing — avoids teleporting when sign flips near ±90°
        double pitchDiff = pitch - _filteredPitch;
        if (pitchDiff > 90) pitchDiff -= 180;
        if (pitchDiff < -90) pitchDiff += 180;
        _filteredPitch = _filteredPitch + dampFactor * pitchDiff;

        double rollDiff = roll - _filteredRoll;
        if (rollDiff > 90) rollDiff -= 180;
        if (rollDiff < -90) rollDiff += 180;
        _filteredRoll = _filteredRoll + dampFactor * rollDiff;
      }

      debugPrint('📐 pitch=${_filteredPitch.toStringAsFixed(1)}, raw_z=${event.z.toStringAsFixed(1)}, raw_y=${event.y.toStringAsFixed(1)}');

      return MotionAngles(
        pitch: _filteredPitch,
        roll: _filteredRoll,
        rawX: event.x,
        rawY: event.y,
        rawZ: event.z,
      );
    });
  }
}

class RawSensorData {
  final double x;
  final double y;
  final double z;

  RawSensorData({
    required this.x,
    required this.y,
    required this.z,
  });
}

class MotionAngles {
  final double pitch;
  final double roll;
  final double rawX;
  final double rawY;
  final double rawZ;

  MotionAngles({
    required this.pitch,
    required this.roll,
    required this.rawX,
    required this.rawY,
    required this.rawZ,
  });
}
