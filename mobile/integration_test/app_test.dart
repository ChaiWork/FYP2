import 'package:carebeacon_mobile/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';

/// End-to-end CareBeacon Android Primary User journey integration tests (`flutter-add-integration-test`).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting();
  });

  group('CareBeacon Primary User End-to-End Journeys', () {
    testWidgets('Journey 1: First-time Registration -> Mandatory Disclaimers -> Health Profile -> Health Connect -> Dashboard',
        (tester) async {
      await tester.pumpWidget(CareBeaconApp(useSystemFontsForTest: true));
      await tester.pumpAndSettle();

      // 1. Splash -> Create Account
      await tester.tap(find.byKey(const ValueKey('splash_create_account_btn')));
      await tester.pumpAndSettle();

      // 2. Register
      await tester.enterText(find.byKey(const ValueKey('register_name_field')), 'Aminah Ahmad');
      await tester.enterText(find.byKey(const ValueKey('register_email_field')), 'aminah@example.com');
      await tester.enterText(find.byKey(const ValueKey('register_password_field')), 'StrongPass123');
      await tester.tap(find.byKey(const ValueKey('register_submit_btn')));
      await tester.pumpAndSettle();

      // 3. Mandatory Dual Disclaimers gate
      await tester.tap(find.byKey(const ValueKey('disclaimer_hardware_checkbox')));
      await tester.tap(find.byKey(const ValueKey('disclaimer_ai_checkbox')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('disclaimer_continue_btn')));
      await tester.pumpAndSettle();

      // 4. Structured Health Profile
      await tester.ensureVisible(find.byKey(const ValueKey('profile_save_btn')));
      await tester.tap(find.byKey(const ValueKey('profile_save_btn')));
      await tester.pumpAndSettle();

      // 5. Health Connect Setup -> Finish Onboarding -> Home Dashboard
      await tester.tap(find.byKey(const ValueKey('hc_finish_onboarding_btn')));
      await tester.pumpAndSettle();

      expect(find.text('Today\'s Six Health Metrics'), findsOneWidget);
    });

    testWidgets('Journey 2: Dashboard -> Manual BP -> Daily Check-In Skip -> Trends -> AI Carer Red-Flag 999 -> Alerts',
        (tester) async {
      await tester.pumpWidget(
        CareBeaconApp(
          initialLocation: '/home',
          useSystemFontsForTest: true,
        ),
      );
      await tester.pumpAndSettle();

      // Manual BP
      await tester.tap(find.byKey(const ValueKey('dashboard_log_bp_btn')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('bp_systolic_field')), '130');
      await tester.enterText(find.byKey(const ValueKey('bp_diastolic_field')), '82');
      await tester.tap(find.byKey(const ValueKey('bp_save_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();

      // Daily Check-In -> Skip
      await tester.tap(find.byKey(const ValueKey('dashboard_checkin_btn')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('checkin_skip_btn')));
      await tester.pumpAndSettle();

      // Navigate Bottom Nav: Trends -> Clinic PDF -> Back
      await tester.tap(find.text('Trends'));
      await tester.pumpAndSettle();
      expect(find.text('Trends vs. 30d Normal'), findsOneWidget);

      // Navigate Bottom Nav: AI Carer -> Urgent 999 -> Safe Cancel
      await tester.tap(find.text('AI Carer'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('ai_urgent_999_btn')));
      await tester.pumpAndSettle();
      expect(find.text('Seek Immediate Medical Help'), findsOneWidget);

      // Navigate Safe Cancel
      final exit999 = find.byKey(const ValueKey('emergency_safe_cancel_btn'));
      await tester.ensureVisible(exit999);
      await tester.tap(exit999);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Yes, I Am Safe'));
      await tester.pumpAndSettle();

      // Navigate Bottom Nav: Alerts & Caregiver Pairing
      await tester.tap(find.text('Alerts'));
      await tester.pumpAndSettle();
      expect(find.text('Alerts & Family Sharing'), findsOneWidget);
    });
  });
}
