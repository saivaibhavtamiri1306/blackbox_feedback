# BLACKBOX // QA OS — Offline-First Flutter Bug & Feedback Collector

![Flutter](https://img.shields.io/badge/Flutter-3.50+-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![BLoC](https://img.shields.io/badge/State-flutter__bloc-FF5A1F?style=for-the-badge)
![SQLite](https://img.shields.io/badge/Database-SQLite%20WAL-003B57?style=for-the-badge&logo=sqlite&logoColor=white)
![Firebase](https://img.shields.io/badge/Auth-Firebase%20Google-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)

An industrial-minimalist, offline-first Flutter kiosk application enabling an authenticated device owner to collect structured user feedback with **annotated screenshot/video evidence**, persist records in a local **SQLite WAL** database, and extract **SHA-256 verified CSV** reports directly to Android Scoped Storage (`Downloads/FeedbackApp`) behind a **biometric/PIN security gate**.

## Standout Features
- **Google Owner Ignition Auth** via Firebase Auth (`AuthBloc`) restricting kiosk mode to the authenticated device owner.
- **5-Screen Animated BLACKBOX Flow**:
  1. **Ignition Login** with pre-flight telemetry status strip (`SQLite WAL`, `MediaStore`, `Vault`).
  2. **Live Carbon Reporter Pass** that updates in real time as user details are entered, plus a discreet Biometric CSV Vault trigger.
  3. **Diagnostics Console** with tactile severity levels (`P3 LOW` → `P0 CRIT`), one-tap tags, and auto-detected hardware telemetry (`device_info_plus`).
  4. **Evidence Locker + In-App Screenshot Markup** (`CustomPainter` + `RepaintBoundary`) to circle/highlight bugs directly on screenshots before saving to MediaStore.
  5. **Perforated Flight Ticket Confirmation** with hardware back-lock (`PopScope`) and an animated auto-redirect sweep back to Screen 2.
- **Hardened Local Backend**: SQLite WAL mode, indexed queries, `export_audit_logs` table, SHA-256 checksum on exported CSV bytes, and CSV formula-injection sanitization (`=`, `+`, `-`, `@`).
- **Biometric / Device PIN Gate** (`local_auth` with `biometricOnly: false` fallback) and granular error states.
- **Automated `bloc_test` + `mocktail` Suite** with GitHub Actions CI.

## Exported CSV Schema

| Device Owner | User Details | Bug/Issue | User Device | Description and Media Links |
| :--- | :--- | :--- | :--- | :--- |
| Owner Name (Email) | Name \| Email \| Contact | `[P1 HIGH] Issue Summary` | Auto-detected Device, OS & Resolution | Full description + MediaStore URIs |

## Quick Setup (Windows / Android Studio)
1. Extract this repository and run `setup_for_android_studio.bat` (generates native Android Gradle files for your local Flutter SDK, configures `FlutterFragmentActivity`, `minSdk = 23`, permissions, runs `flutter pub get`, `flutter analyze`, and `flutter test`).
2. Add your `google-services.json` from Firebase Console into `android/app/google-services.json` (and register your debug SHA-1 fingerprint).
3. Open the folder directly in **Android Studio** and press **Run**.

> See [`DESIGN.md`](./DESIGN.md) for architecture choices, challenges faced, and future roadmap.
