# Sky Map - Architecture Documentation

## BLoC Pattern Implementation

This document explains how the BLoC (Business Logic Component) pattern is implemented in the Sky Map application.

## What is BLoC?

BLoC is a state management pattern that separates business logic from UI. It uses **Streams** to handle asynchronous data flow.

### Core Concepts

1. **Events**: User actions or system events
2. **States**: Representations of the UI state
3. **BLoC**: Processes events and emits states

## Flow Diagram

```
User Action → Event → BLoC → State → UI Update
     ↑                                    ↓
     └────────────────────────────────────┘
```

## Implementation Details

### 1. Events (`sky_map_event.dart`)

Events represent all possible user actions:

```dart
abstract class SkyMapEvent extends Equatable {}

class LoadCelestialData extends SkyMapEvent {}
class UpdateDeviceOrientation extends SkyMapEvent {
  final DeviceOrientation orientation;
}
class SelectCelestialObject extends SkyMapEvent {
  final String? objectId;
}
```

**Why Equatable?** Allows BLoC to compare events and prevent duplicate processing.

### 2. States (`sky_map_state.dart`)

States represent all possible UI states:

```dart
enum SkyMapStatus {
  initial,
  loading,
  loaded,
  error,
  permissionDenied,
}

class SkyMapState extends Equatable {
  final SkyMapStatus status;
  final List<CelestialObject> celestialObjects;
  final DeviceOrientation? deviceOrientation;
  final LocationData? location;
  final String? selectedObjectId;
  final String? errorMessage;
}
```

**State Handling**: Covers all scenarios (loading, success, error, empty, offline).

### 3. BLoC (`sky_map_bloc.dart`)

The BLoC processes events and emits states:

```dart
class SkyMapBloc extends Bloc<SkyMapEvent, SkyMapState> {
  final GetCelestialObjects getCelestialObjects;
  final GetDeviceOrientation getDeviceOrientation;
  
  SkyMapBloc({...}) : super(const SkyMapState()) {
    on<LoadCelestialData>(_onLoadCelestialData);
    on<UpdateDeviceOrientation>(_onUpdateDeviceOrientation);
    on<SelectCelestialObject>(_onSelectCelestialObject);
  }
  
  Future<void> _onLoadCelestialData(
    LoadCelestialData event,
    Emitter<SkyMapState> emit,
  ) async {
    emit(state.copyWith(status: SkyMapStatus.loading));
    
    try {
      final objects = await getCelestialObjects();
      emit(state.copyWith(
        status: SkyMapStatus.loaded,
        celestialObjects: objects,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: SkyMapStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }
}
```

### 4. UI Integration (`sky_map_screen.dart`)

The UI listens to state changes and dispatches events:

```dart
BlocConsumer<SkyMapBloc, SkyMapState>(
  listener: (context, state) {
    if (state.status == SkyMapStatus.error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.errorMessage ?? 'Error')),
      );
    }
  },
  builder: (context, state) {
    if (state.status == SkyMapStatus.loading) {
      return CircularProgressIndicator();
    }
    return SkyCanvas(celestialObjects: state.celestialObjects);
  },
)

// Dispatching events
context.read<SkyMapBloc>().add(SelectCelestialObject(objectId));
```

## Clean Architecture Layers

### Domain Layer (Business Logic)

**Entities**: Pure business objects
- `CelestialObject`: Represents a celestial body
- `DeviceOrientation`: Device sensor data
- `LocationData`: GPS coordinates

**Repositories (Interfaces)**: Define contracts
- `CelestialRepository`: Get celestial data
- `SensorRepository`: Get sensor data

**Use Cases**: Single responsibility actions
- `GetCelestialObjects`: Fetch celestial objects
- `GetDeviceOrientation`: Stream device orientation
- `GetLocation`: Get current location

### Data Layer (External Interface)

**Data Sources**: Handle external data
- `CelestialLocalDataSource`: Loads JSON files
- `SensorDataSource`: Reads device sensors

**Models**: Data transfer objects
- `CelestialObjectModel`: Extends entity with JSON serialization
- Converts between JSON ↔ Domain entities

**Repository Implementations**: Implement domain contracts
- `CelestialRepositoryImpl`: Uses local data source
- `SensorRepositoryImpl`: Uses sensor data source

### Presentation Layer (UI)

**BLoC**: State management
- Processes events
- Manages state
- Handles business logic

**Screens**: UI containers
- `SkyMapScreen`: Main screen
- Listens to BLoC states
- Dispatches events

**Widgets**: Reusable components
- `SkyCanvas`: Custom painter for rendering
- `ObjectDetailSheet`: Bottom sheet for details

## Data Flow Example

### Scenario: User taps on Mars

1. **UI detects tap** → `_handleTap()` method
2. **Event dispatched** → `SelectCelestialObject('mars')`
3. **BLoC receives event** → `_onSelectCelestialObject()`
4. **BLoC emits new state** → `state.copyWith(selectedObjectId: 'mars')`
5. **UI rebuilds** → Shows `ObjectDetailSheet` with Mars details

