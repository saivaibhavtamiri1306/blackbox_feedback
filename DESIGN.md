# BLACKBOX // QA OS — Architecture & Design Document

**Author:** T. Sai Vaibhav  
**Tech Stack:** Flutter, `flutter_bloc`, `get_it`, Firebase Auth + Google Sign-In, SQLite (WAL), Android MediaStore (`media_store_plus`), `local_auth`, `device_info_plus`

---

## 1. Architectural & Product Design Choices

### Feature-First Clean Architecture + BLoC
The application separates UI presentation, reactive state machines, and platform infrastructure cleanly across `core/` and `features/`:
- **`AuthBloc`**: Enforces Google Sign-In via Firebase Authentication so only the verified device owner can unlock kiosk mode.
- **`FeedbackBloc`**: Preserves multi-screen draft state across Screens 2, 3, and 4 (including back-navigation form hydration), commits media files and SQLite writes atomically on final submission, and resets state cleanly on Screen 5.
- **`ExportBloc`**: Orchestrates biometric/PIN verification, SQLite queries, RFC-4180 CSV generation, SHA-256 integrity hashing, and export audit logging.

### Dependency Injection (`get_it`)
Infrastructure services (`DatabaseService`, `StorageService`, `BiometricService`, `DeviceInfoService`) are registered as lazy singletons in `service_locator.dart`, while BLoCs are registered as factories. UI widgets remain decoupled from concrete service instances, enabling fast unit tests with `mocktail`.

### Creative UI/UX — Industrial Flight-Recorder Aesthetic
Inspired by hardware instruments (Teenage Engineering / Linear), the app replaces generic white forms with an obsidian dot-matrix canvas (`#09090B`), Signal Orange (`#FF5A1F`) accents, monospace telemetry readouts, a live-updating Carbon Reporter Pass, an **in-app pure-Flutter screenshot annotator** (`CustomPainter` + `RepaintBoundary`), and a notched flight-ticket confirmation screen with an animated auto-reset bar.

### Local Storage, Integrity & Security
- **SQLite WAL Mode** (`PRAGMA journal_mode = WAL`) improves write durability and prevents lock contention during rapid kiosk entries.
- **Android 10–16 Scoped Storage Compliance**: Writes attached media (`Downloads/FeedbackApp/Media`) and CSV files (`Downloads/FeedbackApp`) via Android MediaStore without requesting deprecated legacy storage permissions.
- **Tamper-Evident Export Audit Trail**: Every biometric-approved CSV export hashes the exact written CSV bytes with SHA-256 and logs the hash, row count, filename, and owner email in `export_audit_logs`.
- **CSV Formula Injection Defense**: Sanitizes leading `=`, `+`, `-`, and `@` characters in user-submitted text so exported CSVs open safely in Excel and Google Sheets.

---

## 2. Key Challenges & Solutions

| Challenge | Solution |
| :--- | :--- |
| **Android 13+ Scoped Storage restrictions** | Replaced legacy file paths with Android MediaStore via `media_store_plus` targeting the public `Downloads` directory, with automatic cross-platform fallback on non-Android platforms. |
| **Biometric fallback on PIN-only devices** | Extended `FlutterFragmentActivity`, configured `local_auth` with `biometricOnly: false`, and mapped `PlatformException` codes to actionable states (`notConfigured`, `lockedOut`, `cancelled`). |
| **Pinpointing visual bugs without bloating dependencies** | Built a zero-dependency `ScreenshotAnnotatorScreen` using Flutter's `CustomPainter` and `RepaintBoundary.toImage()` to flatten vector strokes directly onto screenshots before MediaStore persistence. |
| **Kiosk state hygiene & hardware back navigation** | Hydrated form controllers from `FeedbackBloc` on back-navigation during editing, locked Screen 5 with `PopScope(canPop: false)`, and dispatched `ResetFeedbackForm` on auto-redirect. |

---

## 3. Potential Improvements (Given More Time)
1. **Encrypted SQLite at Rest (`sqlcipher_flutter_libs`)**: Encrypt stored PII using keys managed by Android Keystore.
2. **Offline-First Cloud Sync (`workmanager`)**: Queue unsynced local reports to sync securely to Firestore / Cloud Storage once Wi-Fi connectivity returns.
3. **Owner Review Dashboard**: Add a biometric-protected in-app log viewer with severity filters, inline video playback, and date-range CSV export.
4. **Expanded Widget & Golden Tests**: Complement the existing `bloc_test` unit suite with golden UI regression tests across screen densities.
