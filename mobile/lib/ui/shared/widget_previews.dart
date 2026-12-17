import 'package:flutter/material.dart';
import 'package:flutter/widget_previews.dart';
import '../../core/theme/carebeacon_theme.dart';
import '../../core/widgets/carebeacon_ai_and_system_widgets.dart';
import '../../core/widgets/carebeacon_health_widgets.dart';
import '../../domain/models/health_models.dart';

/// Interactive Flutter Widget Previews (`flutter-add-widget-preview` skill).
/// Covers normal, elevated, missing, stale, loading, error, and long-text states.

Widget _previewWrap(Widget child) {
  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: CareBeaconTheme.light(useSystemFontsForTest: true),
    home: Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: child,
      ),
    ),
  );
}

@Preview(
  name: 'VitalMetricCard — Normal Reading (SpO2)',
  group: 'CareBeacon Health Cards',
  size: Size(220, 200),
)
Widget previewNormalVitalCard() => _previewWrap(
      VitalMetricCard(
        reading: HealthMetricReading(
          type: HealthMetricType.spo2,
          formattedValue: '98',
          numericValue: 98,
          recordedAt: DateTime(2026, 12, 15, 9, 30),
          baselineComparison: 'Safe (>= 95% floor)',
          isElevated: false,
        ),
      ),
    );

@Preview(
  name: 'VitalMetricCard — Elevated Reading (Resting HR)',
  group: 'CareBeacon Health Cards',
  size: Size(220, 200),
)
Widget previewElevatedVitalCard() => _previewWrap(
      VitalMetricCard(
        reading: HealthMetricReading(
          type: HealthMetricType.heartRate,
          formattedValue: '94',
          numericValue: 94,
          recordedAt: DateTime(2026, 12, 15, 9, 30),
          baselineComparison: '+18 vs 76 bpm 30d avg',
          isElevated: true,
        ),
      ),
    );

@Preview(
  name: 'VitalMetricCard — Missing Reading',
  group: 'CareBeacon Health Cards',
  size: Size(220, 200),
)
Widget previewMissingVitalCard() => _previewWrap(
      const VitalMetricCard(
        reading: HealthMetricReading(
          type: HealthMetricType.stress,
          formattedValue: null,
          numericValue: null,
          recordedAt: null,
          baselineComparison: 'No record today',
          isElevated: false,
          isAvailable: false,
          unavailableReason: 'Not supported by watch model',
        ),
      ),
    );

@Preview(
  name: 'HealthConnectStatusCard — Stale / Watch Offline',
  group: 'CareBeacon Sync & System States',
  size: Size(390, 140),
)
Widget previewStaleWatchCard() => _previewWrap(
      HealthConnectStatusCard(
        snapshot: HealthConnectSnapshot(
          status: HealthConnectStatus.staleOffline,
          deviceName: 'Garmin Venu 3',
          batteryPercent: 8,
          lastSyncedAt: DateTime(2026, 12, 15, 2, 10),
          cachedOfflineDays: 3,
          permissions: const {},
        ),
      ),
    );

@Preview(
  name: 'Loading Skeleton State',
  group: 'CareBeacon Sync & System States',
  size: Size(390, 140),
)
Widget previewLoadingState() => _previewWrap(const LoadingSkeleton(height: 96));

@Preview(
  name: 'Error State — Long Text Wrapping',
  group: 'CareBeacon Sync & System States',
  size: Size(390, 240),
)
Widget previewErrorLongText() => _previewWrap(
      ErrorState(
        title: 'Could Not Synchronize Wearable Telemetry',
        message:
            'Your internet connection dropped while uploading readings. All heart rate, SpO2, and manual home-cuff blood pressure entries remain encrypted in your 7-day local SQLite queue and will auto-sync within 30 seconds once online.',
        onRetry: () {},
      ),
    );
