# Sky Map - Testing Guide for Simulators & Physical Devices

## 🎯 Testing Options Summary

### Option 1: **Physical iOS/Android Device** (BEST - Full Sensor Support) ✅

**What Works:**
- ✅ Real GPS location
- ✅ Real accelerometer (device tilt)
- ✅ Real magnetometer (compass)
- ✅ Moving phone changes sky view in real-time
- ✅ All features work perfectly

**How to Test:**
1. Connect iPhone/iPad or Android phone via USB
2. Trust computer when prompted (iOS)
3. Enable USB debugging (Android)
4. Run: `flutter run`
5. Grant location permission when asked
6. Move phone around to see sky update

---

### Option 2: **iOS Simulator** (Limited - No Sensors) ⚠️

**What Works:**
- ✅ App UI and layout
- ✅ Tap interaction
- ✅ Object details
- ✅ JSON data loading
- ✅ BLoC pattern

**What Doesn't Work:**
- ❌ Accelerometer (no device tilt)
- ❌ Magnetometer (no compass)
- ⚠️ GPS (can simulate fixed location)

**How to Test:**
1. Open Simulator: `open -a Simulator`
2. Run: `flutter run`
3. Test UI, taps, and data loading

**Simulate GPS Location:**
- In Simulator menu: Features → Location → Custom Location
- Enter coordinates (e.g., 37.7749, -122.4194 for San Francisco)

---

### Option 3: **Mock Sensors Mode** (Development Testing) 🔧

**Current Configuration:**
The app is set to use **mock sensors** by default for simulator/desktop testing.

**File:** `lib/core/constants/app_config.dart`
```dart
static const bool useMockSensors = true;  // ← Change to false for real device
```

**Mock Behavior:**
- Azimuth rotates automatically (0° to 360°)
- Pitch oscillates (-30° to +30°)
- Fixed location: San Francisco (37.7749, -122.4194)
- Updates every 100ms

**To Switch Between Mock and Real:**

**For Simulator/Desktop Testing:**
```dart
// lib/core/constants/app_config.dart
static const bool useMockSensors = true;
```

**For Physical Device Testing:**
```dart
// lib/core/constants/app_config.dart
static const bool useMockSensors = false;
```

Then hot reload: Press `r` in terminal

---

### Option 4: **macOS Desktop** (Limited - No Sensors) ⚠️

**What Works:**
- ✅ App UI and layout
- ✅ Tap interaction
- ✅ Mock sensors (if enabled)

**What Doesn't Work:**
- ❌ Real sensors (desktop has no accelerometer/magnetometer)

**How to Test:**
```bash
flutter run -d macos
```

---

### Option 5: **Web Browser** (Not Recommended) ❌

**Status:** Motion sensors not supported on desktop browsers

**Mobile Browser:** Would work but requires deployment to server

---

## 🚀 Quick Start Commands

### Run on iOS Simulator
```bash
open -a Simulator
flutter run
```

### Run on macOS Desktop
```bash
flutter run -d macos
```

### Run on Physical Device
```bash
# List devices
flutter devices

# Run on specific device
flutter run -d <device-id>

# Or just run (auto-detects)
flutter run
```

### Hot Reload (While Running)
```bash
r   # Hot reload
R   # Hot restart
q   # Quit
```

---

## 🧪 Testing Checklist

### On Simulator (Mock Sensors Enabled)
- [ ] App launches without crashing
- [ ] Black canvas displays
- [ ] Celestial objects visible
- [ ] Sky rotates automatically (mock azimuth)
- [ ] Tap Sun shows description
- [ ] Tap Mars shows description
- [ ] Info overlay shows mock location
- [ ] BLoC pattern working

### On Physical Device (Real Sensors)
- [ ] App launches without crashing
- [ ] Location permission granted
- [ ] GPS location accurate
- [ ] Move phone left/right - azimuth changes
- [ ] Tilt phone up/down - pitch changes
- [ ] Sky objects update in real-time
- [ ] Tap objects shows descriptions
- [ ] Moving phone changes displayed objects

---

## 📝 Configuration Files

### Enable/Disable Mock Sensors
**File:** `lib/core/constants/app_config.dart`

```dart
class AppConfig {
  // Set to true for simulator/desktop testing
  // Set to false for physical device testing
  static const bool useMockSensors = true;
  
  // Mock location (San Francisco)
  static const double mockLatitude = 37.7749;
  static const double mockLongitude = -122.4194;
}
```

### Change Mock Location
Edit the coordinates in `app_config.dart`:
```dart
static const double mockLatitude = YOUR_LATITUDE;
static const double mockLongitude = YOUR_LONGITUDE;
```

---

## 🐛 Troubleshooting

### "No devices found"
- **iOS:** Open Simulator first: `open -a Simulator`
- **Physical:** Connect device and trust computer
- **Android:** Enable USB debugging

### "Location permission denied"
- Grant permission in device settings
- Restart app

### "Sensors not working on simulator"
- This is expected! Use mock sensors or physical device

### "Sky not rotating"
- **Simulator:** Enable mock sensors in `app_config.dart`
- **Physical:** Move your phone around
- **Desktop:** Use mock sensors (real sensors not available)

### "Objects not visible"
- Objects may be below horizon (altitude < 0)
- Try different times of day
- Move phone to different orientations

---

## 🎓 For Audit/Demo

### Best Demo Setup
1. **Use physical iOS/Android device**
2. **Set** `useMockSensors = false`
3. **Grant location permission**
4. **Move phone around** to show real-time updates

### Simulator Demo (If No Physical Device)
1. **Set** `useMockSensors = true`
2. **Run on iOS Simulator**
3. **Show auto-rotating sky** (mock azimuth)
4. **Tap objects** to show descriptions
5. **Explain** that real sensors work on physical device

### Explaining Mock vs Real
**Mock Mode:**
- "For development/testing on simulator"
- "Simulates sensor data automatically"
- "Allows testing without physical device"

**Real Mode:**
- "Uses actual device sensors"
- "GPS, accelerometer, magnetometer"
- "Real-time sky tracking"

---

## 📊 Current Configuration

**Status:** Mock sensors **ENABLED** ✅

This means:
- ✅ Works on iOS Simulator
- ✅ Works on macOS Desktop
- ✅ Auto-rotating sky view
- ✅ Fixed San Francisco location
- ⚠️ Not using real device sensors

**To use real sensors on physical device:**
1. Edit `lib/core/constants/app_config.dart`
2. Change `useMockSensors = false`
3. Hot reload (`r` in terminal)
4. Move your phone around!

---

## 🎯 Recommended Testing Flow

1. **Development:** Use mock sensors on simulator
2. **Testing:** Switch to real sensors on physical device
3. **Demo:** Use physical device for best experience
4. **Audit:** Show both modes to demonstrate flexibility
