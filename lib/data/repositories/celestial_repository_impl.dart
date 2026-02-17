import 'package:sky_map/data/datasources/celestial_local_datasource.dart';
import 'package:sky_map/domain/entities/celestial_object.dart';
import 'package:sky_map/domain/entities/constellation.dart';
import 'package:sky_map/domain/repositories/celestial_repository.dart';

class CelestialRepositoryImpl implements CelestialRepository {
  final CelestialLocalDataSource localDataSource;

  CelestialRepositoryImpl({required this.localDataSource});

  @override
  Future<List<CelestialObject>> getCelestialObjects() async {
    return await localDataSource.getCelestialObjects();
  }

  @override
  Future<List<Constellation>> getConstellations() async {
    return await localDataSource.getConstellations();
  }

  @override
  Future<CelestialObject?> getCelestialObjectById(String id) async {
    final objects = await localDataSource.getCelestialObjects();
    try {
      return objects.firstWhere((obj) => obj.id == id);
    } catch (e) {
      return null;
    }
  }
}
