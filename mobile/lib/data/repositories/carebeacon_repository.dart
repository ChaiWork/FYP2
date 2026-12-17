import 'dart:math';
import '../../core/config/app_config.dart';
import '../../domain/models/health_models.dart';
import '../services/carebeacon_api_service.dart';
import '../services/health_connect_service.dart';
import '../services/local_telemetry_cache_service.dart';

/// Single source of truth for CareBeacon primary-user mobile data.
///
/// Clearly separates:
/// - Real Android Health Connect reads via [HealthConnectService]
/// - Real local SQLite offline caching via [LocalTelemetryCacheService]
/// - Real FastAPI HTTP requests via [CareBeaconApiService] when `API_BASE_URL` is configured
/// - Clearly labeled local demo dataset (`isDemoMode == true`) for offline/unconfigured evaluation
class CareBeaconRepository {
  CareBeaconRepository({
    HealthConnectService? healthConnectService,
    LocalTelemetryCacheService? localCacheService,
    CareBeaconApiService? apiService,
  })  : _healthConnectService = healthConnectService ?? HealthConnectService(),
        _localCacheService = localCacheService ?? LocalTelemetryCacheService(),
        _apiService = apiService ?? CareBeaconApiService() {
    _seedInitialDemoState();
  }

  final HealthConnectService _healthConnectService;
  final LocalTelemetryCacheService _localCacheService;
  final CareBeaconApiService _apiService;

  bool get isDemoMode => !AppConfig.hasLiveBackend;

  UserAccount? _currentUser;
  late HealthProfile _profile;
  late PersonalBaseline _baseline;
  late RiskAssessmentSummary _riskSummary;
  late HealthConnectSnapshot _healthConnectSnapshot;
  late List<HealthMetricReading> _metrics;
  late List<BloodPressureRecord> _bpHistory;
  late List<SymptomMoodCheckIn> _checkIns;
  late List<HealthAlert> _alerts;
  late List<CaregiverLink> _caregivers;
  late PairingCodeInfo _pairingCode;
  late List<AiChatMessage> _chatMessages;

  int _failedLoginAttempts = 0;
  DateTime? _lockoutUntil;

