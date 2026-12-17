/// Immutable CareBeacon domain models matching `PROJECT_DESIGN_303808.pdf` Table 5.
library;

/// Approved clinically constrained chronic condition dropdown (`CB_01_02`).
enum ChronicCondition {
  none('None'),
  diabetesMellitus('Diabetes Mellitus'),
  hypertension('Hypertension'),
  dyslipidemia('Dyslipidemia');

  const ChronicCondition(this.label);
  final String label;
}

/// Three approved CareBeacon health risk classifications (`CB_03_05`).
enum RiskLevel {
  lowFit('Low · Fit'),
  moderateUnfit('Moderate · Unfit'),
  highEmergency('High · Emergency');

  const RiskLevel(this.label);
  final String label;
}

/// Six approved daily health metrics (`CB_03_01`).
enum HealthMetricType {
  heartRate('Resting HR', 'bpm', 'Health Connect'),
  spo2('Blood Oxygen (SpO2)', '%', 'Health Connect'),
  bloodPressure('Blood Pressure', 'mmHg', 'Manual Arm-Cuff'),
  steps('Daily Steps', 'steps', 'Health Connect'),
  stress('Stress Score', '/100', 'Wearable Bridge'),
  sleep('Sleep Duration', 'hrs', 'Health Connect');

  const HealthMetricType(this.label, this.unit, this.sourceLabel);
  final String label;
  final String unit;
  final String sourceLabel;
}

/// Two approved alert response actions (`CB_05_04`), plus initial pending state.
enum AlertResponseStatus {
  pending('Pending'),
  seekingHelp('Seeking Help'),
  ignore('Ignore');

  const AlertResponseStatus(this.label);
  final String label;
}

/// Health Connect synchronization and availability state (`CB_02_01`, `CB_02_02`, `NFR 3.2`).
enum HealthConnectStatus {
  connected('Connected'),
  permissionDenied('Permission Denied'),
  missingData('Partial / Missing Data'),
  staleOffline('Stale · Watch Offline'),
  offlineCached('Offline · Local Cache'),
  unavailable('Health Connect Unavailable');

  const HealthConnectStatus(this.label);
  final String label;
}

class UserAccount {
  const UserAccount({
    required this.id,
    required this.fullName,
    required this.email,
    required this.role,
    required this.hardwareDisclaimerAcceptedAt,
    required this.aiDisclaimerAcceptedAt,
  });

  final String id;
  final String fullName;
  final String email;
  final String role;
  final DateTime? hardwareDisclaimerAcceptedAt;
  final DateTime? aiDisclaimerAcceptedAt;

  bool get hasAcceptedMandatoryDisclaimers =>
      hardwareDisclaimerAcceptedAt != null && aiDisclaimerAcceptedAt != null;

  UserAccount copyWith({
    String? fullName,
    String? email,
    DateTime? hardwareDisclaimerAcceptedAt,
    DateTime? aiDisclaimerAcceptedAt,
  }) {
    return UserAccount(
      id: id,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      role: role,
      hardwareDisclaimerAcceptedAt:
          hardwareDisclaimerAcceptedAt ?? this.hardwareDisclaimerAcceptedAt,
      aiDisclaimerAcceptedAt:
          aiDisclaimerAcceptedAt ?? this.aiDisclaimerAcceptedAt,
    );
  }
}

class HealthProfile {
  const HealthProfile({
    required this.age,
    required this.biologicalSex,
    required this.chronicCondition,
    required this.emergencyContactName,
    required this.emergencyContactPhone,
    required this.homeAddress,
    this.doctorNotedRespiratoryBaseline = false,
  });

  final int age;
  final String biologicalSex;
  final ChronicCondition chronicCondition;
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String homeAddress;

  /// Locked by default; SpO2 < 95% triggers immediate High Risk unless doctor-authorized.
  final bool doctorNotedRespiratoryBaseline;

  HealthProfile copyWith({
    int? age,
    String? biologicalSex,
    ChronicCondition? chronicCondition,
    String? emergencyContactName,
    String? emergencyContactPhone,
    String? homeAddress,
  }) {
    return HealthProfile(
      age: age ?? this.age,
      biologicalSex: biologicalSex ?? this.biologicalSex,
      chronicCondition: chronicCondition ?? this.chronicCondition,
      emergencyContactName: emergencyContactName ?? this.emergencyContactName,
      emergencyContactPhone:
          emergencyContactPhone ?? this.emergencyContactPhone,
      homeAddress: homeAddress ?? this.homeAddress,
      doctorNotedRespiratoryBaseline: doctorNotedRespiratoryBaseline,
    );
  }
}

class HealthMetricReading {
  const HealthMetricReading({
    required this.type,
    required this.formattedValue,
    required this.numericValue,
    required this.recordedAt,
    required this.baselineComparison,
    required this.isElevated,
    this.isManual = false,
    this.isAvailable = true,
    this.unavailableReason,
  });

  final HealthMetricType type;
  final String? formattedValue;
  final double? numericValue;
  final DateTime? recordedAt;
  final String baselineComparison;
  final bool isElevated;
  final bool isManual;
  final bool isAvailable;
  final String? unavailableReason;
}

class BloodPressureRecord {
  const BloodPressureRecord({
    required this.id,
    required this.systolic,
    required this.diastolic,
    required this.recordedAt,
    this.note,
  });

