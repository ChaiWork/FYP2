# CareBeacon Mobile — Android Health Connect Integration Guide

**Package:** `health: ^13.2.1` (resolved `13.3.2`)  
**Minimum Android Requirement:** Android 9.0 (API Level 28) (`minSdk = 28`, `compileSdk = 36`, `targetSdk = 35`)  
**Activity Class:** `MainActivity extends FlutterFragmentActivity` (required for Health Connect `PermissionController` activity-result contract)

---

## 1. Declared Android Manifest Permissions (`CB_02_01`)

Only approved physiological and activity read permissions are declared in `mobile/android/app/src/main/AndroidManifest.xml`:

- `android.permission.health.READ_HEART_RATE`
- `android.permission.health.READ_RESTING_HEART_RATE`
- `android.permission.health.READ_OXYGEN_SATURATION`
- `android.permission.health.READ_STEPS`
- `android.permission.health.READ_SLEEP`
- `android.permission.health.READ_HEART_RATE_VARIABILITY`
- `android.permission.ACTIVITY_RECOGNITION`

Also configured:
- `<queries><package android:name="com.google.android.apps.healthdata" /></queries>`
- Android 9–13 permission rationale `<intent-filter>` (`androidx.health.ACTION_SHOW_PERMISSIONS_RATIONALE`)
- Android 14+ (API 34+) `<activity-alias android:name="ViewPermissionUsageActivity">` (`android.intent.action.VIEW_PERMISSION_USAGE`)

---

## 2. Runtime Behaviour & Honesty Guarantees

1. **Availability Check:** `HealthConnectService.isAvailable()` checks `Health().isHealthConnectAvailable()` before requesting permissions.
2. **Permission Request:** `requestApprovedPermissions()` requests strictly `HealthDataAccess.READ` for the approved types.
3. **Zero Fabricated Readings:** If Health Connect is unavailable, permissions are denied, or 0 records are returned in the 24-hour window, CareBeacon returns `HealthConnectStatus.unavailable`, `permissionDenied`, or `missingData` honestly—never fabricating fake readings.
4. **Missing Data vs. Deterioration:** `MissingDataCard` explicitly clarifies that missing watch metrics (e.g., Stress or SpO2 unsupported by a watch model) are NOT evidence of clinical deterioration.
5. **Optional ECG (`CB_02_04`):** Shown strictly as an optional hardware-dependent future extension noting that single-lead watch ECG does not replace a clinical 12-lead ECG.
6. **Offline Local Cache (`NFR 3.2`):** `LocalTelemetryCacheService` uses `sqflite` (`carebeacon_offline_cache.db`) to persist manual home-cuff BP and telemetry locally when offline.
