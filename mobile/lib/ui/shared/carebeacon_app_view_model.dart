import 'package:flutter/foundation.dart';
import '../../data/repositories/carebeacon_repository.dart';
import '../../data/services/clinic_pdf_service.dart';
import '../../domain/models/health_models.dart';

/// Application-wide MVVM ViewModel extending [ChangeNotifier] (`flutter-apply-architecture-best-practices`).
///
/// Consumes [CareBeaconRepository] and [ClinicPdfService] via constructor injection
/// and exposes immutable state snapshots plus command methods to lean Views.
class CareBeaconAppViewModel extends ChangeNotifier {
  CareBeaconAppViewModel({
    required CareBeaconRepository repository,
    ClinicPdfService? pdfService,
  })  : _repository = repository,
        _pdfService = pdfService ?? ClinicPdfService();

  final CareBeaconRepository _repository;
  final ClinicPdfService _pdfService;

  bool _isBusy = false;
  bool _isSyncingWatch = false;
  bool _isAiResponding = false;
  bool _isGeneratingPdf = false;
  bool _simulateAiOffline = false;
  String? _lastError;

  HealthMetricType _selectedTrendMetric = HealthMetricType.heartRate;
  String _selectedTrendHorizon = '30-Day';
  int _selectedPdfWindowDays = 30;
  Uint8List? _lastGeneratedPdfBytes;

  // --- Read-only State Snapshots ---
  bool get isBusy => _isBusy;
  bool get isSyncingWatch => _isSyncingWatch;
  bool get isAiResponding => _isAiResponding;
  bool get isGeneratingPdf => _isGeneratingPdf;
  bool get simulateAiOffline => _simulateAiOffline;
  bool get isDemoMode => _repository.isDemoMode;
  String? get lastError => _lastError;

  UserAccount? get currentUser => _repository.currentUser;
  bool get isAuthenticated => _repository.currentUser != null;
  HealthProfile get profile => _repository.profile;
  PersonalBaseline get baseline => _repository.baseline;
  RiskAssessmentSummary get riskSummary => _repository.riskSummary;
  HealthConnectSnapshot get healthConnect => _repository.healthConnectSnapshot;
  List<HealthMetricReading> get metrics => _repository.metrics;
  List<BloodPressureRecord> get bpHistory => _repository.bpHistory;
  List<SymptomMoodCheckIn> get checkIns => _repository.checkIns;
  List<HealthAlert> get alerts => _repository.alerts;
  List<CaregiverLink> get caregivers => _repository.caregivers;
  PairingCodeInfo get pairingCode => _repository.pairingCode;
  List<AiChatMessage> get chatMessages => _repository.chatMessages;
  int get consecutiveClinicalIgnores => _repository.consecutiveClinicalIgnores;

  int get pendingAlertCount => _repository.alerts
      .where((a) => !a.isStaleDataNotice && a.responseStatus == AlertResponseStatus.pending)
      .length;

  HealthMetricType get selectedTrendMetric => _selectedTrendMetric;
  String get selectedTrendHorizon => _selectedTrendHorizon;
  int get selectedPdfWindowDays => _selectedPdfWindowDays;
  Uint8List? get lastGeneratedPdfBytes => _lastGeneratedPdfBytes;

  List<HealthTrendPoint> get currentTrendPoints =>
      _repository.getTrendSeries(_selectedTrendMetric, _selectedTrendHorizon);

