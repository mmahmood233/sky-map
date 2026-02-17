import 'dart:math' as math;
import 'package:sky_map/domain/entities/celestial_object.dart';
import 'package:sky_map/domain/entities/location_data.dart';
import 'package:sky_map/domain/entities/sky_position.dart';

class AstronomicalCalculator {
  static double degreesToRadians(double degrees) {
    return degrees * math.pi / 180.0;
  }

  static double radiansToDegrees(double radians) {
    return radians * 180.0 / math.pi;
  }

  static double normalizeAngle(double angle) {
    double normalized = angle % 360.0;
    if (normalized < 0) normalized += 360.0;
    return normalized;
  }

  static DateTime getJulianDate(DateTime dateTime) {
    final int year = dateTime.year;
    final int month = dateTime.month;
    final int day = dateTime.day;
    final double hour = dateTime.hour + dateTime.minute / 60.0 + dateTime.second / 3600.0;

    int a = (14 - month) ~/ 12;
    int y = year + 4800 - a;
    int m = month + 12 * a - 3;

    double jdn = day + ((153 * m + 2) ~/ 5) + 365 * y + (y ~/ 4) - (y ~/ 100) + (y ~/ 400) - 32045;
    return dateTime.copyWith(
      year: 2000,
      month: 1,
      day: 1,
      hour: 0,
      minute: 0,
      second: 0,
      millisecond: 0,
      microsecond: 0,
    );
  }

  static double getLocalSiderealTime(DateTime dateTime, double longitude) {
    final double jd = getJulianDayNumber(dateTime);
    final double t = (jd - 2451545.0) / 36525.0;
    
    double gst = 280.46061837 + 360.98564736629 * (jd - 2451545.0) + 
                 0.000387933 * t * t - t * t * t / 38710000.0;
    
    gst = normalizeAngle(gst);
    
    final double lst = normalizeAngle(gst + longitude);
    return lst;
  }

  static double getJulianDayNumber(DateTime dateTime) {
    final int year = dateTime.year;
    final int month = dateTime.month;
    final int day = dateTime.day;
    final double hour = dateTime.hour + dateTime.minute / 60.0 + dateTime.second / 3600.0;

    int a = (14 - month) ~/ 12;
    int y = year + 4800 - a;
    int m = month + 12 * a - 3;

    double jdn = day + ((153 * m + 2) ~/ 5) + 365 * y + (y ~/ 4) - (y ~/ 100) + (y ~/ 400) - 32045;
    return jdn + (hour - 12.0) / 24.0;
  }

  static SkyPosition calculatePosition({
    required CelestialObject object,
    required LocationData location,
    required DateTime dateTime,
    required double deviceAzimuth,
    required double devicePitch,
    required double screenWidth,
    required double screenHeight,
  }) {
    final double lst = getLocalSiderealTime(dateTime, location.longitude);
    
    final double hourAngle = normalizeAngle(lst - object.rightAscension);
    
    final double latRad = degreesToRadians(location.latitude);
    final double decRad = degreesToRadians(object.declination);
    final double haRad = degreesToRadians(hourAngle);
    
    final double sinAlt = math.sin(latRad) * math.sin(decRad) + 
                         math.cos(latRad) * math.cos(decRad) * math.cos(haRad);
    final double altitude = radiansToDegrees(math.asin(sinAlt));
    
    final double cosAz = (math.sin(decRad) - math.sin(latRad) * sinAlt) / 
                        (math.cos(latRad) * math.cos(math.asin(sinAlt)));
    double azimuth = radiansToDegrees(math.acos(cosAz.clamp(-1.0, 1.0)));
    
    if (math.sin(haRad) > 0) {
      azimuth = 360.0 - azimuth;
    }
    
    final double relativeAzimuth = normalizeAngle(azimuth - deviceAzimuth);
    
    final double fov = 90.0;
    final double halfFov = fov / 2.0;
    
    bool isVisible = altitude > 0 && 
                     relativeAzimuth.abs() < halfFov && 
                     (altitude - devicePitch).abs() < halfFov;
    
    double x = screenWidth / 2.0;
    double y = screenHeight / 2.0;
    
    if (isVisible) {
      final double azimuthOffset = relativeAzimuth;
      final double altitudeOffset = altitude - devicePitch;
      
      x = screenWidth / 2.0 + (azimuthOffset / halfFov) * (screenWidth / 2.0);
      y = screenHeight / 2.0 - (altitudeOffset / halfFov) * (screenHeight / 2.0);
    }
    
    return SkyPosition(
      azimuth: azimuth,
      altitude: altitude,
      x: x,
      y: y,
      isVisible: isVisible,
    );
  }

  static Map<String, double> calculateSunPosition(DateTime dateTime, LocationData location) {
    final double jd = getJulianDayNumber(dateTime);
    final double n = jd - 2451545.0;
    final double l = normalizeAngle(280.460 + 0.9856474 * n);
    final double g = normalizeAngle(357.528 + 0.9856003 * n);
    final double gRad = degreesToRadians(g);
    
    final double lambda = normalizeAngle(l + 1.915 * math.sin(gRad) + 0.020 * math.sin(2 * gRad));
    final double epsilon = 23.439 - 0.0000004 * n;
    
    final double lambdaRad = degreesToRadians(lambda);
    final double epsilonRad = degreesToRadians(epsilon);
    
    final double ra = radiansToDegrees(
      math.atan2(math.cos(epsilonRad) * math.sin(lambdaRad), math.cos(lambdaRad))
    );
    final double dec = radiansToDegrees(
      math.asin(math.sin(epsilonRad) * math.sin(lambdaRad))
    );
    
    return {
      'rightAscension': normalizeAngle(ra),
      'declination': dec,
    };
  }

  static Map<String, double> calculateMoonPosition(DateTime dateTime, LocationData location) {
    final double jd = getJulianDayNumber(dateTime);
    final double t = (jd - 2451545.0) / 36525.0;
    
    final double l = normalizeAngle(218.316 + 13.176396 * (jd - 2451545.0));
    final double m = normalizeAngle(134.963 + 13.064993 * (jd - 2451545.0));
    final double f = normalizeAngle(93.272 + 13.229350 * (jd - 2451545.0));
    
    final double mRad = degreesToRadians(m);
    final double fRad = degreesToRadians(f);
    
    final double lambda = l + 6.289 * math.sin(mRad);
    final double beta = 5.128 * math.sin(fRad);
    
    final double lambdaRad = degreesToRadians(lambda);
    final double betaRad = degreesToRadians(beta);
    final double epsilon = 23.439 - 0.0000004 * (jd - 2451545.0);
    final double epsilonRad = degreesToRadians(epsilon);
    
    final double ra = radiansToDegrees(
      math.atan2(
        math.sin(lambdaRad) * math.cos(epsilonRad) - math.tan(betaRad) * math.sin(epsilonRad),
        math.cos(lambdaRad)
      )
    );
    final double dec = radiansToDegrees(
      math.asin(
        math.sin(betaRad) * math.cos(epsilonRad) + 
        math.cos(betaRad) * math.sin(epsilonRad) * math.sin(lambdaRad)
      )
    );
    
    return {
      'rightAscension': normalizeAngle(ra),
      'declination': dec,
    };
  }
}
