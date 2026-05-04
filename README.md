# SmartCampus Companion

SmartCampus Companion is a Flutter mobile app built for the semester TP project.
It demonstrates core Mobile OS concepts using a campus use case:

- Secure authentication + biometric unlock
- REST networking + offline-first cached content
- Local persistence (`Hive`, `SharedPreferences`, `FlutterSecureStorage`)
- Campus map with runtime location permission
- Camera/gallery attachment for event notes
- Local notifications + reminder deep-linking
- App lifecycle refresh and periodic background-like sync timer

## Implemented Screens

- Splash / onboarding-style intro
- Login
- Home dashboard
- Schedule
- Announcements
- Events list
- Event details
- Campus map
- Settings

## Tech Stack

- Flutter + Dart (null-safe)
- ValueNotifier-based app state controller
- Repository + services layering (MVVM/Clean-lite style)

Main packages used:

- `http`, `connectivity_plus`
- `hive`, `shared_preferences`, `flutter_secure_storage`
- `local_auth`, `permission_handler`, `geolocator`, `image_picker`
- `flutter_local_notifications`, `timezone`
- `flutter_map`, `latlong2`

## Run

1. Install Flutter SDK.
2. In project root:
   - `flutter pub get`
   - `flutter run`

## Notes for TP Mapping

- Authentication & security: email/password login, secure token storage, biometrics, logout invalidation.
- Networking + offline: API fetch with cache fallback and offline banner.
- Persistence: cached structured data + settings + schedule JSON export.
- Navigation/UI: multiple named routes and full multi-screen UX.
- Permissions/device features: location + camera/gallery permissions.
- Notifications/background: class reminders (10 minutes before) with payload handling and lifecycle refresh.

