import 'package:flutter/material.dart';
import '../services/sky_renderer_service.dart';
import '../models/space_body.dart';

class SkyMapPainter extends CustomPainter {
  final List<ViewableBody> viewableBodies;
  final List<BodyHitbox> hitRegions = [];

  SkyMapPainter({required this.viewableBodies});

  @override
  void paint(Canvas canvas, Size size) {
    hitRegions.clear();

    // Black background
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = Colors.black,
    );

    double centerX = size.width / 2;
    double centerY = size.height / 2;

    for (var vb in viewableBodies) {
      double x = centerX + (vb.posX * centerX);
      double y = centerY + (vb.posY * centerY);

      double baseSize = 8.0;
      double objSize = baseSize - (vb.body.magnitude * 0.5);
      objSize = objSize.clamp(3.0, 20.0);

      Color color = _bodyColor(vb.body.type);

      // Draw the object
      canvas.drawCircle(
        Offset(x, y),
        objSize,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill,
      );

      // Subtle glow for bright objects only
      if (vb.body.magnitude < 1.0) {
        canvas.drawCircle(
          Offset(x, y),
          objSize + 4,
          Paint()
            ..color = color.withOpacity(0.3)
            ..style = PaintingStyle.fill,
        );
      }

      // Label below the object
      _paintLabel(canvas, vb.body.name, x, y + objSize + 12, color);

      // Hitbox for tap detection
      hitRegions.add(BodyHitbox(
        body: vb.body,
        center: Offset(x, y),
        radius: objSize + 20,
      ));
    }

    _paintReticle(canvas, centerX, centerY);
  }

  Color _bodyColor(BodyCategory type) {
    switch (type) {
      case BodyCategory.sun:
        return Colors.yellow;
      case BodyCategory.moon:
        return Colors.white;
      case BodyCategory.planet:
        return Colors.orange.shade300;
      case BodyCategory.star:
        return Colors.white;
      case BodyCategory.constellation:
        return Colors.blue.shade300;
    }
  }

  void _paintLabel(Canvas canvas, String text, double x, double y, Color color) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          shadows: const [
            Shadow(
              color: Colors.black,
              offset: Offset(1, 1),
              blurRadius: 2,
            ),
          ],
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(x - textPainter.width / 2, y),
    );
  }

  void _paintReticle(Canvas canvas, double centerX, double centerY) {
    Paint paint = Paint()
      ..color = Colors.red.withOpacity(0.5)
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(centerX - 20, centerY),
      Offset(centerX + 20, centerY),
      paint,
    );

    canvas.drawLine(
      Offset(centerX, centerY - 20),
      Offset(centerX, centerY + 20),
      paint,
    );

    canvas.drawCircle(
      Offset(centerX, centerY),
      3,
      Paint()
        ..color = Colors.red.withOpacity(0.3)
        ..style = PaintingStyle.fill,
    );
  }

  SpaceBody? checkBodyAtPoint(Offset tapPosition) {
    for (var hitbox in hitRegions) {
      double distance = (tapPosition - hitbox.center).distance;
      if (distance <= hitbox.radius) {
        return hitbox.body;
      }
    }
    return null;
  }

  @override
  bool shouldRepaint(SkyMapPainter oldDelegate) => true;
}

class BodyHitbox {
  final SpaceBody body;
  final Offset center;
  final double radius;

  BodyHitbox({
    required this.body,
    required this.center,
    required this.radius,
  });
}
