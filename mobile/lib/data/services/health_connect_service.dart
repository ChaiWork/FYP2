import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'package:health/health.dart';
import '../../domain/models/health_models.dart';

/// Raw result returned by [HealthConnectService] from Android Health Connect.
class HealthConnectSyncResult {
  const HealthConnectSyncResult({
    required this.status,
    required this.permissions,
    required this.latestHeartRateBpm,
    required this.latestSpo2Percent,
    required this.todaySteps,
    required this.lastSleepHours,
    required this.stressScore,
    required this.syncedAt,
    this.errorMessage,
  });

  final HealthConnectStatus status;
  final Map<String, bool> permissions;
  final double? latestHeartRateBpm;
  final double? latestSpo2Percent;
  final int? todaySteps;
  final double? lastSleepHours;
  final int? stressScore;
  final DateTime? syncedAt;
  final String? errorMessage;

  bool get hasAnyReading =>
      latestHeartRateBpm != null ||
      latestSpo2Percent != null ||
      todaySteps != null ||
      lastSleepHours != null ||
      stressScore != null;
}

/// Wraps the official Flutter `health` plugin for Android Health Connect (`CB_02_01`).
///
/// Strict honesty rule:
/// - Requests only approved read permissions (Heart Rate, Resting HR, SpO2, Steps, Sleep).
/// - Never fabricates readings when Health Connect is unavailable, denied, or returns 0 records.
class HealthConnectService {
  HealthConnectService({Health? health}) : _health = health ?? Health();

  final Health _health;
  bool _configured = false;

  static const List<HealthDataType> approvedReadTypes = <HealthDataType>[
    HealthDataType.HEART_RATE,
    HealthDataType.RESTING_HEART_RATE,
    HealthDataType.BLOOD_OXYGEN,
    HealthDataType.STEPS,
    HealthDataType.SLEEP_SESSION,
  ];

  static final List<HealthDataAccess> _readOnlyAccess = List.filled(
    approvedReadTypes.length,
    HealthDataAccess.READ,
  );

  bool get _isAndroidRuntime => !kIsWeb && Platform.isAndroid;

  Future<void> _ensureConfigured() async {
    if (_configured || !_isAndroidRuntime) return;
    await _health.configure();
    _configured = true;
  }

  /// Checks whether Android Health Connect is installed and available on this device.
  Future<bool> isAvailable() async {
    if (!_isAndroidRuntime) return false;
    try {
      await _ensureConfigured();
      return await _health.isHealthConnectAvailable();
    } catch (_) {
      return false;
    }
  }

  /// Prompts the Android Health Connect permission sheet for approved read-only types.
  Future<bool> requestApprovedPermissions() async {
    if (!_isAndroidRuntime) return false;
    try {
      await _ensureConfigured();
      final available = await _health.isHealthConnectAvailable();
      if (!available) return false;
      return await _health.requestAuthorization(
        approvedReadTypes,
        permissions: _readOnlyAccess,
      );
    } catch (_) {
      return false;
    }
  }

