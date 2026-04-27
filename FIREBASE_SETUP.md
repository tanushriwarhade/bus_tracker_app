# Firebase Setup Guide for BusTrackr

## Prerequisites
- Flutter 3.x installed
- Node.js 18+ installed
- A Google account

---

## Step 1: Create Firebase Project

1. Go to https://console.firebase.google.com
2. Click **"Add project"**
3. Name it: `bus-tracker-app`
4. Disable Google Analytics (optional for dev)
5. Click **"Create project"**

---

## Step 2: Enable Authentication

1. In Firebase Console → **Authentication** → **Get started**
2. Click **Sign-in method** tab
3. Enable **Email/Password**
4. Click **Save**

### Create a demo user (for testing):
1. Go to **Authentication** → **Users** → **Add user**
2. Email: `demo@bustrack.app`
3. Password: `demo123`

---

## Step 3: Set Up Firestore Database

1. Firebase Console → **Firestore Database** → **Create database**
2. Choose **"Start in test mode"** (for development)
3. Select your region (e.g., `asia-south1` for India)

### Apply Security Rules (for production):
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users can read/write their own profile
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // All authenticated users can read bus locations
    match /buses/{busId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'driver';
    }
    
    // All authenticated users can read routes
    match /routes/{routeId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
        get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
  }
}
```

### Seed initial bus data (run in Firestore console or via script):
```json
// Collection: buses / Document: bus_001
{
  "busNumber": "BT-101",
  "routeId": "route_01",
  "driverName": "Rajesh Kumar",
  "latitude": 12.9716,
  "longitude": 77.5946,
  "speed": 35.0,
  "status": "onRoute",
  "passengerCount": 28,
  "capacity": 40,
  "nextStop": "MG Road",
  "etaMinutes": 4
}
```

---

## Step 4: Enable Firebase Cloud Messaging (FCM)

1. Firebase Console → **Messaging** → **Get started**
2. For Android: Download `google-services.json`
3. For iOS: Download `GoogleService-Info.plist`

---

## Step 5: Add Android App

1. Firebase Console → **Project Settings** → **Add app** → Android icon
2. Package name: `com.example.bus_tracker_app`
3. App nickname: `BusTrackr Android`
4. Download `google-services.json`
5. Place it in: `android/app/google-services.json`

### Update android/build.gradle:
```gradle
buildscript {
  dependencies {
    classpath 'com.google.gms:google-services:4.4.0'
  }
}
```

### Update android/app/build.gradle:
```gradle
plugins {
  id 'com.android.application'
  id 'com.google.gms.google-services'  // ADD THIS
}

android {
  compileSdkVersion 34
  
  defaultConfig {
    applicationId "com.example.bus_tracker_app"
    minSdkVersion 21
    targetSdkVersion 34
    versionCode 1
    versionName "1.0.0"
  }
}

dependencies {
  implementation platform('com.google.firebase:firebase-bom:32.7.0')
}
```

---

## Step 6: Add Google Maps API Key

1. Go to https://console.cloud.google.com
2. Enable **Maps SDK for Android**
3. Create an API key (restrict to your app's package name)
4. Add to `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest>
  <application>
    <!-- ADD THIS inside <application> tag -->
    <meta-data
      android:name="com.google.android.geo.API_KEY"
      android:value="YOUR_GOOGLE_MAPS_API_KEY"/>
  </application>
</manifest>
```

---

## Step 7: Install FlutterFire CLI & Configure

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase for your project
flutterfire configure --project=bus-tracker-app

# This auto-generates lib/firebase_options.dart with your real values
```

---

## Step 8: Run the App

```bash
# Install dependencies
flutter pub get

# Run in debug mode
flutter run

# Run on specific device
flutter run -d emulator-5554
```

---

## Firestore Data Structure

```
firestore/
├── users/
│   └── {uid}/
│       ├── email: string
│       ├── displayName: string
│       ├── role: "student" | "driver" | "admin"
│       ├── routeId: string (nullable)
│       └── createdAt: timestamp
│
├── buses/
│   └── {busId}/
│       ├── busNumber: string
│       ├── routeId: string
│       ├── driverName: string
│       ├── latitude: number
│       ├── longitude: number
│       ├── speed: number
│       ├── status: "onRoute" | "atStop" | "delayed" | "offline"
│       ├── passengerCount: number
│       ├── capacity: number
│       ├── nextStop: string
│       ├── etaMinutes: number
│       └── lastUpdated: timestamp
│
└── routes/
    └── {routeId}/
        ├── name: string
        ├── description: string
        ├── color: string (hex)
        ├── isActive: boolean
        └── stops: array of {
                id, name, latitude, longitude, order, landmark
            }
```

---

## Troubleshooting

| Issue | Fix |
|-------|-----|
| `google-services.json not found` | Ensure file is in `android/app/` not project root |
| Maps not loading | Check API key is valid and Maps SDK is enabled |
| FCM not working | Add `INTERNET` permission to AndroidManifest |
| Auth errors | Verify Email/Password provider is enabled in Firebase Console |
| Firestore permission denied | Check security rules allow authenticated reads |
