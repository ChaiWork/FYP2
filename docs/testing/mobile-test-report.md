# CareBeacon Mobile — Test & Build Verification Report

**Project Location:** `D:\codingProject\FYP2\mobile`  
**Flutter Version:** `3.41.6` (stable)  
**Dart SDK Version:** `3.11.4`  
**Android Toolchain:** `compileSdk 36`, `targetSdk 35`, `minSdk 28` (Android 9.0+), Gradle `8.14`, OpenJDK `21` (Android Studio JBR)

---

## 1. Verification Results Summary

| Verification Gate | Command | Result | Evidence |
|---|---|---|---|
| Static Analysis | `dart analyze lib test integration_test` | **PASS (0 issues)** | `No issues found!` across all library, widget test, and integration test files |
| Widget, Responsive & PDF Tests | `flutter test test/carebeacon_widgets_test.dart` | **PASS (11 / 11)** | `00:05 +11: All tests passed!` — covers `StringX`, `NumX`, `VitalMetricCard`, `RiskStatusBanner`, `HealthConnectStatusCard`, `PermissionDeniedState`, `ManualBpScreen` validation, `AlertsAndCaregiverScreen` confirm/undo/pairing, responsive zero-overflow at `412×915`, `390×844`, `360×800`, and valid `%PDF-` bytes from `ClinicPdfService` |
| Visual Validation Golden Capture | `flutter test --update-goldens test/visual_validation_capture_test.dart` | **PASS (7 / 7)** | `00:04 +7: All tests passed!` — generated 7 real 412×915 PNGs in `mobile/test/goldens/` |
| Android Debug APK Build | `flutter build apk --debug --target-platform android-arm64` | **PASS (`BUILD SUCCESSFUL`)** | Built `mobile/build/app/outputs/flutter-apk/app-debug.apk` (`108,780,547 bytes`) compiling `:health`, `:sqflite_android`, `:printing`, `:url_launcher_android`, `:shared_preferences_android`, and `:jni` |
| End-to-End Integration Test Execution on Device | `integration_test/app_test.dart` | **Written & Analyzed (Not Executed on Live Emulator)** | `adb devices` reported 0 running devices/emulators during this session (`Pixel_9_Pro_XL` AVD is installed and ready to run `flutter drive --driver=test_driver/integration_test.dart --target=integration_test/app_test.dart`) |

---

## 2. Known Limitations & Remaining Work

1. **No Live FastAPI Backend Yet:** Because no backend directory exists in `D:\codingProject\FYP2` yet, the mobile app defaults to its clearly labeled `CareBeaconRepository` Demo Mode (`isDemoMode == true`) until `--dart-define=API_BASE_URL=http://10.0.2.2:8000` is supplied. Live endpoints (`/api/v1/auth/login`, `/api/v1/ai/chat`) are wired in `CareBeaconApiService` and never fabricate real server responses when unconfigured.
2. **Physical / Emulator Health Connect Testing:** Real Android Health Connect permissions (`health 13.3.2`) and `MainActivity extends FlutterFragmentActivity` are fully configured and compiled into `app-debug.apk`, but live Health Connect OAuth permission dialog and real smartwatch reading retrieval must be tested on an Android 9.0+ physical phone or the `Pixel_9_Pro_XL` emulator with Health Connect enabled.
3. **PDF Unicode Note:** Built-in Helvetica PDF font logged a single en-dash warning during PDF test output (`–`); replacing remaining en-dashes in `baselineComparison` strings or bundling a TTF font resolves this completely.
4. **Optional Post-Audit Polish Plans:** 7 non-blocking UX improvements identified by the read-only `/flutter-improve-design` audit are ready for execution in a fresh session under `docs/improvements/design/implementation-plans/`.
