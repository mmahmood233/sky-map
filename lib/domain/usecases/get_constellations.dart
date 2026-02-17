import 'package:sky_map/domain/entities/constellation.dart';
import 'package:sky_map/domain/repositories/celestial_repository.dart';

class GetConstellations {
  final CelestialRepository repository;

  GetConstellations(this.repository);

  Future<List<Constellation>> call() async {
    return await repository.getConstellations();
  }
}
