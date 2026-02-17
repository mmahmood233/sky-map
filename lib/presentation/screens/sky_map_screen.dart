import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sky_map/core/utils/astronomical_calculator.dart';
import 'package:sky_map/domain/entities/celestial_object.dart';
import 'package:sky_map/domain/entities/sky_position.dart';
import 'package:sky_map/presentation/bloc/sky_map_bloc.dart';
import 'package:sky_map/presentation/bloc/sky_map_event.dart';
import 'package:sky_map/presentation/bloc/sky_map_state.dart';
import 'package:sky_map/presentation/widgets/object_detail_sheet.dart';
import 'package:sky_map/presentation/widgets/simple_sky_canvas.dart';

class SkyMapScreen extends StatefulWidget {
  const SkyMapScreen({Key? key}) : super(key: key);

  @override
  State<SkyMapScreen> createState() => _SkyMapScreenState();
}

class _SkyMapScreenState extends State<SkyMapScreen> {
  final Map<String, Offset> _objectPositions = {};

  @override
  void initState() {
    super.initState();
    // Skip permission request for mock sensors, load data directly
    context.read<SkyMapBloc>().add(const LoadCelestialData());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocConsumer<SkyMapBloc, SkyMapState>(
        listener: (context, state) {
          if (state.status == SkyMapStatus.error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage ?? 'An error occurred'),
                backgroundColor: Colors.red,
              ),
            );
          }
          if (state.status == SkyMapStatus.permissionDenied) {
            _showPermissionDialog(context);
          }
        },
        builder: (context, state) {
          if (state.status == SkyMapStatus.loading || state.status == SkyMapStatus.initial) {
            return const Center(
              child: CircularProgressIndicator(color: Colors.white),
            );
          }

          if (state.status == SkyMapStatus.permissionDenied) {
            return _buildPermissionDenied();
          }

          if (state.status == SkyMapStatus.error) {
            return _buildError(state.errorMessage);
          }

          return Stack(
            children: [
              GestureDetector(
                onTapUp: (details) => _handleTap(context, details, state),
                child: _buildSkyCanvas(state),
              ),
              _buildInfoOverlay(state),
              if (state.selectedObject != null)
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: ObjectDetailSheet(
                    object: state.selectedObject!,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSkyCanvas(SkyMapState state) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return CustomPaint(
          size: Size(constraints.maxWidth, constraints.maxHeight),
          painter: SimpleSkyCanvas(
            celestialObjects: state.celestialObjects,
            constellations: state.constellations,
            azimuth: state.deviceOrientation?.azimuth ?? 0.0,
            objectPositions: _objectPositions,
          ),
        );
      },
    );
  }

  Widget _buildInfoOverlay(SkyMapState state) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      left: 16,
      right: 16,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.7),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Sky Map',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            if (state.deviceOrientation != null)
              Text(
                'Azimuth: ${state.deviceOrientation!.azimuth.toStringAsFixed(1)}°',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            if (state.location != null)
              Text(
                'Lat: ${state.location!.latitude.toStringAsFixed(2)}°, Lon: ${state.location!.longitude.toStringAsFixed(2)}°',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            Text(
              'Objects: ${state.celestialObjects.length}',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermissionDenied() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.location_off, size: 64, color: Colors.white54),
            const SizedBox(height: 16),
            const Text(
              'Location Permission Required',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'This app needs location access to show you the accurate positions of celestial objects.',
              style: TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                context.read<SkyMapBloc>().add(const RequestPermissions());
              },
              child: const Text('Grant Permission'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError(String? message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              message ?? 'An error occurred',
              style: const TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                context.read<SkyMapBloc>().add(const LoadCelestialData());
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  void _handleTap(BuildContext context, TapUpDetails details, SkyMapState state) {
    const double tapRadius = 50.0;
    final tapPosition = details.localPosition;

    print('👆 Tap at: (${tapPosition.dx.toInt()}, ${tapPosition.dy.toInt()})');
    print('📍 ${_objectPositions.length} objects positioned');

    String? tappedObjectId;
    double minDistance = double.infinity;

    for (final entry in _objectPositions.entries) {
      final position = entry.value;
      final distance = (position - tapPosition).distance;
      
      if (distance < tapRadius && distance < minDistance) {
        minDistance = distance;
        tappedObjectId = entry.key;
        print('   ${entry.key}: ${distance.toInt()}px away ✓');
      }
    }

    if (tappedObjectId != null) {
      print('✅ Selected: $tappedObjectId');
      context.read<SkyMapBloc>().add(SelectCelestialObject(tappedObjectId));
    }
  }

  void _showPermissionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Required'),
        content: const Text(
          'Location permission is required to show accurate celestial positions. Please grant permission in settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  final List<CelestialObject> celestialObjects;
  final List<dynamic> constellations;
  final dynamic deviceOrientation;
  final dynamic location;
  final Map<String, SkyPosition> objectPositions;

  _SkyPainter({
    required this.celestialObjects,
    required this.constellations,
    required this.deviceOrientation,
    required this.location,
    required this.objectPositions,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (deviceOrientation == null || location == null) {
      print('⚠️ Painter: Missing orientation or location');
      return;
    }

    final paint = Paint()..style = PaintingStyle.fill;
    final linePaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;

    final dateTime = DateTime.now();

    objectPositions.clear();

    int visibleCount = 0;
    for (final object in celestialObjects) {
      final position = AstronomicalCalculator.calculatePosition(
        object: object,
        location: location,
        dateTime: dateTime,
        deviceAzimuth: deviceOrientation.azimuth,
        devicePitch: deviceOrientation.pitch,
        screenWidth: size.width,
        screenHeight: size.height,
      );

      objectPositions[object.id] = position;

      if (position.isVisible) {
        visibleCount++;
        _drawCelestialObject(canvas, object, position, paint);
      }
    }
    
    print('🎨 Painted $visibleCount/${celestialObjects.length} visible objects');

    for (final constellation in constellations) {
      for (final line in constellation.lines) {
        final fromPos = objectPositions[line.fromStarId];
        final toPos = objectPositions[line.toStarId];

        if (fromPos != null && toPos != null && fromPos.isVisible && toPos.isVisible) {
          canvas.drawLine(
            Offset(fromPos.x, fromPos.y),
            Offset(toPos.x, toPos.y),
            linePaint,
          );
        }
      }
    }
  }

  void _drawCelestialObject(Canvas canvas, CelestialObject object, SkyPosition position, Paint paint) {
    final radius = _getObjectRadius(object);
    final color = _getObjectColor(object);

    paint.color = color;
    canvas.drawCircle(Offset(position.x, position.y), radius, paint);

    if (object.type == CelestialType.planet || object.name == 'Sun' || object.name == 'Moon') {
      final textPainter = TextPainter(
        text: TextSpan(
          text: object.name,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(position.x - textPainter.width / 2, position.y + radius + 4),
      );
    }
  }

  double _getObjectRadius(CelestialObject object) {
    if (object.name == 'Sun') return 20.0;
    if (object.name == 'Moon') return 15.0;
    if (object.type == CelestialType.planet) return 8.0;
    return 3.0;
  }

  Color _getObjectColor(CelestialObject object) {
    if (object.name == 'Sun') return Colors.yellow;
    if (object.name == 'Moon') return Colors.grey.shade300;
    
    switch (object.type) {
      case CelestialType.planet:
        switch (object.name) {
          case 'Mercury': return Colors.grey;
          case 'Venus': return Colors.yellowAccent;
          case 'Mars': return Colors.red.shade300;
          case 'Jupiter': return Colors.orange.shade200;
          case 'Saturn': return Colors.amber.shade100;
          case 'Uranus': return Colors.cyan.shade200;
          case 'Neptune': return Colors.blue.shade300;
          default: return Colors.white;
        }
      case CelestialType.star:
        return Colors.white;
      default:
        return Colors.white70;
    }
  }

  @override
  bool shouldRepaint(covariant _SkyPainter oldDelegate) => true;
}
