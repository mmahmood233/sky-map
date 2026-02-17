import 'package:sky_map/domain/entities/constellation.dart';

class ConstellationLineModel extends ConstellationLine {
  const ConstellationLineModel({
    required super.fromStarId,
    required super.toStarId,
  });

  factory ConstellationLineModel.fromJson(Map<String, dynamic> json) {
    return ConstellationLineModel(
      fromStarId: json['from'] as String,
      toStarId: json['to'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'from': fromStarId,
      'to': toStarId,
    };
  }
}

class ConstellationModel extends Constellation {
  const ConstellationModel({
    required super.id,
    required super.name,
    required super.description,
    required super.starIds,
    required super.lines,
  });

  factory ConstellationModel.fromJson(Map<String, dynamic> json) {
    return ConstellationModel(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String,
      starIds: (json['starIds'] as List<dynamic>).cast<String>(),
      lines: (json['lines'] as List<dynamic>)
          .map((line) => ConstellationLineModel.fromJson(line as Map<String, dynamic>))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'starIds': starIds,
      'lines': lines.map((line) => (line as ConstellationLineModel).toJson()).toList(),
    };
  }
}
