import 'package:equatable/equatable.dart';

class ConstellationLine extends Equatable {
  final String fromStarId;
  final String toStarId;

  const ConstellationLine({
    required this.fromStarId,
    required this.toStarId,
  });

  @override
  List<Object?> get props => [fromStarId, toStarId];
}

class Constellation extends Equatable {
  final String id;
  final String name;
  final String description;
  final List<String> starIds;
  final List<ConstellationLine> lines;

  const Constellation({
    required this.id,
    required this.name,
    required this.description,
    required this.starIds,
    required this.lines,
  });

  @override
  List<Object?> get props => [id, name, description, starIds, lines];
}
