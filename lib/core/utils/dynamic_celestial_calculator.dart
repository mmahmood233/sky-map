import 'package:sky_map/core/utils/astronomical_calculator.dart';
import 'package:sky_map/domain/entities/celestial_object.dart';
import 'package:sky_map/domain/entities/location_data.dart';

class DynamicCelestialCalculator {
  static CelestialObject calculateSun(DateTime dateTime, LocationData location) {
    final sunPos = AstronomicalCalculator.calculateSunPosition(dateTime, location);
    
    return CelestialObject(
      id: 'sun',
      name: 'Sun',
      type: CelestialType.star,
      description: 'The Sun is the star at the center of the Solar System. It is a nearly perfect sphere of hot plasma, with internal convective motion that generates a magnetic field. Mass: 1.989 × 10^30 kg. Temperature: 5,778 K.',
      rightAscension: sunPos['rightAscension']!,
      declination: sunPos['declination']!,
      magnitude: -26.74,
      metadata: const {
        'mass': '1.989 × 10^30 kg',
        'radius': '696,340 km',
        'temperature': '5,778 K',
        'age': '4.6 billion years',
      },
    );
  }

  static CelestialObject calculateMoon(DateTime dateTime, LocationData location) {
    final moonPos = AstronomicalCalculator.calculateMoonPosition(dateTime, location);
    
    return CelestialObject(
      id: 'moon',
      name: 'Moon',
      type: CelestialType.moon,
      description: 'The Moon is Earth\'s only natural satellite. It is the fifth largest satellite in the Solar System. Mass: 7.342 × 10^22 kg. Distance from Earth: 384,400 km.',
      rightAscension: moonPos['rightAscension']!,
      declination: moonPos['declination']!,
      magnitude: -12.74,
      metadata: const {
        'mass': '7.342 × 10^22 kg',
        'radius': '1,737.4 km',
        'orbitalPeriod': '27.3 days',
        'distanceFromEarth': '384,400 km',
      },
    );
  }
}
