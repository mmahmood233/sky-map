import 'package:equatable/equatable.dart';

enum CelestialType {
  planet,
  star,
  moon,
  constellation,
}

class CelestialObject extends Equatable {
  final String id;
  final String name;
  final CelestialType type;
  final String description;
  final double rightAscension;
  final double declination;
  final double magnitude;
  final Map<String, dynamic> metadata;

  const CelestialObject({
    required this.id,
    required this.name,
    required this.type,
    required this.description,
    required this.rightAscension,
    required this.declination,
    required this.magnitude,
    this.metadata = const {},
  });

  @override
  List<Object?> get props => [
        id,
        name,
        type,
        description,
        rightAscension,
        declination,
        magnitude,
        metadata,
      ];
}