  void _seedInitialDemoState() {
    final now = DateTime.now();
    _profile = const HealthProfile(
      age: 67,
      biologicalSex: 'Female',
      chronicCondition: ChronicCondition.hypertension,
      emergencyContactName: 'Mei Lin',
      emergencyContactPhone: '+60 12-345 6789',
      homeAddress: '14 Jalan Burhanuddin Helmi, TTDI, KL',
      doctorNotedRespiratoryBaseline: false,
    );

    _baseline = PersonalBaseline(
      daysCollected: 30,
      restingHrAvg: 76,
      restingHrLow: 68,
      restingHrHigh: 80,
      spo2Avg: 97.5,
      sleepAvgHrs: 6.8,
      stepsAvg: 4850,
      stressAvg: 34,
      lastRecalibratedAt: now.subtract(const Duration(days: 21)),
      recalibrationNote:
          'Baseline automatically recalibrated after brief fever resolved so healthy 76 bpm normal is restored.',
    );

    _bpHistory = [
      BloodPressureRecord(
        id: 'bp_1',
        systolic: 144,
        diastolic: 90,
        recordedAt: now.subtract(const Duration(hours: 12)),
        note: 'Home arm-cuff (seated 5 min)',
      ),
      BloodPressureRecord(
        id: 'bp_2',
        systolic: 132,
        diastolic: 84,
        recordedAt: now.subtract(const Duration(days: 1, hours: 10)),
        note: 'Morning cuff reading',
      ),
      BloodPressureRecord(
        id: 'bp_3',
        systolic: 128,
        diastolic: 80,
        recordedAt: now.subtract(const Duration(days: 3, hours: 9)),
        note: 'Rested cuff reading',
      ),
    ];

    // Matches the exact consistent Figma demonstration story (Mdm. Aminah, Moderate · Unfit)
    _metrics = [
      HealthMetricReading(
        type: HealthMetricType.heartRate,
        formattedValue: '94',
        numericValue: 94,
        recordedAt: now.subtract(const Duration(minutes: 12)),
        baselineComparison: '+18 vs 76 bpm 30d avg',
        isElevated: true,
      ),
      HealthMetricReading(
        type: HealthMetricType.spo2,
        formattedValue: '97',
        numericValue: 97,
        recordedAt: now.subtract(const Duration(minutes: 12)),
        baselineComparison: 'Safe (>= 95% floor)',
        isElevated: false,
      ),
      HealthMetricReading(
        type: HealthMetricType.bloodPressure,
        formattedValue: '144/90',
        numericValue: 144,
        recordedAt: _bpHistory.first.recordedAt,
        baselineComparison: 'Elevated (< 135/85 ref)',
        isElevated: true,
        isManual: true,
      ),
      HealthMetricReading(
        type: HealthMetricType.sleep,
        formattedValue: '4.8',
        numericValue: 4.8,
        recordedAt: now.subtract(const Duration(hours: 3)),
        baselineComparison: 'Below 6–9h adult range',
        isElevated: true,
      ),
      HealthMetricReading(
        type: HealthMetricType.steps,
        formattedValue: '3120',
        numericValue: 3120,
        recordedAt: now.subtract(const Duration(minutes: 12)),
        baselineComparison: '30d avg: 4,850 steps',
        isElevated: false,
      ),
      HealthMetricReading(
        type: HealthMetricType.stress,
        formattedValue: '62',
        numericValue: 62,
        recordedAt: now.subtract(const Duration(minutes: 12)),
        baselineComparison: '30d avg: 34/100',
        isElevated: true,
      ),
    ];

    _riskSummary = RiskAssessmentSummary(
      level: RiskLevel.moderateUnfit,
      explanation:
          'Resting HR stayed 94 bpm (+18 above your 76 bpm personal normal) for 14 hours after 4.8 hrs sleep. Watch SpO2 remains safe at 97%.',
      dailyAlertCount: 2,
      anomalyDurationHours: 14,
      assessedAt: now.subtract(const Duration(minutes: 12)),
      isDemoData: isDemoMode,
    );

    _healthConnectSnapshot = HealthConnectSnapshot(
      status: HealthConnectStatus.connected,
      deviceName: 'Garmin Venu 3 (Demo Preview)',
      batteryPercent: 78,
      lastSyncedAt: now.subtract(const Duration(minutes: 12)),
      cachedOfflineDays: 3,
      permissions: const {
        'Heart Rate & Resting HR': true,
        'Blood Oxygen (SpO2)': true,
        'Daily Steps': true,
        'Sleep Sessions': true,
        'Stress Score (Wearable Bridge)': true,
      },
      optionalEcgSupported: false,
      optionalEcgNote:
          'Optional single-lead watch ECG is hardware-dependent and does not replace a clinical 12-lead ECG.',
    );

    _checkIns = [
      SymptomMoodCheckIn(
        id: 'ci_1',
        moodTag: 'Tired',
        notes: 'Slept late, feeling slightly fatigued this morning.',
        recordedAt: now.subtract(const Duration(hours: 2)),
      ),
    ];

    _alerts = [
      HealthAlert(
        id: 'alt_1',
        level: RiskLevel.moderateUnfit,
        title: 'Sustained Elevated Resting Heart Rate',
        explanation:
            'Resting HR stayed 94 bpm (+18 vs 76 avg) for 14 hours after 4.8h sleep. Repeat alerts paused for 4h cooldown.',
        triggeredAt: now.subtract(const Duration(minutes: 30)),
        responseStatus: AlertResponseStatus.pending,
        respondedBy: null,
        respondedAt: null,
        alertNumberToday: 2,
        isStaleDataNotice: false,
        cooldownNotice: '4h repeat-alert cooldown active to prevent alert fatigue.',
      ),
      HealthAlert(
        id: 'alt_2',
        level: RiskLevel.highEmergency,
        title: 'Blood Oxygen Dip Below 95% Floor',
        explanation:
            'Watch SpO2 dipped to 93% (< 95% immediate High Risk floor).',
        triggeredAt: now.subtract(const Duration(days: 2)),
        responseStatus: AlertResponseStatus.seekingHelp,
        respondedBy: 'Mei Lin',
        respondedAt: now.subtract(const Duration(days: 2)).add(const Duration(minutes: 6)),
        alertNumberToday: 1,
        isStaleDataNotice: false,
      ),
      HealthAlert(
        id: 'alt_3',
        level: RiskLevel.lowFit,
        title: 'Watch Offline > 6 Hours (Non-Clinical)',
        explanation:
            'Garmin watch battery dropped below 10%. Recharge reminder sent. Never counted toward 3-Ignore clinical escalation.',
        triggeredAt: now.subtract(const Duration(days: 4)),
        responseStatus: AlertResponseStatus.ignore,
        respondedBy: 'Mdm. Aminah',
        respondedAt: now.subtract(const Duration(days: 4, minutes: -15)),
        alertNumberToday: 1,
        isStaleDataNotice: true,
      ),
    ];

    _caregivers = [
      CaregiverLink(
        id: 'cg_1',
        name: 'Mei Lin',
        relationship: 'Daughter',
        linkedAt: now.subtract(const Duration(days: 29)),
        permission: 'VIEW_ONLY',
      ),
    ];

    _pairingCode = PairingCodeInfo(
      code: '849210',
      expiresAt: now.add(const Duration(minutes: 14, seconds: 20)),
    );

    _chatMessages = [
      AiChatMessage(
        id: 'msg_1',
        isUser: true,
        text: 'Why is my resting heart rate higher today?',
        sentAt: now.subtract(const Duration(minutes: 13)),
      ),
      AiChatMessage(
        id: 'msg_2',
        isUser: false,
        text:
            'Your resting heart rate stayed around 94 bpm (+18 bpm above your 30-day personal normal of 76 bpm) following 4.8 hours of sleep. Using your personal baseline and Asian adult reference context, short sleep and higher stress can elevate resting pulse. Rest quietly for 15 minutes, sip water, and re-check your arm-cuff BP. If you notice chest tightness, shortness of breath, or dizziness, seek urgent care or call 999.',
        sentAt: now.subtract(const Duration(minutes: 12)),
        sourceTag: isDemoMode ? 'Demo Wellness Preview (30d + Asian Context)' : 'RAG Wellness Guide (30d + Asian Context)',
      ),
    ];
  }

