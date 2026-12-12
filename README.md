<<<<<<< HEAD
# Smart Campus

A simple Flutter application that helps students manage their class schedules, follow campus announcements, view Alexandria weather, and update their profiles.

## Features

- Email and password registration and login.
- Persistent authentication sessions.
- Profile name and photo URL editing.
- Initials displayed when a profile photo is unavailable.
- Add, edit, and delete classes with deletion confirmation.
- Schedule ordering from Saturday, then by time within each day.
- Local schedule storage with offline access.
- Separate local schedules for different accounts.
- Live campus announcements.
- Alexandria weather with loading, error, Refresh, and Retry states.
- Light and dark themes with a saved preference.

## Technologies

| Technology | Purpose |
| --- | --- |
| Flutter / Dart | User interface and application logic |
| Firebase Authentication | Registration, login, and session management |
| Cloud Firestore | Profile storage |
| Firebase Realtime Database | Live announcements |
| Hive | Local schedule storage |
| SharedPreferences | Theme preference storage |
| Open-Meteo API | Weather data |

## Data Storage

| Data | Location |
| --- | --- |
| Accounts | Firebase Authentication |
| Profiles | Firestore at `users/{uid}` |
| Announcements | Realtime Database at `announcements` |
| Class schedules | Local Hive storage, separated by account UID |
| Theme preference | Local SharedPreferences storage |

Schedules are stored on the device and are not synchronized between devices. Signing in with the same account on another device does not transfer the original device's schedule.

## Requirements

- Flutter SDK compatible with the SDK constraint in `pubspec.yaml`.
- VS Code with the Flutter and Dart extensions.
- Chrome for running the web version.
- Internet access for authentication, Firebase data, and weather.
- Android SDK and a connected phone or emulator for Android.

## Getting Started

### 1. Open the Project

Extract the project ZIP file and open the `smart_campus` folder in VS Code.

Make sure the opened folder contains `pubspec.yaml`. Do not run the project from inside the ZIP archive.

### 2. Install Dependencies

Open a terminal in the project folder:

```powershell
flutter pub get
```

### 3. Run with Firebase

```powershell
flutter run -d chrome --dart-define=DEMO_MODE=false
```

On Windows, you can also run:

```text
RUN_FIREBASE.bat
```

The supplied project already includes the team's Firebase client configuration. Running this configuration does not require Firebase CLI, FlutterFire CLI, or signing in with the project owner's Google account.

Create a test account through the application.

### 4. Run Demo Mode

To explore the interface with sample data:

```powershell
flutter run -d chrome --dart-define=DEMO_MODE=true
```

Select **Open demo**.

Demo mode does not use real Firebase accounts or live database announcements. Use `DEMO_MODE=false` to test the Firebase integration.

### 5. Run on Android

Configure the Android SDK, then start an emulator or connect a phone with USB debugging enabled.

```powershell
flutter devices
flutter run -d DEVICE_ID --dart-define=DEMO_MODE=false
```

Replace `DEVICE_ID` with the identifier shown by `flutter devices`.

## Team Responsibilities

### Member 1 — Accounts and Firebase

Responsible for registration, login, logout, session restoration, and initial profile creation.

Main files:

- `lib/screens/auth_screen.dart`
- `lib/services/auth_service.dart`
- `lib/main.dart`
- `lib/firebase_options.dart`
- `lib/widgets/common.dart`

### Member 2 — Profile and Theme

Responsible for profile loading and editing, photo display and fallback, and theme persistence.

Main files:

- `lib/screens/profile_screen.dart`
- `lib/services/profile_service.dart`
- `lib/services/settings_service.dart`
- `lib/models/user_profile.dart`
- `firebase/firestore.rules`

### Member 3 — Local Class Schedule

Responsible for class creation, editing, deletion, local persistence, account separation, and Saturday-first ordering.

Main files:

- `lib/screens/schedule_screen.dart`
- `lib/screens/class_form_screen.dart`
- `lib/services/schedule_service.dart`
- `lib/models/class_entry.dart`
- `test/schedule_test.dart`

### Member 4 — Live Announcements

Responsible for reading announcements and displaying database additions, edits, and deletions without manual refresh.

Main files:

- `lib/screens/announcements_screen.dart`
- `lib/services/announcement_service.dart`
- `lib/models/announcement.dart`
- `firebase/database.rules.json`
- `firebase/announcements_seed.json`

### Member 5 — Weather, UI, and Navigation

Responsible for Alexandria weather, loading and error states, Refresh and Retry, and connecting the main screens.

Main files:

- `lib/screens/campus_info_screen.dart`
- `lib/services/weather_service.dart`
- `lib/models/weather.dart`
- `lib/screens/home_screen.dart`
- `lib/app.dart`
- `lib/services/app_services.dart`
- `test/weather_screen_test.dart`

See [Code Map](docs/CODE_MAP.md) for function names and line numbers.

## Project Structure

```text
smart_campus/
├── lib/
│   ├── models/                 Data models
│   ├── screens/                Application screens
│   ├── services/               Data access and application services
│   ├── widgets/                Shared widgets and helpers
│   ├── app.dart                Theme, navigation, and authentication UI
│   ├── main.dart               Application startup
│   └── firebase_options.dart   Firebase client configuration
├── firebase/                   Database rules and sample announcements
├── docs/                       Guides and verification notes
├── test/                       Automated tests
├── android/                    Android platform files
├── web/                        Web platform files
└── pubspec.yaml                Dependencies and project configuration
```

## Managing Announcements

Announcements are managed through Firebase Console.

Each announcement must be an object under `announcements` containing:

```json
{
  "title": "Library opening hours",
  "body": "The library is open from 9 AM to 5 PM.",
  "timestamp": 1790841600000
}
```

The `timestamp` must be a number representing milliseconds since the Unix epoch.

The application listens for changes and updates the announcement list automatically. It does not include an announcement administration screen.

## Profile Photos

The application accepts an HTTPS image URL. It does not upload image files.

Use an accessible image URL. A link to an image viewer page, such as a Google Drive preview page, may not return an image directly.

If the image is missing or cannot load, the application displays the student's initials.

## Testing

Run the automated tests:

```powershell
flutter test
```

Run static analysis:

```powershell
flutter analyze
```

The following features were manually tested on Chrome:

- Registration, login, logout, and authentication errors.
- Matching the Authentication UID to the Firestore profile document.
- Profile updates and persistence after page refresh.
- Profile photo display and initials fallback.
- Theme changes and persistence.
- Schedule creation, editing, deletion, and confirmation.
- Saturday-first ordering and time ordering.
- Offline schedule operations in an already loaded application.
- Local schedule separation between accounts.
- Live announcement additions, edits, and deletions.
- Weather loading, success, network errors, and Retry.
- Screen layout at a viewport size of 360 × 800.
- Firestore read-rule simulations for the owner, another account, and an unauthenticated request.

Android testing is still pending, including closing and reopening the application, offline persistence after reopening, and device text scaling.

## Sharing the Project

Send the updated `Smart_Campus_Source.zip`.

The recipient should:

1. Extract the archive.
2. Open the folder containing `pubspec.yaml` in VS Code.
3. Install the required tools.
4. Run:

```powershell
flutter pub get
flutter run -d chrome --dart-define=DEMO_MODE=false
```

Keep the supplied Firebase client configuration files when using the team's Firebase project:

- `lib/firebase_options.dart`
- `android/app/google-services.json`
- `firebase.json`

Do not share Google account passwords, Firebase CLI login credentials, service-account private keys, or private signing keys.

The source archive does not transfer the sender's local schedule or login session.

An APK is used to install and try the Android application. The source ZIP is required to read or edit the project in VS Code.

## Current Limitations

- Schedules are local and are not synchronized across devices.
- Weather is configured for Alexandria and does not use GPS.
- Profile photos are displayed from URLs; image upload is not implemented.
- Announcements are managed through Firebase Console.
- Registration, login, and fresh cloud data require internet access.
- Android device testing has not yet been completed.

## Documentation

- [Code Map](docs/CODE_MAP.md)
- [Verification Notes](docs/VERIFICATION.md)
- [Test Checklist](docs/TEST_CHECKLIST.md)
=======
# Smart-Campus-App
A simple Flutter app to make campus life easier for students.
>>>>>>> 7857516650bdb484a0e0bcb6a5a4094c26ec9d70