  /// Reads real wearable records from Android Health Connect over the last 24 hours.
  Future<HealthConnectSyncResult> syncLast24Hours() async {
    if (!_isAndroidRuntime) {
      return const HealthConnectSyncResult(
        status: HealthConnectStatus.unavailable,
        permissions: {
          'Heart Rate & Resting HR': false,
          'Blood Oxygen (SpO2)': false,
          'Daily Steps': false,
          'Sleep Sessions': false,
          'Stress Score (Wearable Bridge)': false,
        },
        latestHeartRateBpm: null,
        latestSpo2Percent: null,
        todaySteps: null,
        lastSleepHours: null,
        stressScore: null,
        syncedAt: null,
        errorMessage:
            'Android Health Connect requires an Android 9.0+ (API 28+) device.',
      );
    }

    try {
      await _ensureConfigured();
      final available = await _health.isHealthConnectAvailable();
      if (!available) {
        return const HealthConnectSyncResult(
          status: HealthConnectStatus.unavailable,
          permissions: {
            'Heart Rate & Resting HR': false,
            'Blood Oxygen (SpO2)': false,
            'Daily Steps': false,
            'Sleep Sessions': false,
            'Stress Score (Wearable Bridge)': false,
          },
          latestHeartRateBpm: null,
          latestSpo2Percent: null,
          todaySteps: null,
          lastSleepHours: null,
          stressScore: null,
          syncedAt: null,
          errorMessage:
              'Android Health Connect is not installed or enabled on this device.',
        );
      }

      final hasPerms = await _health.hasPermissions(
        approvedReadTypes,
        permissions: _readOnlyAccess,
      );

      if (hasPerms != true) {
        return const HealthConnectSyncResult(
          status: HealthConnectStatus.permissionDenied,
          permissions: {
            'Heart Rate & Resting HR': false,
            'Blood Oxygen (SpO2)': false,
            'Daily Steps': false,
            'Sleep Sessions': false,
            'Stress Score (Wearable Bridge)': false,
          },
          latestHeartRateBpm: null,
          latestSpo2Percent: null,
          todaySteps: null,
          lastSleepHours: null,
          stressScore: null,
          syncedAt: null,
          errorMessage:
              'Health Connect read permissions have not been granted yet.',
        );
      }

      final now = DateTime.now();
      final yesterday = now.subtract(const Duration(hours: 24));
      final points = await _health.getHealthDataFromTypes(
        types: approvedReadTypes,
        startTime: yesterday,
        endTime: now,
      );

      double? latestHr;
      DateTime? latestHrAt;
      double? latestSpo2;
      DateTime? latestSpo2At;
      double sleepMinutes = 0;

      for (final p in points) {
        final val = p.value;
        if (val is NumericHealthValue) {
          final numVal = val.numericValue.toDouble();
          if (p.type == HealthDataType.RESTING_HEART_RATE ||
              p.type == HealthDataType.HEART_RATE) {
            if (latestHrAt == null || p.dateTo.isAfter(latestHrAt)) {
              latestHr = numVal;
              latestHrAt = p.dateTo;
            }
          } else if (p.type == HealthDataType.BLOOD_OXYGEN) {
            if (latestSpo2At == null || p.dateTo.isAfter(latestSpo2At)) {
              // Health Connect may store SpO2 as 0.97 or 97.0; normalize to 0-100%
              latestSpo2 = numVal <= 1.0 ? numVal * 100.0 : numVal;
              latestSpo2At = p.dateTo;
            }
          } else if (p.type == HealthDataType.SLEEP_SESSION) {
            sleepMinutes += p.dateTo.difference(p.dateFrom).inMinutes;
          }
        }
      }

      final startOfDay = DateTime(now.year, now.month, now.day);
      final steps = await _health.getTotalStepsInInterval(startOfDay, now);

      final permissions = <String, bool>{
        'Heart Rate & Resting HR': true,
        'Blood Oxygen (SpO2)': true,
        'Daily Steps': true,
        'Sleep Sessions': true,
        'Stress Score (Wearable Bridge)': false,
      };

      final hasAny = latestHr != null ||
          latestSpo2 != null ||
          (steps != null && steps > 0) ||
          sleepMinutes > 0;

      return HealthConnectSyncResult(
        status: hasAny
            ? HealthConnectStatus.connected
            : HealthConnectStatus.missingData,
        permissions: permissions,
        latestHeartRateBpm: latestHr,
        latestSpo2Percent: latestSpo2,
        todaySteps: steps,
        lastSleepHours: sleepMinutes > 0 ? sleepMinutes / 60.0 : null,
        stressScore: null, // Not exposed directly by Android Health Connect core API
        syncedAt: now,
        errorMessage: hasAny
            ? null
            : 'Permissions are active, but no wearable records were found in the last 24 hours. Missing data is NOT evidence of health deterioration.',
      );
    } catch (e) {
      return HealthConnectSyncResult(
        status: HealthConnectStatus.staleOffline,
        permissions: const {
          'Heart Rate & Resting HR': false,
          'Blood Oxygen (SpO2)': false,
          'Daily Steps': false,
          'Sleep Sessions': false,
          'Stress Score (Wearable Bridge)': false,
        },
        latestHeartRateBpm: null,
        latestSpo2Percent: null,
        todaySteps: null,
        lastSleepHours: null,
        stressScore: null,
        syncedAt: null,
        errorMessage: 'Unable to read Health Connect right now: $e',
      );
    }
  }
}