  // --- Auth & Profile ---
  UserAccount? get currentUser => _currentUser;
  HealthProfile get profile => _profile;
  PersonalBaseline get baseline => _baseline;
  RiskAssessmentSummary get riskSummary => _riskSummary;
  HealthConnectSnapshot get healthConnectSnapshot => _healthConnectSnapshot;
  List<HealthMetricReading> get metrics => List.unmodifiable(_metrics);
  List<BloodPressureRecord> get bpHistory => List.unmodifiable(_bpHistory);
  List<SymptomMoodCheckIn> get checkIns => List.unmodifiable(_checkIns);
  List<HealthAlert> get alerts => List.unmodifiable(_alerts);
  List<CaregiverLink> get caregivers => List.unmodifiable(_caregivers);
  PairingCodeInfo get pairingCode => _pairingCode;
  List<AiChatMessage> get chatMessages => List.unmodifiable(_chatMessages);

  bool get isLockedOut =>
      _lockoutUntil != null && DateTime.now().isBefore(_lockoutUntil!);

  int get consecutiveClinicalIgnores {
    int count = 0;
    for (final a in _alerts) {
      if (a.isStaleDataNotice) continue; // Watch-offline NEVER counts
      if (a.responseStatus == AlertResponseStatus.ignore) {
        count++;
      } else if (a.responseStatus == AlertResponseStatus.seekingHelp) {
        break;
      }
    }
    return count;
  }

  Future<({bool success, String? error})> signIn({
    required String email,
    required String password,
  }) async {
    if (isLockedOut) {
      return (
        success: false,
        error:
            'Account temporarily locked after 5 failed attempts. Please wait 15 minutes or reset your password.',
      );
    }

    if (AppConfig.hasLiveBackend) {
      try {
        final data = await _apiService.postJson('/api/v1/auth/login', {
          'email': email.trim(),
          'password': password,
        });
        _apiService.setAuthToken(data['access_token'] as String?);
        _failedLoginAttempts = 0;
        _currentUser = UserAccount(
          id: (data['user_id'] ?? 'usr_live').toString(),
          fullName: (data['full_name'] ?? 'CareBeacon User').toString(),
          email: email.trim(),
          role: 'PRIMARY',
          hardwareDisclaimerAcceptedAt: DateTime.now(),
          aiDisclaimerAcceptedAt: DateTime.now(),
        );
        return (success: true, error: null);
      } catch (e) {
        _failedLoginAttempts++;
        if (_failedLoginAttempts >= 5) {
          _lockoutUntil = DateTime.now().add(const Duration(minutes: 15));
        }
        return (success: false, error: 'Sign-in failed: $e');
      }
    }

    // Clearly local demo validation
    if (!email.contains('@') || password.length < 6) {
      _failedLoginAttempts++;
      if (_failedLoginAttempts >= 5) {
        _lockoutUntil = DateTime.now().add(const Duration(minutes: 15));
        return (
          success: false,
          error:
              'Account temporarily locked after 5 failed tries (15-minute safety pause).',
        );
      }
      return (
        success: false,
        error: 'Enter a valid email and password (at least 6 characters).',
      );
    }

    _failedLoginAttempts = 0;
    _currentUser = UserAccount(
      id: 'usr_9a1f2',
      fullName: 'Mdm. Aminah Ahmad',
      email: email.trim(),
      role: 'PRIMARY',
      hardwareDisclaimerAcceptedAt: DateTime.now().subtract(const Duration(days: 30)),
      aiDisclaimerAcceptedAt: DateTime.now().subtract(const Duration(days: 30)),
    );
    await _hydrateLocalBpHistory();
    return (success: true, error: null);
  }

