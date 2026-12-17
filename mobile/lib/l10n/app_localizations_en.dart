// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'CareBeacon';

  @override
  String get tagline =>
      'Calm, clear wearable health monitoring for you and your family caregiver.';

  @override
  String get navHome => 'Home';

  @override
  String get navTrends => 'Trends';

  @override
  String get navAiCarer => 'AI Carer';

  @override
  String get navAlerts => 'Alerts';

  @override
  String get nonMdaWarningTitle => 'Consumer Watch Notice (Non-MDA)';

  @override
  String get nonMdaWarningBody =>
      'Consumer smartwatches are NOT certified by Malaysia\'s Medical Device Authority (MDA / KKM via SIRIM)—unlike clinical arm-cuff BP monitors. Readings are approximate and may vary by brand, motion, skin perfusion, SpO2 sensor limits, or low watch battery.';

  @override
  String get nonDiagnosticAiTitle => 'Wellness AI Notice (Non-Diagnostic)';

  @override
  String get nonDiagnosticAiBody =>
      'CareBeacon supports health awareness only. Do not rely blindly on AI-generated outputs; CareBeacon never diagnoses medical conditions, prescribes medication, adjusts dosages, or replaces a licensed doctor. Dial 999 for medical emergencies.';
}
