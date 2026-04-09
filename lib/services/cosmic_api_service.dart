import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/space_body.dart';

class CosmicApiService {
  static String get _apiId => dotenv.env['ASTRONOMY_API_ID'] ?? '';
  static String get _apiKey => dotenv.env['ASTRONOMY_API_SECRET'] ?? '';

  static String get _authToken =>
      base64Encode(utf8.encode('$_apiId:$_apiKey'));

  static Future<List<SpaceBody>> loadPositions({
    required double latitude,
    required double longitude,
    double elevation = 0,
  }) async {
    final now = DateTime.now();
    final dateStr = '${now.year}-'
        '${now.month.toString().padLeft(2, '0')}-'
        '${now.day.toString().padLeft(2, '0')}';
    final timeStr = '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}';

    final url = 'https://api.astronomyapi.com/api/v2/bodies/positions'
        '?latitude=$latitude'
        '&longitude=$longitude'
        '&elevation=${elevation.toInt()}'
        '&from_date=$dateStr'
        '&to_date=$dateStr'
        '&time=$timeStr';

    debugPrint('🔭 API URL: $url');

    final uri = Uri.parse(url);

    final response = await http.get(uri, headers: {
      'Authorization': 'Basic $_authToken',
    });

    debugPrint('API Response status: ${response.statusCode}');

    if (response.statusCode != 200) {
      debugPrint('API Response body: ${response.body}');
      throw Exception(
          'Astronomy API error: ${response.statusCode} ${response.body}');
    }

    final data = json.decode(response.body);
    final rows = data['data']['table']['rows'] as List;

    debugPrint('Got ${rows.length} bodies from API');

    List<SpaceBody> bodies = [];

    for (var row in rows) {
      final cell = row['cells'][0];
      final position = cell['position'];
      final horizontal = position['horizontal'];
      final extraInfo = cell['extraInfo'];

      final double altitude =
          double.parse(horizontal['altitude']['degrees']);
      final double azimuth =
          double.parse(horizontal['azimuth']['degrees']);
      final double magnitude =
          (extraInfo['magnitude'] as num?)?.toDouble() ?? 0.0;

      if (cell['id'] == 'earth') continue;

      debugPrint(
          '  🪐 ${cell['name']}: alt=${altitude.toStringAsFixed(1)}°, az=${azimuth.toStringAsFixed(1)}°');

      bodies.add(SpaceBody(
        name: cell['name'],
        type: _parseBodyType(cell['id']),
        rightAsc: azimuth,
        dec: altitude,
        magnitude: magnitude,
        description: _makeDescription(cell),
      ));
    }

    debugPrint('Returning ${bodies.length} bodies');
    return bodies;
  }

  static BodyCategory _parseBodyType(String id) {
    switch (id) {
      case 'sun':
        return BodyCategory.sun;
      case 'moon':
        return BodyCategory.moon;
      case 'mercury':
      case 'venus':
      case 'mars':
      case 'jupiter':
      case 'saturn':
      case 'uranus':
      case 'neptune':
      case 'pluto':
        return BodyCategory.planet;
      default:
        return BodyCategory.star;
    }
  }

  static String _makeDescription(Map<String, dynamic> cell) {
    final dist = cell['distance']['fromEarth'];
    final constellation = cell['position']['constellation']['name'];
    final auDist = dist['au'];
    final kmDist = double.parse(dist['km']).toStringAsFixed(0);

    String desc = '${cell['name']} in $constellation.\n'
        'Distance: $auDist AU ($kmDist km).';

    final phase = cell['extraInfo']['phase'];
    if (phase != null) {
      desc += '\nPhase: ${phase['string']}'
          ' (${(double.parse(phase['fraction']) * 100).toStringAsFixed(1)}% illuminated).';
    }

    final elongation = cell['extraInfo']['elongation'];
    if (elongation != null && elongation != 0) {
      desc += '\nElongation: ${(elongation as num).toStringAsFixed(1)}°.';
    }

    return desc;
  }
}
