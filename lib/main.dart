import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sky_map/core/constants/app_config.dart';
import 'package:sky_map/data/datasources/celestial_local_datasource.dart';
import 'package:sky_map/data/datasources/sensor_datasource.dart';
import 'package:sky_map/data/datasources/mock_sensor_datasource.dart';
import 'package:sky_map/data/repositories/celestial_repository_impl.dart';
import 'package:sky_map/data/repositories/sensor_repository_impl.dart';
import 'package:sky_map/domain/repositories/celestial_repository.dart';
import 'package:sky_map/domain/repositories/sensor_repository.dart';
import 'package:sky_map/domain/usecases/get_celestial_objects.dart';
import 'package:sky_map/domain/usecases/get_constellations.dart';
import 'package:sky_map/domain/usecases/get_device_orientation.dart';
import 'package:sky_map/domain/usecases/get_location.dart';
import 'package:sky_map/presentation/bloc/sky_map_bloc.dart';
import 'package:sky_map/presentation/screens/sky_map_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);

  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const SkyMapApp());
}

class SkyMapApp extends StatelessWidget {
  const SkyMapApp({super.key});

  @override
  Widget build(BuildContext context) {
    final celestialDataSource = CelestialLocalDataSourceImpl();
    final sensorDataSource = AppConfig.useMockSensors 
        ? MockSensorDataSource() 
        : SensorDataSourceImpl();

    final CelestialRepository celestialRepository = CelestialRepositoryImpl(
      localDataSource: celestialDataSource,
    );

    final SensorRepository sensorRepository = SensorRepositoryImpl(
      dataSource: sensorDataSource,
    );

    return MaterialApp(
      title: 'Sky Map',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.black,
        useMaterial3: true,
      ),
      home: BlocProvider(
        create: (context) => SkyMapBloc(
          getCelestialObjects: GetCelestialObjects(celestialRepository),
          getConstellations: GetConstellations(celestialRepository),
          getDeviceOrientation: GetDeviceOrientation(sensorRepository),
          getLocation: GetLocation(sensorRepository),
          sensorRepository: sensorRepository,
        ),
        child: const SkyMapScreen(),
      ),
    );
  }
}
