import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:sky_map/core/utils/astronomical_calculator.dart';
import 'package:sky_map/domain/entities/celestial_object.dart';
import 'package:sky_map/domain/entities/constellation.dart';
import 'package:sky_map/domain/entities/device_orientation.dart';
import 'package:sky_map/domain/entities/location_data.dart';
import 'package:sky_map/domain/entities/sky_position.dart';

class SkyCanvas extends StatelessWidget {
  final List<CelestialObject> celestialObjects;
  final List<Constellation> constellations;
  final DeviceOrientation? deviceOrientation;
  final LocationData? location;
  final Function(String?) onObjectTap;

  const SkyCanvas({
    Key? key,
    required this.celestialObjects,
    required this.constellations,
    required this.deviceOrientation,
    required this.location,
    required this.onObjectTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return CustomPaint(
          size: Size(constraints.maxWidth, constraints.maxHeight),
          painter: SkyPainter(
            celestialObjects: celestialObjects,
            constellations: constellations,
            deviceOrientation: deviceOrientation,
            location: location,
            onObjectTap: onObjectTap,
          ),
        );
      },
    );
  }
}

class SkyPainter extends CustomPainter {
  final List<CelestialObject> celestialObjects;
  final List<Constellation> constellations;
  final DeviceOrientation? deviceOrientation;
  final LocationData? location;
  final Function(String?) onObjectTap;

  final Map<String, SkyPosition> _objectPositions = {};

  SkyPainter({
    required this.celestialObjects,
    required this.constellations,
    required this.deviceOrientation,
    required this.location,
    required this.onObjectTap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (deviceOrientation == null || location == null) return;

    final paint = Paint()..style = PaintingStyle.fill;
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final dateTime = DateTime.now();

    _objectPositions.clear();

    for (final constellation in constellations) {
      _drawConstellation(
        canvas,
        size,
        constellation,
        linePaint,
        dateTime,
      );
    }

    for (final object in celestialObjects) {
      final position = AstronomicalCalculator.calculatePosition(
        object: object,
        location: location!,
        dateTime: dateTime,
        deviceAzimuth: deviceOrientation!.azimuth,
        devicePitch: deviceOrientation!.pitch,
        screenWidth: size.width,
        screenHeight: size.height,
      );

      _objectPositions[object.id] = position;

      if (position.isVisible) {
        _drawCelestialObject(canvas, object, position, paint);
      }
    }
  }

  void _drawConstellation(
    Canvas canvas,
    Size size,
    Constellation constellation,
    Paint linePaint,
    DateTime dateTime,
  ) {
    for (final line in constellation.lines) {
      final fromPos = _objectPositions[line.fromStarId];
      final toPos = _objectPositions[line.toStarId];

      if (fromPos != null && toPos != null && fromPos.isVisible && toPos.isVisible) {
        canvas.drawLine(
          Offset(fromPos.x, fromPos.y),
          Offset(toPos.x, toPos.y),
          linePaint,
        );
      }
    }
  }

  void _drawCelestialObject(
    Canvas canvas,
    CelestialObject object,
    SkyPosition position,
    Paint paint,
  ) {
    double radius = _getObjectRadius(object);
    Color color = _getObjectColor(object);

    paint.color = color;
    canvas.drawCircle(
      Offset(position.x, position.y),
      radius,
      paint,
    );

    if (object.type == CelestialType.planet || 
        object.type == CelestialType.star ||
        object.name == 'Sun' || 
        object.name == 'Moon') {
      final textPainter = TextPainter(
        text: TextSpan(
          text: object.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(position.x - textPainter.width / 2, position.y + radius + 4),
      );
    }
  }

  double _getObjectRadius(CelestialObject object) {
    if (object.name == 'Sun') return 20.0;
    if (object.name == 'Moon') return 15.0;
    if (object.type == CelestialType.planet) {
      return 8.0 - (object.magnitude * 0.5).clamp(3.0, 8.0);
    }
    if (object.type == CelestialType.star) {
      return math.max(2.0, 6.0 - object.magnitude);
    }
    return 3.0;
  }

  Color _getObjectColor(CelestialObject object) {
    if (object.name == 'Sun') return Colors.yellow;
    if (object.name == 'Moon') return Colors.grey.shade300;
    
    switch (object.type) {
      case CelestialType.planet:
        switch (object.name) {
          case 'Mercury':
            return Colors.grey;
          case 'Venus':
            return Colors.yellowAccent;
          case 'Mars':
            return Colors.red.shade300;
          case 'Jupiter':
            return Colors.orange.shade200;
          case 'Saturn':
            return Colors.amber.shade100;
          case 'Uranus':
            return Colors.cyan.shade200;
          case 'Neptune':
            return Colors.blue.shade300;
          default:
            return Colors.white;
        }
      case CelestialType.star:
        return Colors.white;
      default:
        return Colors.white70;
    }
  }

  @override
  bool shouldRepaint(covariant SkyPainter oldDelegate) {
    return oldDelegate.deviceOrientation != deviceOrientation ||
        oldDelegate.location != location ||
        oldDelegate.celestialObjects != celestialObjects;
  }
}