  // --- Commands ---
  Future<({bool success, String? error})> signIn({
    required String email,
    required String password,
  }) async {
    _isBusy = true;
    _lastError = null;
    notifyListeners();
    try {
      final result = await _repository.signIn(email: email, password: password);
      _lastError = result.error;
      return result;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<({bool success, String? error})> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _isBusy = true;
    _lastError = null;
    notifyListeners();
    try {
      final result = await _repository.register(
        fullName: fullName,
        email: email,
        password: password,
      );
      _lastError = result.error;
      return result;
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  void acceptMandatoryDisclaimers() {
    _repository.acceptMandatoryDisclaimers();
    notifyListeners();
  }

  void signOut() {
    _repository.signOut();
    notifyListeners();
  }

  void saveHealthProfile(HealthProfile updated) {
    _repository.updateProfile(updated);
    notifyListeners();
  }

  Future<HealthConnectSnapshot> syncHealthConnect({
    bool requestPermissionsFirst = false,
  }) async {
    _isSyncingWatch = true;
    notifyListeners();
    try {
      return await _repository.syncHealthConnect(
        requestPermissionsFirst: requestPermissionsFirst,
      );
    } finally {
      _isSyncingWatch = false;
      notifyListeners();
    }
  }

  void previewHealthConnectState(HealthConnectStatus status) {
    _repository.setDemoHealthConnectState(status);
    notifyListeners();
  }

  void toggleCalibrationPreview() {
    _repository.toggleDemoCalibrationState();
    notifyListeners();
  }

  Future<BloodPressureRecord> addManualBloodPressure({
    required int systolic,
    required int diastolic,
    required DateTime recordedAt,
    String? note,
  }) async {
    final rec = await _repository.addManualBloodPressure(
      systolic: systolic,
      diastolic: diastolic,
      recordedAt: recordedAt,
      note: note,
    );
    notifyListeners();
    return rec;
  }

  Future<void> undoBloodPressure(String id) async {
    await _repository.removeBloodPressure(id);
    notifyListeners();
  }

  void selectTrendMetric(HealthMetricType metric) {
    _selectedTrendMetric = metric;
    notifyListeners();
  }

  void selectTrendHorizon(String horizon) {
    _selectedTrendHorizon = horizon;
    notifyListeners();
  }

  SymptomMoodCheckIn submitDailyCheckIn({
    required String moodTag,
    String? notes,
  }) {
    final saved = _repository.saveCheckIn(moodTag: moodTag, notes: notes);
    notifyListeners();
    return saved;
  }

  void setSimulateAiOffline(bool value) {
    _simulateAiOffline = value;
    notifyListeners();
  }

  Future<bool> sendAiMessage(String text) async {
    if (text.trim().isEmpty || _isAiResponding) return false;
    _isAiResponding = true;
    notifyListeners();
    try {
      final res = await _repository.sendAiQuestion(
        text,
        simulateOffline: _simulateAiOffline,
      );
      return res.triggerEmergency;
    } finally {
      _isAiResponding = false;
      notifyListeners();
    }
  }

  void cancelAiGeneration() {
    _isAiResponding = false;
    notifyListeners();
  }

  HealthAlert? respondToAlert(String alertId, AlertResponseStatus status) {
    final prev = _repository.respondToAlert(alertId, status);
    notifyListeners();
    return prev;
  }

  void undoAlertResponse(HealthAlert previous) {
    _repository.restoreAlertState(previous);
    notifyListeners();
  }

  void generatePairingCode() {
    _repository.generateNewPairingCode();
    notifyListeners();
  }

  void expirePairingCodePreview() {
    _repository.expirePairingCodeForDemo();
    notifyListeners();
  }

  void revokeCaregiver(String caregiverId) {
    _repository.revokeCaregiver(caregiverId);
    notifyListeners();
  }

  void selectPdfWindowDays(int days) {
    _selectedPdfWindowDays = days;
    _lastGeneratedPdfBytes = null;
    notifyListeners();
  }

  Future<Uint8List> generateClinicPdf() async {
    _isGeneratingPdf = true;
    notifyListeners();
    try {
      final bytes = await _pdfService.buildClinicSummaryPdf(
        user: currentUser ??
            const UserAccount(
              id: 'usr_9a1f2',
              fullName: 'Mdm. Aminah Ahmad',
              email: 'aminah.ahmad@gmail.com',
              role: 'PRIMARY',
              hardwareDisclaimerAcceptedAt: null,
              aiDisclaimerAcceptedAt: null,
            ),
        profile: profile,
        risk: riskSummary,
        baseline: baseline,
        metrics: metrics,
        bpHistory: bpHistory,
        alerts: alerts,
        checkIns: checkIns,
        windowDays: _selectedPdfWindowDays,
      );
      _lastGeneratedPdfBytes = bytes;
      return bytes;
    } finally {
      _isGeneratingPdf = false;
      notifyListeners();
    }
  }

  Future<void> shareClinicPdf() async {
    final bytes = _lastGeneratedPdfBytes ?? await generateClinicPdf();
    await _pdfService.sharePdf(bytes, windowDays: _selectedPdfWindowDays);
  }
}
