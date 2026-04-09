import 'package:geolocator/geolocator.dart';

class CoordinatesService {

  Future<bool> askForPermission() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled().timeout(
        Duration(seconds: 5),
        onTimeout: () {
          print('Location service check timed out');
          return false;
        },
      );
      if (!serviceEnabled) {
        print('Location service is disabled');
        return false;
      }

      LocationPermission permission = await Geolocator.checkPermission().timeout(
        Duration(seconds: 5),
        onTimeout: () {
          print('Permission check timed out');
          return LocationPermission.denied;
        },
      );

      if (permission == LocationPermission.denied) {
        print('Permission denied, requesting...');
        permission = await Geolocator.requestPermission().timeout(
          Duration(seconds: 10),
          onTimeout: () {
            print('Permission request timed out');
            return LocationPermission.denied;
          },
        );
        if (permission == LocationPermission.denied) {
          print('Permission still denied');
          return false;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('Permission denied forever');
        return false;
      }

      print('Permission granted: $permission');
      return true;
    } catch (e) {
      print('Error requesting permission: $e');
      return false;
    }
  }

  Future<Position?> fetchLocation() async {
    try {
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 10),
      );
      print('Location obtained: ${position.latitude}, ${position.longitude}');
      return position;
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }
}
