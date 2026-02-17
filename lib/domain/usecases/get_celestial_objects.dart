import 'package:sky_map/domain/entities/celestial_object.dart';
import 'package:sky_map/domain/repositories/celestial_repository.dart';

class GetCelestialObjects {
  final CelestialRepository repository;

  GetCelestialObjects(this.repository);

  Future<List<CelestialObject>> call() async {
    return await repository.getCelestialObjects();
  }
}
