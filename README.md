# Sky Map 🌌

A professional Flutter mobile application that provides an interactive real-time map of the night sky using device sensors (GPS, accelerometer, magnetometer) to display celestial objects accurately based on your location and device orientation.

## Features ✨

- **Real-time Sky Mapping**: Updates at 10+ FPS for smooth celestial object tracking
- **Sensor Integration**: Uses GPS, accelerometer, and magnetometer for accurate positioning
- **Celestial Objects**: Displays all planets, the Sun, the Moon, and major stars
- **Constellations**: Shows Orion, Ursa Major, Lyra, and Taurus with connecting lines
- **Interactive Details**: Tap any celestial object to view detailed information
- **Clean Architecture**: Implements BLoC pattern with proper separation of concerns
- **Offline Support**: Celestial data stored locally in JSON format

## Architecture 🏗️

This project follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── core/                    # Core utilities and constants
│   └── utils/
│       └── astronomical_calculator.dart
├── data/                    # Data layer (external)
│   ├── datasources/        # Data sources (local/remote)
│   ├── models/             # Data models (DTOs)
│   └── repositories/       # Repository implementations
├── domain/                  # Domain layer (business logic)
│   ├── entities/           # Domain entities
│   ├── repositories/       # Repository interfaces
│   └── usecases/           # Use cases
└── presentation/            # Presentation layer (UI)
    ├── bloc/               # BLoC state management
    ├── screens/            # Screen widgets
    └── widgets/            # Reusable widgets
```

### Clean Code Principles Applied

1. **UI as Dumb Layer**: UI only renders state and forwards events
2. **Unidirectional Data Flow**: Events → BLoC → State → UI
3. **State Management**: Explicit state handling (loading, success, error, permission denied)
4. **Separation of Models**: Different models for API, Domain, and UI layers
5. **Offline-First**: Local data source with graceful error handling
6. **Lifecycle Awareness**: Proper stream subscription management
7. **Performance**: Custom painter for efficient rendering at 10+ FPS
8. **Consistent Architecture**: BLoC pattern throughout the app

## State Management - BLoC Pattern 🔄

The app uses **BLoC (Business Logic Component)** pattern:

- **Events**: User actions (LoadCelestialData, UpdateDeviceOrientation, SelectCelestialObject)
- **States**: App states (initial, loading, loaded, error, permissionDenied)
- **BLoC**: Handles business logic and emits new states

```dart
// Example: Selecting a celestial object
context.read<SkyMapBloc>().add(SelectCelestialObject(objectId));
```

## Celestial Objects 🪐

### Planets
- Mercury, Venus, Mars, Jupiter, Saturn, Uranus, Neptune

### Stars & Moon
- Sun, Moon, Sirius, Betelgeuse, Rigel, Vega, Polaris, Aldebaran

### Constellations
- Orion (The Hunter)
- Ursa Major (The Great Bear)
- Lyra (The Lyre)
- Taurus (The Bull)

## Requirements 📋

- Flutter SDK: ^3.10.8
- Dart SDK: ^3.10.8
- Android: API 21+ (Android 5.0+)
- iOS: 12.0+

## Dependencies 📦

```yaml
dependencies:
  flutter_bloc: ^8.1.3      # State management
  equatable: ^2.0.5         # Value equality
  sensors_plus: ^4.0.2      # Accelerometer & Magnetometer
  geolocator: ^11.0.0       # GPS location
  permission_handler: ^11.3.0 # Permission management
  http: ^1.2.0              # Networking (future API support)
  vector_math: ^2.1.4       # Mathematical calculations
  intl: ^0.19.0             # Internationalization
```

## Installation & Setup 🚀

1. **Clone the repository**
   ```bash
   cd sky-map
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

## Permissions 🔐

The app requires the following permissions:

### Android
- `ACCESS_FINE_LOCATION`: For accurate GPS positioning
- `ACCESS_COARSE_LOCATION`: For approximate location
- `INTERNET`: For future API integration

### iOS
- `NSLocationWhenInUseUsageDescription`: Location access
- `NSMotionUsageDescription`: Motion sensor access

## How It Works 🔬

1. **Sensor Data Collection**: Continuously reads accelerometer and magnetometer data
2. **Orientation Calculation**: Computes device azimuth, pitch, and roll
3. **Location Acquisition**: Gets user's GPS coordinates
4. **Astronomical Calculations**: Calculates celestial object positions using:
   - Right Ascension & Declination
   - Local Sidereal Time
   - Altitude & Azimuth transformations
5. **Real-time Rendering**: Updates canvas at 10+ FPS based on device orientation
6. **Tap Detection**: Identifies tapped objects and displays details

## Astronomical Calculations 🔭

The app uses precise astronomical formulas:

- **Julian Day Number**: For time calculations
- **Local Sidereal Time**: Converts between celestial and local coordinates
- **Coordinate Transformation**: RA/Dec → Alt/Az based on observer location
- **Sun & Moon Position**: Real-time calculation using orbital mechanics

## Testing the App ✅

### Audit Checklist

- ✅ App runs without crashing
- ✅ Displays celestial objects on black canvas
- ✅ Accurate Sun position (verify with external source)
- ✅ Moon, Mars, and Venus visible
- ✅ Constellations visible (Orion, Ursa Major, Lyra, Taurus)
- ✅ Data from local JSON files (valid format)
- ✅ Tap on objects shows descriptions
- ✅ Moving phone changes displayed objects
- ✅ BLoC pattern correctly implemented

## Project Structure 📁

```
sky-map/
├── assets/data/
│   ├── celestial_objects.json    # Planet, star, moon data
│   └── constellations.json       # Constellation definitions
├── lib/
│   ├── core/                     # Utilities
│   ├── data/                     # Data layer
│   ├── domain/                   # Business logic
│   ├── presentation/             # UI layer
│   └── main.dart                 # App entry point
├── android/                      # Android configuration
├── ios/                          # iOS configuration
└── pubspec.yaml                  # Dependencies
```

## Future Enhancements 🚀

- [ ] API integration for real-time astronomical data
- [ ] More constellations and deep sky objects
- [ ] AR mode for enhanced visualization
- [ ] Time travel feature (view sky at different times)
- [ ] Search functionality
- [ ] Favorites and bookmarks
- [ ] Night mode with red filter
- [ ] Compass calibration
- [ ] Screenshot and sharing

## Contributing 🤝

This project follows clean architecture and clean code principles. When contributing:

1. Maintain separation of concerns
2. Follow the BLoC pattern
3. Write testable code
4. Document complex calculations
5. Handle errors gracefully
6. Keep UI responsive (10+ FPS)

## License 📄

This project is created for educational purposes.

## Acknowledgments 🙏

- Astronomical calculations based on Jean Meeus' "Astronomical Algorithms"
- Flutter community for excellent packages
- Clean Architecture principles by Robert C. Martin

---

**Built with ❤️ using Flutter and Clean Architecture**
