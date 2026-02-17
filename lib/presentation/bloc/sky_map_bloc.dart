import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sky_map/domain/usecases/get_celestial_objects.dart';
import 'package:sky_map/domain/usecases/get_constellations.dart';
import 'package:sky_map/domain/usecases/get_device_orientation.dart';
import 'package:sky_map/domain/usecases/get_location.dart';
import 'package:sky_map/domain/repositories/sensor_repository.dart';
import 'package:sky_map/presentation/bloc/sky_map_event.dart';
import 'package:sky_map/presentation/bloc/sky_map_state.dart';

class SkyMapBloc extends Bloc<SkyMapEvent, SkyMapState> {
  final GetCelestialObjects getCelestialObjects;
  final GetConstellations getConstellations;
  final GetDeviceOrientation getDeviceOrientation;
  final GetLocation getLocation;
  final SensorRepository sensorRepository;

  StreamSubscription? _orientationSubscription;

  SkyMapBloc({
    required this.getCelestialObjects,
    required this.getConstellations,
    required this.getDeviceOrientation,
    required this.getLocation,
    required this.sensorRepository,
  }) : super(const SkyMapState()) {
    on<LoadCelestialData>(_onLoadCelestialData);
    on<UpdateDeviceOrientation>(_onUpdateDeviceOrientation);
    on<UpdateLocation>(_onUpdateLocation);
    on<SelectCelestialObject>(_onSelectCelestialObject);
    on<RequestPermissions>(_onRequestPermissions);
  }

  Future<void> _onLoadCelestialData(
    LoadCelestialData event,
    Emitter<SkyMapState> emit,
  ) async {
    print('🚀 Loading celestial data...');
    emit(state.copyWith(status: SkyMapStatus.loading));

    try {
      print('📡 Fetching celestial objects...');
      final objects = await getCelestialObjects();
      print('✅ Got ${objects.length} celestial objects');
      
      print('🌟 Fetching constellations...');
      final constellations = await getConstellations();
      print('✅ Got ${constellations.length} constellations');

      emit(state.copyWith(
        status: SkyMapStatus.loaded,
        celestialObjects: objects,
        constellations: constellations,
      ));
      print('✅ State emitted as LOADED');

      print('📍 Starting orientation stream...');
      _orientationSubscription = getDeviceOrientation().listen(
        (orientation) {
          add(UpdateDeviceOrientation(orientation));
        },
      );

      print('🌍 Updating location...');
      add(const UpdateLocation());
    } catch (e) {
      print('❌ Error loading data: $e');
      emit(state.copyWith(
        status: SkyMapStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> _onUpdateDeviceOrientation(
    UpdateDeviceOrientation event,
    Emitter<SkyMapState> emit,
  ) async {
    emit(state.copyWith(deviceOrientation: event.orientation));
  }

  Future<void> _onUpdateLocation(
    UpdateLocation event,
    Emitter<SkyMapState> emit,
  ) async {
    try {
      final location = await getLocation();
      emit(state.copyWith(location: location));
    } catch (e) {
      emit(state.copyWith(
        errorMessage: 'Failed to get location: $e',
      ));
    }
  }

  Future<void> _onSelectCelestialObject(
    SelectCelestialObject event,
    Emitter<SkyMapState> emit,
  ) async {
    if (event.objectId == null) {
      emit(state.copyWith(clearSelection: true));
    } else {
      emit(state.copyWith(selectedObjectId: event.objectId));
    }
  }

  Future<void> _onRequestPermissions(
    RequestPermissions event,
    Emitter<SkyMapState> emit,
  ) async {
    try {
      final granted = await sensorRepository.requestLocationPermission();
      if (!granted) {
        emit(state.copyWith(
          status: SkyMapStatus.permissionDenied,
          errorMessage: 'Location permission is required',
        ));
      } else {
        add(const LoadCelestialData());
      }
    } catch (e) {
      print('Permission error: $e');
      add(const LoadCelestialData());
    }
  }

  @override
  Future<void> close() {
    _orientationSubscription?.cancel();
    return super.close();
  }
}
