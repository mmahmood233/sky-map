import '../models/space_body.dart';

class SkyRendererService {

  List<ViewableBody> computeVisible({
    required double latitude,
    required double longitude,
    required double heading,
    required double pitch,
    required List<SpaceBody> allBodies,
  }) {
    List<ViewableBody> viewableBodies = [];

    double hFov = 90.0;
    double vFov = 90.0;

    for (var body in allBodies) {

      // Skip placeholder objects that have no real position assigned yet
      if (body.rightAsc == 0.0 && body.dec == 0.0) continue;

      double bodyAzimuth = body.rightAsc;
      double bodyAltitude = body.dec;

      double azimuthDelta = bodyAzimuth - heading;

      if (azimuthDelta > 180) azimuthDelta -= 360;
      if (azimuthDelta < -180) azimuthDelta += 360;

      double altitudeDelta = bodyAltitude - pitch;

      bool withinHFov = azimuthDelta.abs() <= hFov / 2;
      bool withinVFov = altitudeDelta.abs() <= vFov / 2;

      if (!withinHFov || !withinVFov) {
        continue;
      }

      double posX = azimuthDelta / (hFov / 2);
      double posY = -altitudeDelta / (vFov / 2);

      posX = posX.clamp(-0.95, 0.95);
      posY = posY.clamp(-0.95, 0.95);

      viewableBodies.add(ViewableBody(
        body: body,
        altitudeDeg: bodyAltitude,
        azimuthDeg: bodyAzimuth,
        posX: posX,
        posY: posY,
      ));
    }

    return viewableBodies;
  }
}

class ViewableBody {
  final SpaceBody body;
  final double altitudeDeg;
  final double azimuthDeg;
  final double posX;
  final double posY;

  ViewableBody({
    required this.body,
    required this.altitudeDeg,
    required this.azimuthDeg,
    required this.posX,
    required this.posY,
  });
}
