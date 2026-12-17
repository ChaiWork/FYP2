import 'dart:convert';
import 'package:carebeacon_mobile/core/theme/carebeacon_theme.dart';
import 'package:carebeacon_mobile/core/utils/ui_essentials_extensions.dart';
import 'package:carebeacon_mobile/core/widgets/carebeacon_ai_and_system_widgets.dart';
import 'package:carebeacon_mobile/core/widgets/carebeacon_health_widgets.dart';
import 'package:carebeacon_mobile/data/repositories/carebeacon_repository.dart';
import 'package:carebeacon_mobile/data/services/clinic_pdf_service.dart';
import 'package:carebeacon_mobile/domain/models/health_models.dart';
import 'package:carebeacon_mobile/main.dart';
import 'package:carebeacon_mobile/ui/features/alerts/views/alerts_and_caregiver_screen.dart';
import 'package:carebeacon_mobile/ui/features/blood_pressure/views/manual_bp_screen.dart';
import 'package:carebeacon_mobile/ui/shared/carebeacon_app_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: CareBeaconTheme.light(useSystemFontsForTest: true),
    home: Scaffold(body: child),
  );
}

void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting();
  });

  group('Flutter UI Essentials utilities', () {
    test('StringX never outputs null or empty strings', () {
      const String? nullStr = null;
      String? emptyStr = '';
      String? literalNull = 'null';
      String? validStr = 'Mdm. Aminah';

      expect(nullStr.orPlaceholder(), '-');
      expect(emptyStr.orPlaceholder(), '-');
      expect(literalNull.orPlaceholder(), '-');
      expect(validStr.orPlaceholder(), 'Mdm. Aminah');
      expect(literalNull.isUsable, isFalse);
      expect(validStr.isUsable, isTrue);
    });

    test('NumX formats counts with thousands separators', () {
      expect(4850.humanizedCount(), '4,850');
    });
  });

  group('Reusable Healthcare Component Tests', () {
    testWidgets('VitalMetricCard renders normal, elevated, and missing states honestly',
        (tester) async {
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              VitalMetricCard(
                reading: HealthMetricReading(
                  type: HealthMetricType.steps,
                  formattedValue: '4850',
                  numericValue: 4850,
                  recordedAt: DateTime.now(),
                  baselineComparison: '30d avg: 4,850',
                  isElevated: false,
                ),
              ),
              const VitalMetricCard(
                reading: HealthMetricReading(
                  type: HealthMetricType.stress,
                  formattedValue: null,
                  numericValue: null,
                  recordedAt: null,
                  baselineComparison: 'Unavailable',
                  isElevated: false,
                  isAvailable: false,
                  unavailableReason: 'Not supported on watch',
                ),
              ),
            ],
          ),
        ),
      );

      expect(find.text('4,850'), findsOneWidget);
      expect(find.text('Unavailable'), findsOneWidget);
      expect(find.text('Not supported on watch'), findsOneWidget);
      expect(find.text('null'), findsNothing);
    });

    testWidgets('RiskStatusBanner displays icon+label risk tier and responds to Seeking Help / Ignore',
        (tester) async {
      bool soughtHelp = false;
      bool ignored = false;

      await tester.pumpWidget(
        _wrap(
          RiskStatusBanner(
            risk: RiskAssessmentSummary(
              level: RiskLevel.moderateUnfit,
              explanation: 'Resting HR stayed 94 bpm (+18 vs 76 avg) for 14h.',
              dailyAlertCount: 2,
              anomalyDurationHours: 14,
              assessedAt: DateTime.now(),
              isDemoData: true,
            ),
            onSeekingHelp: () => soughtHelp = true,
            onIgnore: () => ignored = true,
          ),
        ),
      );

      expect(find.text('Moderate · Unfit'), findsOneWidget);
      expect(find.text('Seeking Help'), findsOneWidget);
      expect(find.text('Ignore'), findsOneWidget);

      await tester.tap(find.text('Seeking Help'));
      await tester.pump();
      expect(soughtHelp, isTrue);

      await tester.tap(find.text('Ignore'));
      await tester.pump();
      expect(ignored, isTrue);
    });

    testWidgets('HealthConnectStatusCard and PermissionDeniedState render cleanly',
        (tester) async {
      bool restoreTapped = false;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              HealthConnectStatusCard(
                snapshot: HealthConnectSnapshot(
                  status: HealthConnectStatus.permissionDenied,
                  deviceName: 'Garmin Venu 3',
                  batteryPercent: 78,
                  lastSyncedAt: DateTime.now(),
                  cachedOfflineDays: 3,
                  permissions: const {},
                ),
              ),
              PermissionDeniedState(
                title: 'Health Connect Permission Paused',
                message: 'Restore access to resume watch sync.',
                onRestore: () => restoreTapped = true,
              ),
            ],
          ),
        ),
      );

      expect(find.text('Garmin Venu 3'), findsOneWidget);
      await tester.tap(find.text('Restore Health Connect Access'));
      await tester.pump();
      expect(restoreTapped, isTrue);
    });

    testWidgets('ManualBpScreen validates systolic > diastolic before saving',
        (tester) async {
      final vm = CareBeaconAppViewModel(repository: CareBeaconRepository());
      await tester.pumpWidget(_wrap(ManualBpScreen(viewModel: vm)));

      // Enter invalid inverted BP (88/144)
      await tester.enterText(find.byKey(const ValueKey('bp_systolic_field')), '88');
      await tester.enterText(find.byKey(const ValueKey('bp_diastolic_field')), '144');
      await tester.tap(find.byKey(const ValueKey('bp_save_btn')));
      await tester.pumpAndSettle();

      expect(find.textContaining('must be higher than Diastolic'), findsOneWidget);

      // Enter valid BP (126/80)
      await tester.enterText(find.byKey(const ValueKey('bp_systolic_field')), '126');
      await tester.enterText(find.byKey(const ValueKey('bp_diastolic_field')), '80');
      await tester.tap(find.byKey(const ValueKey('bp_save_btn')));
      await tester.pumpAndSettle();

      expect(find.textContaining('126/80 mmHg'), findsWidgets);
    });

    testWidgets('AlertsAndCaregiverScreen handles Confirm Ignore and Pairing Code refresh',
        (tester) async {
      final vm = CareBeaconAppViewModel(repository: CareBeaconRepository());
      await tester.pumpWidget(_wrap(AlertsAndCaregiverScreen(viewModel: vm)));

      // Tap Ignore on active alert -> confirmation modal appears
      await tester.tap(find.byKey(const ValueKey('alert_ignore_alt_1')));
      await tester.pumpAndSettle();
      expect(find.text('Confirm Ignore (15s Undo)'), findsOneWidget);
      await tester.tap(find.text('Confirm Ignore (15s Undo)'));
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsOneWidget);

      // Scroll to New Code button and tap
      final newCodeBtn = find.byKey(const ValueKey('pairing_new_code_btn'));
      await tester.ensureVisible(newCodeBtn);
      await tester.tap(newCodeBtn);
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('pairing_code_text')), findsOneWidget);
    });
  });

  group('Responsive Viewport & Real PDF Generation Verification', () {
    for (final size in const [
      Size(412, 915),
      Size(390, 844),
      Size(360, 800),
    ]) {
      testWidgets(
        'Dashboard renders cleanly with zero overflow at ${size.width.toInt()}x${size.height.toInt()}',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(
            CareBeaconApp(
              initialLocation: '/home',
              useSystemFontsForTest: true,
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Moderate · Unfit'), findsOneWidget);
          expect(find.text('Resting HR'), findsOneWidget);
          expect(find.text('Blood Pressure'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }

    test('ClinicPdfService generates valid non-empty PDF document bytes', () async {
      final repo = CareBeaconRepository();
      final pdfService = ClinicPdfService();
      final bytes = await pdfService.buildClinicSummaryPdf(
        user: const UserAccount(
          id: 'usr_9a1f2',
          fullName: 'Mdm. Aminah Ahmad',
          email: 'aminah.ahmad@gmail.com',
          role: 'PRIMARY',
          hardwareDisclaimerAcceptedAt: null,
          aiDisclaimerAcceptedAt: null,
        ),
        profile: repo.profile,
        risk: repo.riskSummary,
        baseline: repo.baseline,
        metrics: repo.metrics,
        bpHistory: repo.bpHistory,
        alerts: repo.alerts,
        checkIns: repo.checkIns,
        windowDays: 30,
      );

      expect(bytes.length, greaterThan(1000));
      expect(ascii.decode(bytes.sublist(0, 5)), '%PDF-');
    });
  });
}
