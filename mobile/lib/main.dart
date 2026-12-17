import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/routing/carebeacon_router.dart';
import 'core/theme/carebeacon_theme.dart';
import 'data/repositories/carebeacon_repository.dart';
import 'l10n/app_localizations.dart';
import 'ui/shared/carebeacon_app_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Required once in main() per /flutter-ui-essentials DateTimeX formatting rule.
  await initializeDateFormatting();
  runApp(CareBeaconApp());
}

class CareBeaconApp extends StatelessWidget {
  CareBeaconApp({
    super.key,
    CareBeaconAppViewModel? viewModel,
    this.initialLocation = '/',
    this.useSystemFontsForTest = false,
  }) : _viewModel = viewModel ??
            CareBeaconAppViewModel(repository: CareBeaconRepository());

  final CareBeaconAppViewModel _viewModel;
  final String initialLocation;
  final bool useSystemFontsForTest;

  @override
  Widget build(BuildContext context) {
    final router = buildCareBeaconRouter(
      _viewModel,
      initialLocation: initialLocation,
    );

    return MaterialApp.router(
      title: 'CareBeacon',
      debugShowCheckedModeBanner: false,
      theme: CareBeaconTheme.light(
        useSystemFontsForTest: useSystemFontsForTest,
      ),
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
      ],
      routerConfig: router,
    );
  }
}
