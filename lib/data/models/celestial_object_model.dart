import 'package:sky_map/domain/entities/celestial_object.dart';

class CelestialObjectModel extends CelestialObject {
  const CelestialObjectModel({
    required super.id,
    required super.name,
    required super.type,
    required super.description,
    required super.rightAscension,
    required super.declination,
    required super.magnitude,
    super.metadata,
  });

  factory CelestialObjectModel.fromJson(Map<String, dynamic> json) {
    return CelestialObjectModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type: _parseType(json['type'] as String),
      description: json['description'] as String,
      rightAscension: (json['rightAscension'] as num).toDouble(),
      declination: (json['declination'] as num).toDouble(),
      magnitude: (json['magnitude'] as num).toDouble(),
      metadata: json['metadata'] as Map<String, dynamic>? ?? {},
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'type': type.toString().split('.').last,
      'description': description,
      'rightAscension': rightAscension,
      'declination': declination,
      'magnitude': magnitude,
      'metadata': metadata,
    };
  }

  static CelestialType _parseType(String type) {
    switch (type.toLowerCase()) {
      case 'planet':
        return CelestialType.planet;
      case 'star':
        return CelestialType.star;
      case 'moon':
        return CelestialType.moon;
      case 'constellation':
        return CelestialType.constellation;
      default:
        return CelestialType.star;
    }
  }
}
