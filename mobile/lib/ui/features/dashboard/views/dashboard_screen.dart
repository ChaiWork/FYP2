import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/carebeacon_tokens.dart';
import '../../../../core/utils/ui_essentials_extensions.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/carebeacon_ai_and_system_widgets.dart';
import '../../../../core/widgets/carebeacon_core_widgets.dart';
import '../../../../core/widgets/carebeacon_health_widgets.dart';
import '../../../../domain/models/health_models.dart';
import '../../../shared/carebeacon_app_view_model.dart';
import '../../../shared/help_guide_sheet.dart';

/// Primary User Six-Metric Home Dashboard (`M3`, `M3c`, `M3d`, `CB_03_01`).
///
/// Responsive across `360x800`, `390x844`, `412x915`, and tablets via `LayoutBuilder`.
/// Uses `Scrollbar` + `BottomPadding` (never wrapping scrollable list in `SafeArea`).
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.viewModel});
  final CareBeaconAppViewModel viewModel;

  Future<void> _handleQuickIgnore(BuildContext context) async {
    final activeAlert = viewModel.alerts.where(
      (a) => !a.isStaleDataNotice && a.responseStatus == AlertResponseStatus.pending,
    );
    if (activeAlert.isEmpty) return;
    final alert = activeAlert.first;

    final confirmed = await showCareBeaconConfirmDialog(
      context: context,
      title: 'Ignore ${alert.title}?',
      message:
          'Ignoring 3 physiological alerts within 36 hours advises a clinic visit and notifies your linked caregiver (${viewModel.profile.emergencyContactName}). Watch-offline notices never count toward this limit. You can undo within 15 seconds.',
      confirmLabel: 'Confirm Ignore (15s Undo)',
      cancelLabel: 'Keep Alert Active',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    final prev = viewModel.respondToAlert(alert.id, AlertResponseStatus.ignore);
    if (prev == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 15),
        content: const Text('Alert marked as Ignore.'),
        action: SnackBarAction(
          label: 'Undo',
          textColor: CareBeaconColors.moderateRiskBorder,
          onPressed: () => viewModel.undoAlertResponse(prev),
        ),
      ),
    );
  }

  void _handleQuickSeekingHelp(BuildContext context) {
    final activeAlert = viewModel.alerts.where(
      (a) => !a.isStaleDataNotice && a.responseStatus == AlertResponseStatus.pending,
    );
    if (activeAlert.isEmpty) {
      context.go('/alerts');
      return;
    }
    final alert = activeAlert.first;
    viewModel.respondToAlert(alert.id, AlertResponseStatus.seekingHelp);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Recorded "Seeking Help" and notified ${viewModel.profile.emergencyContactName}.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final userName = viewModel.currentUser?.fullName.orPlaceholder('Mdm. Aminah');
        final risk = viewModel.riskSummary;
        final hc = viewModel.healthConnect;
        final metrics = viewModel.metrics;

        return Scaffold(
          body: Scrollbar(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                16,
                MediaQuery.viewPaddingOf(context).top + 14,
                16,
                BottomPadding.of(context, minimum: 24),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: CareBeaconSpacing.maxContentWidth,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Greeting header & Profile button
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Good day, $userName',
                                  style: Theme.of(context).textTheme.headlineMedium,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  risk.isDemoData
                                      ? 'Demo Dataset Active · Connect FastAPI via API_BASE_URL'
                                      : 'Live Synced Telemetry',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          CareBeaconIconButton(
                            icon: Icons.help_outline_rounded,
                            tooltip: 'Quick Help & Safety Guide',
                            onPressed: () => showCareBeaconHelpSheet(context),
                          ),
                          const SizedBox(width: 4),
                          CareBeaconIconButton(
                            key: const ValueKey('dashboard_profile_btn'),
                            icon: Icons.person_outline_rounded,
                            tooltip: 'Health Profile & Settings',
                            backgroundColor: CareBeaconColors.pineSoft,
                            color: CareBeaconColors.pine,
                            onPressed: () => context.push('/profile'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Wearable Health Connect Sync Card
                      HealthConnectStatusCard(
                        snapshot: hc,
                        onTap: () => context.push('/health-connect'),
                      ),
                      const SizedBox(height: 14),

                      // Current Risk Status Banner with Plain-Language Rationale
                      RiskStatusBanner(
                        risk: risk,
                        onSeekingHelp: () => _handleQuickSeekingHelp(context),
                        onIgnore: () => _handleQuickIgnore(context),
                        onOpenEmergency: () => context.push('/emergency'),
                      ),
                      const SizedBox(height: 14),

                      // Quick Actions Row: Log Manual Cuff BP & Optional Daily Check-In
                      Row(
                        children: [
                          Expanded(
                            child: CareBeaconButton(
                              key: const ValueKey('dashboard_log_bp_btn'),
                              label: 'Log Cuff BP',
                              icon: Icons.monitor_heart_outlined,
                              variant: CareBeaconButtonVariant.secondary,
                              onPressed: () => context.push('/blood-pressure'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: CareBeaconButton(
                              key: const ValueKey('dashboard_checkin_btn'),
                              label: 'Daily Check-In',
                              icon: Icons.mood_outlined,
                              variant: CareBeaconButtonVariant.secondary,
                              onPressed: () => context.push('/check-in'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Six Approved Health Metrics Grid (Responsive LayoutBuilder)
                      CareBeaconSectionHeader(
                        title: 'Today\'s Six Health Metrics',
                        subtitle:
                            'Wearable metrics via Health Connect; Blood Pressure via manual arm-cuff.',
                        action: TextButton(
                          onPressed: () => context.go('/trends'),
                          child: const Text('Trends →'),
                        ),
                      ),
                      const SizedBox(height: 10),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final crossAxisCount =
                              constraints.maxWidth >= 520 ? 3 : 2;
                          final aspectRatio =
                              constraints.maxWidth < 360 ? 0.88 : 1.02;
                          return GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: metrics.length,
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: crossAxisCount,
                              crossAxisSpacing: 10,
                              mainAxisSpacing: 10,
                              childAspectRatio: aspectRatio,
                            ),
                            itemBuilder: (context, index) {
                              final metric = metrics[index];
                              return VitalMetricCard(
                                reading: metric,
                                onTap: () {
                                  if (metric.type ==
                                      HealthMetricType.bloodPressure) {
                                    context.push('/blood-pressure');
                                  } else {
                                    viewModel.selectTrendMetric(metric.type);
                                    context.go('/trends');
                                  }
                                },
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 16),

                      // Rolling 30-Day Personal Baseline Card
                      PersonalBaselineCard(
                        baseline: viewModel.baseline,
                        onTap: () => context.go('/trends'),
                      ),
                      if (viewModel.isDemoMode) ...[
                        const SizedBox(height: 8),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: viewModel.toggleCalibrationPreview,
                            child: Text(
                              viewModel.baseline.isCalibrating
                                  ? 'Preview Day 30 Active Baseline'
                                  : 'Preview Day 12 Calibration State',
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),

                      // Both Mandatory Disclaimers (`CB_03_03` & `CB_03_09`)
                      const SafetyWarningCard(),
                      const SizedBox(height: 10),
                      const AIDisclaimerBanner(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
