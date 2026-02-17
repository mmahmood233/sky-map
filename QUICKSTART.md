# Sky Map - Quick Start Guide

## Running the App

### Prerequisites
- Flutter SDK installed (3.10.8 or higher)
- Android Studio / Xcode for emulators
- Physical device (recommended for sensor testing)

### Steps

1. **Navigate to project directory**
   ```bash
   cd /Users/mohammed/Desktop/Reboot/Mobile\ dev/sky-map
   ```

2. **Get dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   # For connected device/emulator
   flutter run
   
   # For specific device
   flutter devices
   flutter run -d <device-id>
   ```

## Testing Checklist (Audit Requirements)

### ✅ Basic Functionality
- [ ] App runs without crashing
- [ ] Black canvas displays
- [ ] Celestial objects visible

### ✅ Celestial Objects
- [ ] Sun is visible and positioned correctly
- [ ] Moon is visible
- [ ] Mars is visible
- [ ] Venus is visible
- [ ] All 8 planets present

### ✅ Constellations
- [ ] Orion constellation visible
- [ ] Ursa Major constellation visible
- [ ] Lyra constellation visible
- [ ] Taurus constellation visible

### ✅ Data Source
- [ ] Data loaded from JSON files (check `assets/data/`)
- [ ] `celestial_objects.json` is valid
- [ ] `constellations.json` is valid

### ✅ Interactivity
- [ ] Tap on Sun shows description
- [ ] Tap on Mars shows description
- [ ] Description includes mass, name, and other metadata
- [ ] Bottom sheet appears on tap

### ✅ Sensors
- [ ] Moving phone changes displayed objects
- [ ] Orientation updates in real-time
- [ ] GPS location acquired
- [ ] Azimuth displayed in info overlay

### ✅ BLoC Pattern
- [ ] Events trigger state changes
- [ ] State updates trigger UI rebuilds
- [ ] Proper separation of concerns
- [ ] Stream subscriptions managed correctly

## Verifying Sun Position

To verify the Sun's position is accurate:

1. Check current time and your location
2. Use external source: https://www.timeanddate.com/astronomy/
3. Compare azimuth and altitude values
4. Sun should be in correct direction based on time of day

## BLoC Pattern Explanation

When asked about BLoC implementation:

**Events** → User actions (LoadCelestialData, UpdateDeviceOrientation, SelectCelestialObject)

**States** → UI states (initial, loading, loaded, error, permissionDenied)

**BLoC** → Processes events, manages business logic, emits states

**Flow**: User taps object → SelectCelestialObject event → BLoC updates state → UI shows details

## Performance

The app updates at **10+ FPS** using:
- CustomPainter for efficient rendering
- Stream-based sensor updates
- Optimized state management

## Troubleshooting

### Location Permission Denied
- Grant location permission in device settings
- Restart the app

### Sensors Not Working
- Use physical device (emulators have limited sensor support)
- Calibrate compass/magnetometer

### Objects Not Visible
- Move phone around to different orientations
- Check if objects are below horizon (altitude < 0)
- Verify GPS location is accurate

## File Structure

```
assets/data/
├── celestial_objects.json  ← All planets, stars, Sun, Moon
└── constellations.json     ← 4 constellations with star connections

lib/
├── core/utils/
│   └── astronomical_calculator.dart  ← Position calculations
├── data/
│   ├── datasources/
│   │   ├── celestial_local_datasource.dart  ← JSON loading
│   │   └── sensor_datasource.dart           ← GPS + sensors
│   ├── models/                              ← DTOs
│   └── repositories/                        ← Implementations
├── domain/
│   ├── entities/                            ← Business objects
│   ├── repositories/                        ← Interfaces
│   └── usecases/                            ← Business logic
└── presentation/
    ├── bloc/                                ← State management
    ├── screens/                             ← UI screens
    └── widgets/                             ← Reusable components
```

## Key Features Demonstrated

1. **Clean Architecture** - Separation of concerns across layers
2. **BLoC Pattern** - Reactive state management
3. **Sensor Integration** - Real-time device orientation
4. **Astronomical Calculations** - Accurate celestial positioning
5. **Offline-First** - Local JSON data source
6. **Performance** - 10+ FPS canvas updates
7. **Error Handling** - Graceful permission and error states

## Notes for Auditor

- **Pattern Used**: BLoC (Business Logic Component)
- **Data Source**: Local JSON files in `assets/data/`
- **Update Rate**: 10+ FPS (CustomPainter repaints on orientation change)
- **Sensors**: Accelerometer + Magnetometer + GPS
- **Architecture**: Clean Architecture with 3 layers (Data, Domain, Presentation)
