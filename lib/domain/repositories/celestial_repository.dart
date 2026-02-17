import 'package:sky_map/domain/entities/celestial_object.dart';
import 'package:sky_map/domain/entities/constellation.dart';

abstract class CelestialRepository {
  Future<List<CelestialObject>> getCelestialObjects();
  Future<List<Constellation>> getConstellations();
  Future<CelestialObject?> getCelestialObjectById(String id);
}
