# School Driver App (`school_driver_app`)

The **School Driver** app is a lightweight utility application designed for school bus drivers. Its primary purpose is to capture GPS location updates and publish them to Google Cloud Firestore in real-time, allowing parents to track the active bus route.

## Key Features

- **Real-Time Location Streaming**: Captures GPS coordinates using high-accuracy geolocation triggers and uploads updates continuously to the `/vehicle_locations` Firestore repository.
- **Route Status Control**: One-click toggle button to mark routes as active or offline, letting the app manage location polling cleanly to conserve battery.
- **Route Metadata View**: Displays the vehicle code, description, assigned routes, and driver information on initialization.
- **Connection Diagnostics**: Local state checker displaying background location permission prompts and service statuses.

---

## Tech Stack

- **Framework**: [Flutter](https://flutter.dev) (v3+)
- **Architecture & State Management**: [GetX](https://pub.dev/packages/get)
- **Geolocation Provider**: [Geolocator](https://pub.dev/packages/geolocator) for highly efficient location listening.
- **Database & Services**: Google [Cloud Firestore](https://pub.dev/packages/cloud_firestore) and [Firebase Authentication](https://pub.dev/packages/firebase_auth).
- **Shared Package**: Dependency on [`school_core`](https://github.com/kratosvijay/myschoolapp_core.git) for database models and shared Firebase wrappers.

---

## Setup & Running Locally

### Prerequisites
1. Install the [Flutter SDK](https://docs.flutter.dev/get-started/install).
2. Configure a connected physical device (preferred for testing location updates), emulator, or simulator.

### Installation
1. Clone the repository:
   ```bash
   git clone https://github.com/kratosvijay/myschoolapp_driver_app.git
   cd myschoolapp_driver_app
   ```
2. Retrieve packages (resolves and downloads the `school_core` package dependency from GitHub):
   ```bash
   flutter pub get
   ```
3. Run the application:
   ```bash
   flutter run
   ```
