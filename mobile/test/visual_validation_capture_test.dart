import 'package:carebeacon_mobile/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/date_symbol_data_local.dart';

/// Captures actual rendered Flutter screen PNGs at the primary 412x915 Android viewport
/// for genuine side-by-side Figma-to-Flutter visual validation (Phase 10).
void main() {
  setUpAll(() async {
    GoogleFonts.config.allowRuntimeFetching = false;
    await initializeDateFormatting();
  });

  final routes = <String, String>{
    'splash': '/',
    'dashboard_412x915': '/home',
    'trends_412x915': '/trends',
    'ai_carer_412x915': '/ai-caregiver',
    'emergency_999_412x915': '/emergency',
    'alerts_pairing_412x915': '/alerts',
    'health_connect_412x915': '/health-connect',
  };

  for (final entry in routes.entries) {
    testWidgets('Capture visual validation screenshot: ${entry.key}',
        (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        CareBeaconApp(
          initialLocation: entry.value,
          useSystemFontsForTest: true,
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/${entry.key}.png'),
      );
    });
  }
}