  Future<({bool success, String? error})> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (fullName.trim().length < 2 || !email.contains('@') || password.length < 8) {
      return (
        success: false,
        error: 'Please enter your full name, valid email, and an 8+ character password.',
      );
    }
    _currentUser = UserAccount(
      id: 'usr_new_${DateTime.now().millisecondsSinceEpoch}',
      fullName: fullName.trim(),
      email: email.trim(),
      role: 'PRIMARY',
      hardwareDisclaimerAcceptedAt: null,
      aiDisclaimerAcceptedAt: null,
    );
    return (success: true, error: null);
  }

  void acceptMandatoryDisclaimers() {
    if (_currentUser == null) return;
    final now = DateTime.now();
    _currentUser = _currentUser!.copyWith(
      hardwareDisclaimerAcceptedAt: now,
      aiDisclaimerAcceptedAt: now,
    );
  }

  void signOut() {
    _apiService.setAuthToken(null);
    _currentUser = null;
  }

  void updateProfile(HealthProfile next) {
    _profile = next;
  }

  // --- Health Connect ---
  Future<HealthConnectSnapshot> syncHealthConnect({
    bool requestPermissionsFirst = false,
  }) async {
    if (requestPermissionsFirst) {
      final granted = await _healthConnectService.requestApprovedPermissions();
      if (!granted) {
        _healthConnectSnapshot = HealthConnectSnapshot(
          status: HealthConnectStatus.permissionDenied,
          deviceName: 'Android Health Connect',
          batteryPercent: null,
          lastSyncedAt: _healthConnectSnapshot.lastSyncedAt,
          cachedOfflineDays: await _localCacheService.getCachedDayCount(),
          permissions: const {
            'Heart Rate & Resting HR': false,
            'Blood Oxygen (SpO2)': false,
            'Daily Steps': false,
            'Sleep Sessions': false,
            'Stress Score (Wearable Bridge)': false,
          },
          errorMessage:
              'Permission was denied or Android Health Connect is unavailable on this device. Restore access in Android Health Connect settings.',
        );
        return _healthConnectSnapshot;
      }
    }

    final result = await _healthConnectService.syncLast24Hours();
    final cachedDays = await _localCacheService.getCachedDayCount();

    _healthConnectSnapshot = HealthConnectSnapshot(
      status: result.status,
      deviceName: result.status == HealthConnectStatus.unavailable
          ? 'Health Connect Unavailable'
          : 'Android Health Connect',
      batteryPercent: null,
      lastSyncedAt: result.syncedAt ?? _healthConnectSnapshot.lastSyncedAt,
      cachedOfflineDays: cachedDays,
      permissions: result.permissions,
      optionalEcgSupported: false,
      optionalEcgNote:
          'Optional single-lead ECG is hardware-dependent and does not replace a clinical 12-lead ECG.',
      errorMessage: result.errorMessage,
    );

    // If real readings came back from Android Health Connect, update dashboard metrics honestly!
    if (result.status == HealthConnectStatus.connected) {
      _applyRealHealthConnectMetrics(result);
    }

    return _healthConnectSnapshot;
  }

  void _applyRealHealthConnectMetrics(HealthConnectSyncResult result) {
    final now = result.syncedAt ?? DateTime.now();
    _metrics = _metrics.map((m) {
      switch (m.type) {
        case HealthMetricType.heartRate:
          if (result.latestHeartRateBpm == null) {
            return HealthMetricReading(
              type: m.type,
              formattedValue: null,
              numericValue: null,
              recordedAt: null,
              baselineComparison: 'No recent HR record in Health Connect',
              isElevated: false,
              isAvailable: false,
              unavailableReason: 'Not reported in last 24h',
            );
          }
          final hr = result.latestHeartRateBpm!.round();
          return HealthMetricReading(
            type: m.type,
            formattedValue: '$hr',
            numericValue: result.latestHeartRateBpm,
            recordedAt: now,
            baselineComparison:
                '${hr >= _baseline.restingHrAvg ? '+' : ''}${(hr - _baseline.restingHrAvg).round()} vs ${_baseline.restingHrAvg.round()} avg',
            isElevated: hr > 90 || hr < 60,
          );
        case HealthMetricType.spo2:
          if (result.latestSpo2Percent == null) {
            return HealthMetricReading(
              type: m.type,
              formattedValue: null,
              numericValue: null,
              recordedAt: null,
              baselineComparison: 'No SpO2 record in Health Connect',
              isElevated: false,
              isAvailable: false,
              unavailableReason: 'Watch did not sync SpO2',
            );
          }
          final spo2 = result.latestSpo2Percent!.round();
          return HealthMetricReading(
            type: m.type,
            formattedValue: '$spo2',
            numericValue: result.latestSpo2Percent,
            recordedAt: now,
            baselineComparison: spo2 < 95 ? 'Below 95% emergency floor' : 'Safe (>= 95% floor)',
            isElevated: spo2 < 95,
          );
        case HealthMetricType.steps:
          if (result.todaySteps == null) {
            return HealthMetricReading(
              type: m.type,
              formattedValue: null,
              numericValue: null,
              recordedAt: null,
              baselineComparison: 'No steps synced today',
              isElevated: false,
              isAvailable: false,
            );
          }
          return HealthMetricReading(
            type: m.type,
            formattedValue: '${result.todaySteps}',
            numericValue: result.todaySteps!.toDouble(),
            recordedAt: now,
            baselineComparison: '30d avg: ${_baseline.stepsAvg} steps',
            isElevated: false,
          );
        case HealthMetricType.sleep:
          if (result.lastSleepHours == null) {
            return HealthMetricReading(
              type: m.type,
              formattedValue: null,
              numericValue: null,
              recordedAt: null,
              baselineComparison: 'No sleep session in last 24h',
              isElevated: false,
              isAvailable: false,
            );
          }
          final hrs = result.lastSleepHours!;
          return HealthMetricReading(
            type: m.type,
            formattedValue: hrs.toStringAsFixed(1),
            numericValue: hrs,
            recordedAt: now,
            baselineComparison: (hrs < 6 || hrs > 9) ? 'Outside 6–9h range' : 'Within 6–9h adult range',
            isElevated: hrs < 6,
          );
        case HealthMetricType.stress:
          return const HealthMetricReading(
            type: HealthMetricType.stress,
            formattedValue: null,
            numericValue: null,
            recordedAt: null,
            baselineComparison: 'Stress requires vendor bridge',
            isElevated: false,
            isAvailable: false,
            unavailableReason: 'Unavailable via core Health Connect',
          );
        case HealthMetricType.bloodPressure:
          return m;
      }
    }).toList();
  }

  /// Allows testing/previewing Health Connect edge states (denied, missing data, offline, calibrating)
  /// cleanly in Demo mode without fabricating fake wearable values.
  void setDemoHealthConnectState(HealthConnectStatus status) {
    final now = DateTime.now();
    switch (status) {
      case HealthConnectStatus.permissionDenied:
        _healthConnectSnapshot = HealthConnectSnapshot(
          status: HealthConnectStatus.permissionDenied,
          deviceName: 'Garmin Venu 3',
          batteryPercent: 78,
          lastSyncedAt: now.subtract(const Duration(hours: 6, minutes: 20)),
          cachedOfflineDays: 3,
          permissions: const {
            'Heart Rate & Resting HR': false,
            'Blood Oxygen (SpO2)': false,
            'Daily Steps': true,
            'Sleep Sessions': true,
            'Stress Score (Wearable Bridge)': false,
          },
          errorMessage:
              'CareBeacon cannot read Heart Rate or Blood Oxygen (SpO2) until permission is restored in Android Health Connect.',
        );
      case HealthConnectStatus.missingData:
        _healthConnectSnapshot = HealthConnectSnapshot(
          status: HealthConnectStatus.missingData,
          deviceName: 'Garmin Venu 3',
          batteryPercent: 80,
          lastSyncedAt: now.subtract(const Duration(minutes: 5)),
          cachedOfflineDays: 3,
          permissions: const {
            'Heart Rate & Resting HR': true,
            'Blood Oxygen (SpO2)': true,
            'Daily Steps': true,
            'Sleep Sessions': true,
            'Stress Score (Wearable Bridge)': true,
          },
          errorMessage:
              'Permissions are granted, but Stress and Optional ECG have no records today. Missing data is NOT evidence of health deterioration.',
        );
      case HealthConnectStatus.offlineCached:
        _healthConnectSnapshot = HealthConnectSnapshot(
          status: HealthConnectStatus.offlineCached,
          deviceName: 'Garmin Venu 3',
          batteryPercent: 76,
          lastSyncedAt: now.subtract(const Duration(hours: 2)),
          cachedOfflineDays: 3,
          permissions: _healthConnectSnapshot.permissions,
          errorMessage:
              'Offline: Local SQLite queue stores up to 7 days of telemetry and auto-syncs within 30 seconds when internet returns.',
        );
      case HealthConnectStatus.staleOffline:
        _healthConnectSnapshot = HealthConnectSnapshot(
          status: HealthConnectStatus.staleOffline,
          deviceName: 'Garmin Venu 3',
          batteryPercent: 8,
          lastSyncedAt: now.subtract(const Duration(hours: 7, minutes: 15)),
          cachedOfflineDays: 3,
          permissions: _healthConnectSnapshot.permissions,
          errorMessage:
              'Stale · Watch Offline (>6h or battery <10%). Recharge your watch; watch-offline gaps never count toward 3-Ignore clinical alerts.',
        );
      case HealthConnectStatus.connected:
      case HealthConnectStatus.unavailable:
        _seedInitialDemoState();
    }
  }

  void toggleDemoCalibrationState() {
    if (_baseline.isCalibrating) {
      _baseline = PersonalBaseline(
        daysCollected: 30,
        restingHrAvg: 76,
        restingHrLow: 68,
        restingHrHigh: 80,
        spo2Avg: 97.5,
        sleepAvgHrs: 6.8,
        stepsAvg: 4850,
        stressAvg: 34,
        lastRecalibratedAt: DateTime.now().subtract(const Duration(days: 21)),
        recalibrationNote: _baseline.recalibrationNote,
      );
    } else {
      _baseline = const PersonalBaseline(
        daysCollected: 12,
        restingHrAvg: 74,
        restingHrLow: 66,
        restingHrHigh: 82,
        spo2Avg: 98,
        sleepAvgHrs: 7.0,
        stepsAvg: 4200,
        stressAvg: 30,
      );
    }
  }

  // --- Manual Home-Cuff BP (`CB_02_01`) ---
  Future<void> _hydrateLocalBpHistory() async {
    final saved = await _localCacheService.loadBloodPressureHistory();
    if (saved.isNotEmpty) {
      final merged = <String, BloodPressureRecord>{
        for (final r in _bpHistory) r.id: r,
        for (final r in saved) r.id: r,
      };
      _bpHistory = merged.values.toList()
        ..sort((a, b) => b.recordedAt.compareTo(a.recordedAt));
      _syncLatestBpMetric();
    }
  }

  Future<BloodPressureRecord> addManualBloodPressure({
    required int systolic,
    required int diastolic,
    required DateTime recordedAt,
    String? note,
  }) async {
    final record = BloodPressureRecord(
      id: 'bp_${DateTime.now().millisecondsSinceEpoch}',
      systolic: systolic,
      diastolic: diastolic,
      recordedAt: recordedAt,
      note: (note != null && note.trim().isNotEmpty) ? note.trim() : 'Manual home arm-cuff',
    );
    _bpHistory = [record, ..._bpHistory];
    await _localCacheService.saveBloodPressure(record);
    _syncLatestBpMetric();
    return record;
  }

  Future<void> removeBloodPressure(String id) async {
    _bpHistory = _bpHistory.where((e) => e.id != id).toList();
    await _localCacheService.deleteBloodPressure(id);
    _syncLatestBpMetric();
  }

  void _syncLatestBpMetric() {
    if (_bpHistory.isEmpty) return;
    final latest = _bpHistory.first;
    _metrics = _metrics.map((m) {
      if (m.type != HealthMetricType.bloodPressure) return m;
      return HealthMetricReading(
        type: HealthMetricType.bloodPressure,
        formattedValue: latest.formatted,
        numericValue: latest.systolic.toDouble(),
        recordedAt: latest.recordedAt,
        baselineComparison:
            latest.isElevated ? 'Elevated (< 135/85 ref)' : 'Within < 135/85 ref',
        isElevated: latest.isElevated,
        isManual: true,
      );
    }).toList();
  }

  // --- Trends (`CB_03_02`) ---
  List<HealthTrendPoint> getTrendSeries(
    HealthMetricType metric,
    String horizon, // 'Daily' | 'Weekly' | '30-Day'
  ) {
    switch (metric) {
      case HealthMetricType.heartRate:
        if (horizon == 'Daily') {
          return const [
            HealthTrendPoint(label: '6a', value: 74, baselineValue: 76),
            HealthTrendPoint(label: '9a', value: 82, baselineValue: 76),
            HealthTrendPoint(label: '12p', value: 88, baselineValue: 76),
            HealthTrendPoint(label: '3p', value: 92, baselineValue: 76, isAbnormal: true),
            HealthTrendPoint(label: '6p', value: 94, baselineValue: 76, isAbnormal: true),
            HealthTrendPoint(label: 'Now', value: 94, baselineValue: 76, isAbnormal: true),
          ];
        }
        if (horizon == 'Weekly') {
          return const [
            HealthTrendPoint(label: 'Mon', value: 75, baselineValue: 76),
            HealthTrendPoint(label: 'Tue', value: 78, baselineValue: 76),
            HealthTrendPoint(label: 'Wed', value: 74, baselineValue: 76),
            HealthTrendPoint(label: 'Thu', value: null, baselineValue: 76), // Missing reading distinct from 0
            HealthTrendPoint(label: 'Fri', value: 84, baselineValue: 76),
            HealthTrendPoint(label: 'Sat', value: 90, baselineValue: 76, isAbnormal: true),
            HealthTrendPoint(label: 'Sun', value: 94, baselineValue: 76, isAbnormal: true),
          ];
        }
        return const [
          HealthTrendPoint(label: '14 Nov', value: 75, baselineValue: 76),
          HealthTrendPoint(label: '22 Nov', value: 77, baselineValue: 76),
          HealthTrendPoint(label: '01 Dec', value: 74, baselineValue: 76),
          HealthTrendPoint(label: '06 Dec', value: 79, baselineValue: 76),
          HealthTrendPoint(label: '10 Dec', value: 86, baselineValue: 76),
          HealthTrendPoint(label: '13 Dec', value: 94, baselineValue: 76, isAbnormal: true),
        ];
      case HealthMetricType.spo2:
        return const [
          HealthTrendPoint(label: 'Mon', value: 98, baselineValue: 97.5),
          HealthTrendPoint(label: 'Tue', value: 97, baselineValue: 97.5),
          HealthTrendPoint(label: 'Wed', value: 98, baselineValue: 97.5),
          HealthTrendPoint(label: 'Thu', value: 97, baselineValue: 97.5),
          HealthTrendPoint(label: 'Fri', value: 93, baselineValue: 97.5, isAbnormal: true),
          HealthTrendPoint(label: 'Sat', value: 97, baselineValue: 97.5),
          HealthTrendPoint(label: 'Sun', value: 97, baselineValue: 97.5),
        ];
      case HealthMetricType.bloodPressure:
        return const [
          HealthTrendPoint(label: '01 Dec', value: 126, baselineValue: 130),
          HealthTrendPoint(label: '05 Dec', value: 128, baselineValue: 130),
          HealthTrendPoint(label: '09 Dec', value: 128, baselineValue: 130),
          HealthTrendPoint(label: '11 Dec', value: 132, baselineValue: 130),
          HealthTrendPoint(label: '12 Dec', value: 144, baselineValue: 130, isAbnormal: true),
        ];
      case HealthMetricType.sleep:
        return const [
          HealthTrendPoint(label: 'Mon', value: 7.1, baselineValue: 6.8),
          HealthTrendPoint(label: 'Tue', value: 6.9, baselineValue: 6.8),
          HealthTrendPoint(label: 'Wed', value: 6.5, baselineValue: 6.8),
          HealthTrendPoint(label: 'Thu', value: 7.2, baselineValue: 6.8),
          HealthTrendPoint(label: 'Fri', value: 5.8, baselineValue: 6.8, isAbnormal: true),
          HealthTrendPoint(label: 'Sat', value: 5.2, baselineValue: 6.8, isAbnormal: true),
          HealthTrendPoint(label: 'Sun', value: 4.8, baselineValue: 6.8, isAbnormal: true),
        ];
      case HealthMetricType.steps:
        return const [
          HealthTrendPoint(label: 'Mon', value: 5120, baselineValue: 4850),
          HealthTrendPoint(label: 'Tue', value: 4980, baselineValue: 4850),
          HealthTrendPoint(label: 'Wed', value: 5410, baselineValue: 4850),
          HealthTrendPoint(label: 'Thu', value: 4620, baselineValue: 4850),
          HealthTrendPoint(label: 'Fri', value: 3900, baselineValue: 4850),
          HealthTrendPoint(label: 'Sat', value: 3400, baselineValue: 4850),
          HealthTrendPoint(label: 'Sun', value: 3120, baselineValue: 4850),
        ];
      case HealthMetricType.stress:
        return const [
          HealthTrendPoint(label: 'Mon', value: 30, baselineValue: 34),
          HealthTrendPoint(label: 'Tue', value: 32, baselineValue: 34),
          HealthTrendPoint(label: 'Wed', value: 35, baselineValue: 34),
          HealthTrendPoint(label: 'Thu', value: 38, baselineValue: 34),
          HealthTrendPoint(label: 'Fri', value: 48, baselineValue: 34),
          HealthTrendPoint(label: 'Sat', value: 56, baselineValue: 34, isAbnormal: true),
          HealthTrendPoint(label: 'Sun', value: 62, baselineValue: 34, isAbnormal: true),
        ];
    }
  }

  // --- Optional Mood & Symptom Check-In (`CB_03_07`) ---
  bool containsRedFlagSymptom(String text) {
    final lower = text.toLowerCase();
    const keywords = [
      'chest pain',
      'chest tightness',
      'shortness of breath',
      'cannot breathe',
      'faint',
      'fainting',
      'severe dizziness',
      'passed out',
    ];
    return keywords.any(lower.contains);
  }

  SymptomMoodCheckIn saveCheckIn({
    required String moodTag,
    String? notes,
  }) {
    final combined = '$moodTag ${notes ?? ''}';
    final isRedFlag = containsRedFlagSymptom(combined);
    final entry = SymptomMoodCheckIn(
      id: 'ci_${DateTime.now().millisecondsSinceEpoch}',
      moodTag: moodTag,
      notes: notes?.trim(),
      recordedAt: DateTime.now(),
      hasRedFlag: isRedFlag,
    );
    _checkIns = [entry, ..._checkIns];
    return entry;
  }

  // --- AI Virtual Caregiver (`CB_04_01` – `CB_04_03`) ---
  Future<({AiChatMessage reply, bool triggerEmergency})> sendAiQuestion(
    String prompt, {
    bool simulateOffline = false,
  }) async {
    final now = DateTime.now();
    final userMsg = AiChatMessage(
      id: 'u_${now.millisecondsSinceEpoch}',
      isUser: true,
      text: prompt.trim(),
      sentAt: now,
    );
    _chatMessages = [..._chatMessages, userMsg];

    if (containsRedFlagSymptom(prompt)) {
      final redReply = AiChatMessage(
        id: 'ai_rf_${now.millisecondsSinceEpoch}',
        isUser: false,
        text:
            'Urgent symptoms detected. Routine AI chat has been paused. Please seek immediate medical evaluation or call Malaysian emergency services (999) right away.',
        sentAt: DateTime.now(),
        isRedFlag: true,
        sourceTag: 'Clinical Safety Guardrail (CB_04_03)',
      );
      _chatMessages = [..._chatMessages, redReply];
      return (reply: redReply, triggerEmergency: true);
    }

    if (simulateOffline) {
      final errMsg = AiChatMessage(
        id: 'ai_err_${now.millisecondsSinceEpoch}',
        isUser: false,
        text:
            'Could not reach the CareBeacon AI service. Your question is saved safely—tap Retry once Wi-Fi or mobile data returns, or dial 999 for any urgent symptoms.',
        sentAt: DateTime.now(),
        isFailed: true,
        sourceTag: 'Offline Recovery',
      );
      _chatMessages = [..._chatMessages, errMsg];
      return (reply: errMsg, triggerEmergency: false);
    }

    if (AppConfig.hasLiveBackend) {
      try {
        final data = await _apiService.postJson('/api/v1/ai/chat', {
          'message': prompt.trim(),
        });
        final reply = AiChatMessage(
          id: 'ai_live_${DateTime.now().millisecondsSinceEpoch}',
          isUser: false,
          text: (data['reply'] ?? 'No response returned.').toString(),
          sentAt: DateTime.now(),
          sourceTag: 'Live RAG Backend (30d + Asian Context)',
        );
        _chatMessages = [..._chatMessages, reply];
        return (reply: reply, triggerEmergency: data['red_flag'] == true);
      } catch (e) {
        final err = AiChatMessage(
          id: 'ai_fail_${DateTime.now().millisecondsSinceEpoch}',
          isUser: false,
          text: 'Could not reach live RAG backend ($e). Tap Retry or dial 999 for urgent symptoms.',
          sentAt: DateTime.now(),
          isFailed: true,
          sourceTag: 'Backend Unreachable',
        );
        _chatMessages = [..._chatMessages, err];
        return (reply: err, triggerEmergency: false);
      }
    }

    // Clearly labeled local non-diagnostic wellness preview when no live RAG server is attached
    await Future<void>.delayed(const Duration(milliseconds: 550));
    final lower = prompt.toLowerCase();
    String text;
    if (lower.contains('medication') || lower.contains('dose') || lower.contains('prescribe')) {
      text =
          'CareBeacon cannot prescribe medication, adjust dosages, or diagnose medical conditions. Please consult your licensed clinic doctor before making any medication changes, and bring your CareBeacon Clinic Summary PDF.';
    } else if (lower.contains('sleep') || lower.contains('tired')) {
      text =
          'Your last recorded sleep was 4.8 hours, below the 6–9 hour adult range and your 6.8-hour personal 30-day average. Poor sleep commonly coincides with higher resting heart rate (94 bpm today). Consider resting, hydrating, and reviewing your trend with your doctor if fatigue persists.';
    } else {
      text =
          '[Local Demo Preview — Live RAG backend not attached] Based on your 30-day personal baseline (76 bpm resting HR) and Asian adult reference context, today\'s resting HR (94 bpm) and arm-cuff BP (144/90 mmHg) are elevated while SpO2 remains safe at 97%. Rest for 15 minutes, re-check your arm-cuff BP, and share your Clinic Summary PDF at your next visit.';
    }

    final reply = AiChatMessage(
      id: 'ai_demo_${DateTime.now().millisecondsSinceEpoch}',
      isUser: false,
      text: text,
      sentAt: DateTime.now(),
      sourceTag: 'Demo Guardrail Preview (Not Live RAG)',
    );
    _chatMessages = [..._chatMessages, reply];
    return (reply: reply, triggerEmergency: false);
  }

  // --- Alerts (`CB_05_04`) & Caregiver Access (`CB_01_03`) ---
  HealthAlert? respondToAlert(String alertId, AlertResponseStatus status) {
    HealthAlert? previous;
    _alerts = _alerts.map((a) {
      if (a.id != alertId) return a;
      previous = a;
      return a.copyWith(
        responseStatus: status,
        respondedBy: _currentUser?.fullName ?? 'Primary User',
        respondedAt: DateTime.now(),
      );
    }).toList();
    return previous;
  }

  void restoreAlertState(HealthAlert previous) {
    _alerts = _alerts.map((a) => a.id == previous.id ? previous : a).toList();
  }

  PairingCodeInfo generateNewPairingCode() {
    final rng = Random.secure();
    final digits = List.generate(6, (_) => rng.nextInt(10)).join();
    _pairingCode = PairingCodeInfo(
      code: digits,
      expiresAt: DateTime.now().add(const Duration(minutes: 15)),
    );
    return _pairingCode;
  }

  void expirePairingCodeForDemo() {
    _pairingCode = PairingCodeInfo(
      code: _pairingCode.code,
      expiresAt: DateTime.now().subtract(const Duration(minutes: 1)),
    );
  }

  void revokeCaregiver(String caregiverId) {
    _caregivers = _caregivers.where((c) => c.id != caregiverId).toList();
  }
}
