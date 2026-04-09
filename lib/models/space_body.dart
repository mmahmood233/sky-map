class SpaceBody {
  final String name;
  final BodyCategory type;
  final double rightAsc;
  final double dec;
  final double magnitude;
  final String description;

  SpaceBody({
    required this.name,
    required this.type,
    required this.rightAsc,
    required this.dec,
    required this.magnitude,
    required this.description,
  });

  factory SpaceBody.fromJson(Map<String, dynamic> json) {
    return SpaceBody(
      name: json['name'],
      type: BodyCategory.values.firstWhere(
        (e) => e.toString() == 'BodyCategory.${json['type']}',
        orElse: () => BodyCategory.star,
      ),
      rightAsc: (json['rightAscension'] as num).toDouble(),
      dec: (json['declination'] as num).toDouble(),
      magnitude: (json['magnitude'] as num).toDouble(),
      description: json['description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type.toString().split('.').last,
      'rightAscension': rightAsc,
      'declination': dec,
      'magnitude': magnitude,
      'description': description,
    };
  }
}

enum BodyCategory {
  sun,
  moon,
  planet,
  star,
  constellation,
}
