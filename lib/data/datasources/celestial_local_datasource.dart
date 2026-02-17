import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:sky_map/data/models/celestial_object_model.dart';
import 'package:sky_map/data/models/constellation_model.dart';

abstract class CelestialLocalDataSource {
  Future<List<CelestialObjectModel>> getCelestialObjects();
  Future<List<ConstellationModel>> getConstellations();
}

class CelestialLocalDataSourceImpl implements CelestialLocalDataSource {
  @override
  Future<List<CelestialObjectModel>> getCelestialObjects() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/celestial_objects.json');
      final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
      return jsonList
          .map((json) => CelestialObjectModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to load celestial objects: $e');
    }
  }

  @override
  Future<List<ConstellationModel>> getConstellations() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/data/constellations.json');
      final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
      return jsonList
          .map((json) => ConstellationModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to load constellations: $e');
    }
  }
}
