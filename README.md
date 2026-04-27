# 🚌 BusTrackr – Real-Time Campus Bus Tracking App

A full-featured Flutter app for tracking campus buses in real time, built with Firebase and Google Maps.

## Screenshots

```
Splash Screen → Login → Live Map → Routes → Notifications → Profile
```

## Features

- **Live Bus Tracking** — Real-time GPS positions on Google Maps (mock simulation included)
- **Firebase Auth** — Email/password sign-up and login with role-based access (student/driver/admin)
- **Firestore Sync** — Live database streaming with automatic UI updates
- **Push Notifications** — FCM-powered arrival alerts and delay warnings
- **4 Bus Routes** — Expandable route cards with stop timelines
- **Occupancy Display** — Passenger count with color-coded capacity bars
- **Splash Screen** — Animated brand intro with loading state
- **Dark Mode** — Full Material 3 adaptive theming
- **Responsive** — Works on phones and tablets

## Tech Stack

| Layer | Technology |
|-------|-----------|
| Framework | Flutter 3.x |
| Auth | Firebase Authentication |
| Database | Cloud Firestore |
| Notifications | Firebase Cloud Messaging |
| Maps | Google Maps Flutter |
| State | Provider + ChangeNotifier |
| Location | Geolocator |

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── firebase_options.dart        # Firebase config (replace with yours)
├── models/
│   └── bus_model.dart          # BusModel, RouteModel, StopModel
├── services/
│   ├── auth_service.dart       # Firebase Auth wrapper
│   ├── bus_service.dart        # Firestore + mock GPS simulation
│   └── notification_service.dart # FCM + local notifications
├── screens/
│   ├── splash_screen.dart      # Animated splash
│   ├── login_screen.dart       # Login form
│   ├── register_screen.dart    # Student registration
│   ├── home_screen.dart        # Main shell with tabs
│   ├── routes_screen.dart      # Route list with stop timeline
│   └── notifications_screen.dart # Alerts & preferences
├── widgets/
│   ├── bus_card.dart           # Horizontal bus card
│   ├── bus_detail_sheet.dart   # Bottom sheet detail panel
│   └── status_badge.dart      # Status pill component
└── utils/
    └── theme.dart              # Material 3 theme tokens
```

## Quick Start

```bash
# 1. Install dependencies
flutter pub get

# 2. Set up Firebase (see FIREBASE_SETUP.md)
flutterfire configure

# 3. Add Google Maps API key to android/app/src/main/AndroidManifest.xml

# 4. Run the app
flutter run

# 5. Build APK
./build_apk.sh debug     # Debug APK
./build_apk.sh release   # Release APK
./build_apk.sh split     # Per-ABI release APKs (smaller size)
```

## Demo Login

Use the **"Use Demo Account"** button on the login screen:
- Email: `demo@bustrack.app`
- Password: `demo123`
(Create this user in Firebase Console → Authentication → Users)

## GPS Simulation

The app includes a mock GPS engine (`BusService._startMockGpsSimulation`) that moves buses every 3 seconds with realistic speed and passenger count changes. This works without real driver devices for demos and testing.

To use real GPS from driver devices, update `BusService` to write location from the driver's phone using `Geolocator.getPositionStream()`.

## Firebase Setup

See **[FIREBASE_SETUP.md](FIREBASE_SETUP.md)** for the complete step-by-step guide.

## Build APK

```bash
chmod +x build_apk.sh
./build_apk.sh release
```

Output APKs are saved to `build/outputs/`.

## License

MIT — Free for educational use.