### Scenario: Device orientation changes

1. **Sensor emits data** → Accelerometer + Magnetometer
2. **Data source calculates** → Azimuth, pitch, roll
3. **Stream emits** → `DeviceOrientation` object
4. **BLoC receives** → Via subscription in `_onLoadCelestialData`
5. **Event auto-dispatched** → `UpdateDeviceOrientation(orientation)`
6. **BLoC emits state** → Updated orientation
7. **UI rebuilds** → Canvas repaints at 10+ FPS

## Why This Architecture?

### 1. Testability
- **Domain layer**: Pure Dart, no Flutter dependencies
- **BLoC**: Easy to test with mock repositories
- **UI**: Can be tested with widget tests

### 2. Maintainability
- **Separation of concerns**: Each layer has one responsibility
- **Dependency inversion**: Domain doesn't depend on data/UI
- **Single source of truth**: State managed in one place

### 3. Scalability
- **Add features**: Create new events/states
- **Change data source**: Swap local → API without changing domain
- **Multiple screens**: Reuse same BLoC

### 4. Performance
- **Efficient rebuilds**: Only affected widgets rebuild
- **Stream management**: Proper subscription lifecycle
- **Immutable state**: Prevents accidental mutations

## Dependency Injection

Dependencies are injected in `main.dart`:

```dart
final celestialDataSource = CelestialLocalDataSourceImpl();
final sensorDataSource = SensorDataSourceImpl();

final celestialRepository = CelestialRepositoryImpl(
  localDataSource: celestialDataSource,
);

final sensorRepository = SensorRepositoryImpl(
  dataSource: sensorDataSource,
);

BlocProvider(
  create: (context) => SkyMapBloc(
    getCelestialObjects: GetCelestialObjects(celestialRepository),
    getConstellations: GetConstellations(celestialRepository),
    getDeviceOrientation: GetDeviceOrientation(sensorRepository),
    getLocation: GetLocation(sensorRepository),
    sensorRepository: sensorRepository,
  ),
  child: SkyMapScreen(),
)
```

## State Management Best Practices

### 1. Immutability
States are immutable. Use `copyWith()` to create new states:

```dart
emit(state.copyWith(status: SkyMapStatus.loaded));
```

### 2. Equatable
All events and states extend `Equatable` for comparison:

```dart
@override
List<Object?> get props => [status, celestialObjects, location];
```

### 3. Stream Lifecycle
Subscriptions are properly managed:

```dart
StreamSubscription? _orientationSubscription;

@override
Future<void> close() {
  _orientationSubscription?.cancel();
  return super.close();
}
```

### 4. Error Handling
Errors are captured and converted to states:

```dart
try {
  final objects = await getCelestialObjects();
  emit(state.copyWith(status: SkyMapStatus.loaded));
} catch (e) {
  emit(state.copyWith(
    status: SkyMapStatus.error,
    errorMessage: e.toString(),
  ));
}
```

## Performance Optimization

### 1. Custom Painter
Uses `CustomPainter` for efficient rendering:
- Only repaints when necessary
- Direct canvas drawing (no widget overhead)
- Achieves 10+ FPS updates

### 2. Selective Rebuilds
`BlocConsumer` separates side effects from rebuilds:
- `listener`: For one-time actions (snackbars, navigation)
- `builder`: For UI rebuilds

### 3. Stream Throttling
Sensor data could be throttled if needed:
```dart
getDeviceOrientation()
  .throttleTime(Duration(milliseconds: 100))
  .listen(...)
```

## Audit Questions - BLoC Pattern

**Q: How is the BLoC pattern implemented?**

A: The app uses `flutter_bloc` package with:
- Events for user actions
- States for UI representation
- BLoC to process events and emit states
- Unidirectional data flow

**Q: Why BLoC over other patterns?**

A: BLoC provides:
- Clear separation of business logic and UI
- Testable code
- Reactive programming with streams
- Scalable architecture
- Official Flutter recommendation

**Q: How does state update the UI?**

A: 
1. BLoC emits new state
2. `BlocConsumer` detects state change
3. `builder` function called with new state
4. UI rebuilds with new data

**Q: How are sensors integrated with BLoC?**

A:
1. Sensor data source creates stream
2. BLoC subscribes to stream in `_onLoadCelestialData`
3. Each sensor update dispatches `UpdateDeviceOrientation` event
4. BLoC emits new state with updated orientation
5. UI rebuilds canvas with new positions

## Conclusion

This architecture ensures:
- ✅ Clean separation of concerns
- ✅ Testable business logic
- ✅ Predictable state management
- ✅ Efficient UI updates
- ✅ Scalable codebase
- ✅ Professional code quality

The BLoC pattern combined with Clean Architecture creates a robust, maintainable, and professional mobile application.
