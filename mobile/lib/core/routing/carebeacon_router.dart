import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../ui/features/ai_caregiver/views/ai_caregiver_screen.dart';
import '../../ui/features/ai_caregiver/views/emergency_999_screen.dart';
import '../../ui/features/alerts/views/alerts_and_caregiver_screen.dart';
import '../../ui/features/authentication/views/register_screen.dart';
import '../../ui/features/authentication/views/sign_in_screen.dart';
import '../../ui/features/blood_pressure/views/manual_bp_screen.dart';
import '../../ui/features/check_in/views/daily_check_in_screen.dart';
import '../../ui/features/clinic_report/views/clinic_report_screen.dart';
import '../../ui/features/dashboard/views/dashboard_screen.dart';
import '../../ui/features/health_connect/views/health_connect_screen.dart';
import '../../ui/features/health_trends/views/health_trends_screen.dart';
import '../../ui/features/onboarding/views/disclaimers_screen.dart';
import '../../ui/features/onboarding/views/splash_screen.dart';
import '../../ui/features/profile/views/health_profile_screen.dart';
import '../../ui/shared/carebeacon_app_view_model.dart';

/// Declarative GoRouter configuration following `flutter-setup-declarative-routing`.
///
/// Uses `StatefulShellRoute.indexedStack` for the 4 persistent primary tabs (`Home`,
/// `Trends`, `AI Carer`, `Alerts`) while keeping onboarding, auth, forms, and the
/// urgent 999 takeover outside the shell so bottom navigation never obscures pushed sub-screens.
GoRouter buildCareBeaconRouter(
  CareBeaconAppViewModel viewModel, {
  String initialLocation = '/',
}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/sign-in',
        builder: (context, state) => SignInScreen(viewModel: viewModel),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => RegisterScreen(viewModel: viewModel),
      ),
      GoRoute(
        path: '/disclaimers',
        builder: (context, state) => DisclaimersScreen(viewModel: viewModel),
      ),
      GoRoute(
        path: '/profile-setup',
        builder: (context, state) => HealthProfileScreen(
          viewModel: viewModel,
          isOnboarding: true,
        ),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => HealthProfileScreen(
          viewModel: viewModel,
          isOnboarding: false,
        ),
      ),
      GoRoute(
        path: '/health-connect',
        builder: (context, state) => HealthConnectScreen(
          viewModel: viewModel,
          isOnboarding: state.uri.queryParameters['onboarding'] == 'true',
        ),
      ),
      GoRoute(
        path: '/blood-pressure',
        builder: (context, state) => ManualBpScreen(viewModel: viewModel),
      ),
      GoRoute(
        path: '/check-in',
        builder: (context, state) => DailyCheckInScreen(viewModel: viewModel),
      ),
      GoRoute(
        path: '/clinic-report',
        builder: (context, state) => ClinicReportScreen(viewModel: viewModel),
      ),
      GoRoute(
        path: '/emergency',
        builder: (context, state) => Emergency999Screen(viewModel: viewModel),
      ),

      // Persistent 4-tab primary navigation shell
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return CareBeaconBottomNavigationShell(
            navigationShell: navigationShell,
            viewModel: viewModel,
          );
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) =>
                    DashboardScreen(viewModel: viewModel),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/trends',
                builder: (context, state) =>
                    HealthTrendsScreen(viewModel: viewModel),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/ai-caregiver',
                builder: (context, state) =>
                    AiCaregiverScreen(viewModel: viewModel),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/alerts',
                builder: (context, state) =>
                    AlertsAndCaregiverScreen(viewModel: viewModel),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// Persistent CareBeacon bottom navigation bar preserving tab state.
class CareBeaconBottomNavigationShell extends StatelessWidget {
  const CareBeaconBottomNavigationShell({
    super.key,
    required this.navigationShell,
    required this.viewModel,
  });

  final StatefulNavigationShell navigationShell;
  final CareBeaconAppViewModel viewModel;

  void _onSelect(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final pending = viewModel.pendingAlertCount;
        return Scaffold(
          body: navigationShell,
          bottomNavigationBar: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _onSelect,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.show_chart_rounded),
                selectedIcon: Icon(Icons.show_chart_rounded),
                label: 'Trends',
              ),
              const NavigationDestination(
                icon: Icon(Icons.chat_bubble_outline_rounded),
                selectedIcon: Icon(Icons.chat_bubble_rounded),
                label: 'AI Carer',
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: pending > 0,
                  label: Text('$pending'),
                  child: const Icon(Icons.notifications_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: pending > 0,
                  label: Text('$pending'),
                  child: const Icon(Icons.notifications_rounded),
                ),
                label: 'Alerts',
              ),
            ],
          ),
        );
      },
    );
  }
}