  final String id;
  final int systolic;
  final int diastolic;
  final DateTime recordedAt;
  final String? note;

  bool get isElevated => systolic >= 135 || diastolic >= 85;
  String get formatted => '$systolic/$diastolic';
}

class PersonalBaseline {
  const PersonalBaseline({
    required this.daysCollected,
    required this.restingHrAvg,
    required this.restingHrLow,
    required this.restingHrHigh,
    required this.spo2Avg,
    required this.sleepAvgHrs,
    required this.stepsAvg,
    required this.stressAvg,
    this.lastRecalibratedAt,
    this.recalibrationNote,
  });

  final int daysCollected;
  final double restingHrAvg;
  final double restingHrLow;
  final double restingHrHigh;
  final double spo2Avg;
  final double sleepAvgHrs;
  final int stepsAvg;
  final int stressAvg;
  final DateTime? lastRecalibratedAt;
  final String? recalibrationNote;

  bool get isCalibrating => daysCollected < 30;
  int get daysRemaining => (30 - daysCollected).clamp(0, 30);
}

class RiskAssessmentSummary {
  const RiskAssessmentSummary({
    required this.level,
    required this.explanation,
    required this.dailyAlertCount,
    required this.anomalyDurationHours,
    required this.assessedAt,
    required this.isDemoData,
  });

  final RiskLevel level;
  final String explanation;
  final int dailyAlertCount;
  final int anomalyDurationHours;
  final DateTime assessedAt;
  final bool isDemoData;
}

class HealthTrendPoint {
  const HealthTrendPoint({
    required this.label,
    required this.value,
    this.baselineValue,
    this.isAbnormal = false,
  });

  final String label;
  final double? value; // null represents missing measurement, distinct from 0
  final double? baselineValue;
  final bool isAbnormal;
}

class SymptomMoodCheckIn {
  const SymptomMoodCheckIn({
    required this.id,
    required this.moodTag,
    required this.notes,
    required this.recordedAt,
    this.hasRedFlag = false,
  });

  final String id;
  final String moodTag;
  final String? notes;
  final DateTime recordedAt;
  final bool hasRedFlag;
}

class HealthAlert {
  const HealthAlert({
    required this.id,
    required this.level,
    required this.title,
    required this.explanation,
    required this.triggeredAt,
    required this.responseStatus,
    required this.respondedBy,
    required this.respondedAt,
    required this.alertNumberToday,
    required this.isStaleDataNotice,
    this.cooldownNotice,
  });

  final String id;
  final RiskLevel level;
  final String title;
  final String explanation;
  final DateTime triggeredAt;
  final AlertResponseStatus responseStatus;
  final String? respondedBy;
  final DateTime? respondedAt;
  final int alertNumberToday;
  final bool isStaleDataNotice;
  final String? cooldownNotice;

  HealthAlert copyWith({
    AlertResponseStatus? responseStatus,
    String? respondedBy,
    DateTime? respondedAt,
  }) {
    return HealthAlert(
      id: id,
      level: level,
      title: title,
      explanation: explanation,
      triggeredAt: triggeredAt,
      responseStatus: responseStatus ?? this.responseStatus,
      respondedBy: respondedBy ?? this.respondedBy,
      respondedAt: respondedAt ?? this.respondedAt,
      alertNumberToday: alertNumberToday,
      isStaleDataNotice: isStaleDataNotice,
      cooldownNotice: cooldownNotice,
    );
  }
}

class CaregiverLink {
  const CaregiverLink({
    required this.id,
    required this.name,
    required this.relationship,
    required this.linkedAt,
    this.permission = 'VIEW_ONLY',
  });

  final String id;
  final String name;
  final String relationship;
  final DateTime linkedAt;
  final String permission;
}

class PairingCodeInfo {
  const PairingCodeInfo({
    required this.code,
    required this.expiresAt,
  });

  final String code;
  final DateTime expiresAt;

  bool get isExpired => DateTime.now().isAfter(expiresAt);

  String get formattedCode {
    final clean = code.replaceAll(' ', '');
    if (clean.length == 6) {
      return '${clean.substring(0, 3)} ${clean.substring(3)}';
    }
    return code;
  }
}

class AiChatMessage {
  const AiChatMessage({
    required this.id,
    required this.isUser,
    required this.text,
    required this.sentAt,
    this.isRedFlag = false,
    this.isFailed = false,
    this.sourceTag,
  });

  final String id;
  final bool isUser;
  final String text;
  final DateTime sentAt;
  final bool isRedFlag;
  final bool isFailed;
  final String? sourceTag;
}

class HealthConnectSnapshot {
  const HealthConnectSnapshot({
    required this.status,
    required this.deviceName,
    required this.batteryPercent,
    required this.lastSyncedAt,
    required this.cachedOfflineDays,
    required this.permissions,
    this.optionalEcgSupported = false,
    this.optionalEcgNote,
    this.errorMessage,
  });

  final HealthConnectStatus status;
  final String deviceName;
  final int? batteryPercent;
  final DateTime? lastSyncedAt;
  final int cachedOfflineDays;
  final Map<String, bool> permissions;
  final bool optionalEcgSupported;
  final String? optionalEcgNote;
  final String? errorMessage;
}
