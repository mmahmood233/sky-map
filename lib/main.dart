import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'providers/skymap_provider.dart';
import 'services/coordinates_service.dart';
import 'screens/skymap_view_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(SkyMapApp());
}

class SkyMapApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => SkyMapProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Sky Map',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: InitScreen(),
      ),
    );
  }
}

class InitScreen extends StatefulWidget {
  @override
  _InitScreenState createState() => _InitScreenState();
}

class _InitScreenState extends State<InitScreen> {
  final CoordinatesService _coordinatesService = CoordinatesService();
  String status = 'Initializing...';

  @override
  void initState() {
    super.initState();
    _runStartupSequence();
  }

  Future<void> _runStartupSequence() async {
    setState(() => status = 'Starting sensors...');
    try {
      Provider.of<SkyMapProvider>(context, listen: false).initSensors();
      await Future.delayed(Duration(milliseconds: 500));
    } catch (e) {
      setState(() => status = 'Failed to start sensors: $e');
      return;
    }

    setState(() => status = 'Requesting location permission...');
    try {
      bool hasPermission = await _coordinatesService.askForPermission().timeout(
        Duration(seconds: 15),
        onTimeout: () {
          print('Location permission request timed out');
          return false;
        },
      );

      if (!hasPermission) {
        setState(
          () => status = 'Location permission denied. Please enable in settings.',
        );
        return;
      }
    } catch (e) {
      setState(() => status = 'Location permission error: $e');
      return;
    }

    setState(() => status = 'Getting GPS location...');
    try {
      Position? position = await _coordinatesService.fetchLocation().timeout(
        Duration(seconds: 15),
        onTimeout: () {
          print('Location request timed out');
          return null;
        },
      );

      if (position == null) {
        setState(() => status = 'Failed to get location. Please enable GPS.');
        return;
      }

      Provider.of<SkyMapProvider>(context, listen: false).storeCoords(position);
    } catch (e) {
      setState(() => status = 'Location error: $e');
      return;
    }

    setState(() => status = 'Fetching celestial data...');
    try {
      await Provider.of<SkyMapProvider>(context, listen: false)
          .syncBodies()
          .timeout(Duration(seconds: 30));
    } catch (e) {
      setState(() => status = 'Failed to fetch celestial data: $e');
      return;
    }

    await Future.delayed(Duration(milliseconds: 500));
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => SkyMapViewScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.nightlight_round, size: 80, color: Colors.white),
            SizedBox(height: 30),
            Text(
              'Sky Map',
              style: TextStyle(
                color: Colors.white,
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 50),
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 20),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                status,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
