import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import 'dart:async';
import '../services/direction_sensor_service.dart';
import '../services/sky_renderer_service.dart';
import '../services/motion_sensor_service.dart';
import '../services/cosmic_api_service.dart';
import '../models/space_body.dart';

class SkyMapProvider extends ChangeNotifier {
  final DirectionSensorService _directionSensor = DirectionSensorService();
  final MotionSensorService _motionSensor = MotionSensorService();
  final SkyRendererService _skyRenderer = SkyRendererService();

  double _azimuth = 0.0;
  double _tilt = 0.0;
  double _lean = 0.0;

  Position? _coords;

  List<SpaceBody> _allBodies = [];
  DateTime _lastApiSync = DateTime.fromMillisecondsSinceEpoch(0);
  static const Duration _syncInterval = Duration(minutes: 5);
  bool _syncing = false;

  List<ViewableBody> _viewableBodies = [];

  int _frameRate = 0;
  int _frames = 0;
  DateTime _lastFrameCheck = DateTime.now();

  StreamSubscription<double>? _directionSub;
  StreamSubscription<MotionAngles>? _motionSub;
  Timer? _renderTimer;

  double get azimuth => _azimuth;
  double get tilt => _tilt;
  double get lean => _lean;
  Position? get coords => _coords;
  List<ViewableBody> get viewableBodies => _viewableBodies;
  int get frameRate => _frameRate;
  bool get hasCoords => _coords != null;

  void initSensors() {
    // Just store values — viewport recompute happens in the render loop
    _directionSub = _directionSensor.readHeading()?.listen((newHeading) {
      _azimuth = newHeading;
    });

    _motionSub = _motionSensor.motionAngles().listen((data) {
      _tilt = data.pitch;
      _lean = data.roll;
    });
  }

  void storeCoords(Position position) {
    _coords = position;
    debugPrint('Position set: ${position.latitude}, ${position.longitude}');
    notifyListeners();
  }

  Future<List<SpaceBody>> _loadLocalData() async {
    try {
      final String jsonStr =
          await rootBundle.loadString('assets/data/celestial_objects.json');
      final List<dynamic> jsonList = json.decode(jsonStr);
      final bodies = jsonList.map((obj) => SpaceBody.fromJson(obj)).toList();

      final String constellationStr =
          await rootBundle.loadString('assets/data/constellations.json');
      final List<dynamic> constellationList = json.decode(constellationStr);
      final constellations =
          constellationList.map((obj) => SpaceBody.fromJson(obj)).toList();

      return [...bodies, ...constellations];
    } catch (e) {
      debugPrint('Error loading local data: $e');
      return [];
    }
  }

  Future<void> syncBodies() async {
    if (_coords == null) {
      debugPrint('syncBodies: coords is null!');
      return;
    }

    debugPrint('Syncing celestial bodies...');

    final localBodies = await _loadLocalData();
    final starsAndConstellations = localBodies.where(
      (b) =>
          b.type == BodyCategory.star ||
          b.type == BodyCategory.constellation,
    ).toList();
    debugPrint('Loaded ${starsAndConstellations.length} stars/constellations from local data');

    List<SpaceBody> apiBodies = [];
    try {
      apiBodies = await CosmicApiService.loadPositions(
        latitude: _coords!.latitude,
        longitude: _coords!.longitude,
      );
      _lastApiSync = DateTime.now();
      debugPrint('Fetched ${apiBodies.length} bodies from API');
    } catch (e) {
      debugPrint('Cosmic API error: $e');
    }

    _allBodies = [...apiBodies, ...starsAndConstellations];
    debugPrint('Total bodies: ${_allBodies.length}');

    notifyListeners();
  }

  void startRenderLoop() {
    _renderTimer = Timer.periodic(const Duration(milliseconds: 33), (timer) {
      _recomputeViewport();   // always sync — no awaiting
      _trackFrameRate();
    });

    // API refresh runs on its own separate timer, never blocking the render loop
    Timer.periodic(_syncInterval, (_) => _refreshApiInBackground());
  }

  // Pure sync — just reads current heading/tilt and filters bodies
  void _recomputeViewport() {
    if (_coords == null) return;

    _viewableBodies = _skyRenderer.computeVisible(
      latitude: _coords!.latitude,
      longitude: _coords!.longitude,
      heading: _azimuth,
      pitch: _tilt,
      allBodies: _allBodies,
    );

    notifyListeners();
  }

  // Runs independently, never blocks _recomputeViewport
  Future<void> _refreshApiInBackground() async {
    if (_syncing || _coords == null) return;
    _syncing = true;
    try {
      final freshBodies = await CosmicApiService.loadPositions(
        latitude: _coords!.latitude,
        longitude: _coords!.longitude,
      );
      final kept = _allBodies.where(
        (b) => b.type == BodyCategory.star || b.type == BodyCategory.constellation,
      ).toList();
      _allBodies = [...freshBodies, ...kept];
      _lastApiSync = DateTime.now();
      debugPrint('API refreshed, total: ${_allBodies.length}');
    } catch (e) {
      debugPrint('API refresh error (using cached data): $e');
    } finally {
      _syncing = false;
    }
  }

  void _trackFrameRate() {
    _frames++;
    DateTime now = DateTime.now();
    Duration diff = now.difference(_lastFrameCheck);

    if (diff.inMilliseconds >= 1000) {
      _frameRate = _frames;
      _frames = 0;
      _lastFrameCheck = now;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _directionSub?.cancel();
    _motionSub?.cancel();
    _renderTimer?.cancel();
    super.dispose();
  }
}
