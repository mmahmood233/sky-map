import 'package:flutter/material.dart';
import 'package:sky_map/domain/entities/celestial_object.dart';
import 'package:sky_map/domain/entities/constellation.dart';
import 'dart:math' as math;

class SimpleSkyCanvas extends CustomPainter {
  final List<CelestialObject> celestialObjects;
  final List<Constellation> constellations;
  final double azimuth;
  final Map<String, Offset> objectPositions;

  SimpleSkyCanvas({
    required this.celestialObjects,
    required this.constellations,
    required this.azimuth,
    required this.objectPositions,
  });

  @override
  void paint(Canvas canvas, Size size) {
    objectPositions.clear();

    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final radius = math.min(size.width, size.height) * 0.4;

    int objectIndex = 0;
    for (final object in celestialObjects) {
      final angle = (azimuth + (objectIndex * 24)) * math.pi / 180;
      final distance = radius * (0.5 + (objectIndex % 3) * 0.25);
      
      final x = centerX + distance * math.cos(angle);
      final y = centerY + distance * math.sin(angle);

      objectPositions[object.id] = Offset(x, y);

      _drawObject(canvas, object, x, y);
      objectIndex++;
    }

    for (final constellation in constellations) {
      _drawConstellation(canvas, constellation);
    }
  }

  void _drawObject(Canvas canvas, CelestialObject object, double x, double y) {
    final paint = Paint()..style = PaintingStyle.fill;
    
    double radius = 3.0;
    Color color = Colors.white;

    if (object.name == 'Sun') {
      radius = 20.0;
      color = Colors.yellow;
    } else if (object.name == 'Moon') {
      radius = 15.0;
      color = Colors.grey.shade300;
    } else if (object.type == CelestialType.planet) {
      radius = 8.0;
      switch (object.name) {
        case 'Mercury':
          color = Colors.grey;
          break;
        case 'Venus':
          color = Colors.yellowAccent;
          break;
        case 'Mars':
          color = Colors.red;
          break;
        case 'Jupiter':
          color = Colors.orange.shade300;
          break;
        case 'Saturn':
          color = Colors.amber.shade200;
          break;
        case 'Uranus':
          color = Colors.cyan;
          break;
        case 'Neptune':
          color = Colors.blue;
          break;
      }
    }

    paint.color = color;
    canvas.drawCircle(Offset(x, y), radius, paint);

    if (object.type == CelestialType.planet || object.name == 'Sun' || object.name == 'Moon') {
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
        Offset(x - textPainter.width / 2, y + radius + 4),
      );
    }
  }

  void _drawConstellation(Canvas canvas, Constellation constellation) {
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    for (final line in constellation.lines) {
      final fromPos = objectPositions[line.fromStarId];
      final toPos = objectPositions[line.toStarId];

      if (fromPos != null && toPos != null) {
        canvas.drawLine(fromPos, toPos, linePaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant SimpleSkyCanvas oldDelegate) {
    return azimuth != oldDelegate.azimuth ||
        celestialObjects != oldDelegate.celestialObjects;
  }
}
