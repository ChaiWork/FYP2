import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/carebeacon_tokens.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/carebeacon_ai_and_system_widgets.dart';
import '../../../../core/widgets/carebeacon_core_widgets.dart';
import '../../../../core/widgets/carebeacon_health_widgets.dart';
import '../../../../domain/models/health_models.dart';
import '../../../shared/carebeacon_app_view_model.dart';

/// Android Health Connect Setup, Sync & Exception Recovery screen (`M2b`, `M2c`, `HC4`, `HC5`).
///
/// Implements real Android Health Connect permission checks & sync via `HealthConnectService`
/// without ever fabricating wearable readings when permissions are denied or records are missing.
class HealthConnectScreen extends StatelessWidget {
  const HealthConnectScreen({
    super.key,
    required this.viewModel,
    this.isOnboarding = false,
  });

  final CareBeaconAppViewModel viewModel;
  final bool isOnboarding;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CareBeaconAppBar(
        title: 'Android Health Connect',
        trailing: isOnboarding
            ? Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: CareBeaconColors.pineSoft,
                  borderRadius: CareBeaconRadii.pillBorder,
                ),
                child: const Text(
                  'Step 4 of 4',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: CareBeaconColors.pine,
                  ),
                ),
              )
            : null,
      ),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final hc = viewModel.healthConnect;
          return Scrollbar(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                20,
                12,
                20,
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
                      HealthConnectStatusCard(snapshot: hc),
                      const SizedBox(height: 14),

                      // Honest state-specific recovery card
                      if (hc.status == HealthConnectStatus.permissionDenied ||
                          hc.status == HealthConnectStatus.unavailable) ...[
                        PermissionDeniedState(
                          title: hc.status == HealthConnectStatus.unavailable
                              ? 'Android Health Connect Not Available'
                              : 'Health Connect Permission Paused',
                          message: hc.errorMessage ??
                              'Grant read permissions in Android Health Connect so CareBeacon can synchronize wearable readings.',
                          onRestore: () async {
                            await viewModel.syncHealthConnect(
                              requestPermissionsFirst: true,
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                      ] else if (hc.status == HealthConnectStatus.missingData) ...[
                        MissingDataCard(
                          message: hc.errorMessage ??
                              'Some wearable metrics have no records today. Missing data is NOT evidence of health deterioration.',
                        ),
                        const SizedBox(height: 14),
                      ] else if (hc.status == HealthConnectStatus.offlineCached) ...[
                        OfflineState(
                          cachedDays: hc.cachedOfflineDays,
                          message: hc.errorMessage ??
                              'Your readings continue saving safely in local SQLite (7-day cache) and auto-sync within 30 seconds once online.',
                          onRetry: () => viewModel.syncHealthConnect(),
                        ),
                        const SizedBox(height: 14),
                      ] else if (hc.status == HealthConnectStatus.staleOffline) ...[
                        CareBeaconCard(
                          backgroundColor: CareBeaconColors.staleBg,
                          borderColor: CareBeaconColors.staleBorder,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              HealthStatusBadge.stale('Stale · Watch Offline'),
                              const SizedBox(height: 8),
                              Text(
                                hc.errorMessage ??
                                    'Watch data paused > 6 hours or battery < 10%. Both you and your caregiver receive a non-clinical sync reminder—never counted toward 3-Ignore clinical alerts.',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],

                      // Primary Sync Actions
                      CareBeaconButton(
                        key: const ValueKey('hc_sync_now_btn'),
                        label: 'Request Permissions & Sync Health Connect',
                        icon: Icons.sync_rounded,
                        isLoading: viewModel.isSyncingWatch,
                        onPressed: () async {
                          final res = await viewModel.syncHealthConnect(
                            requestPermissionsFirst: true,
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Health Connect status: ${res.status.label}',
                              ),
                            ),
                          );
                        },
                      ),
                      if (isOnboarding) ...[
                        const SizedBox(height: 10),
                        CareBeaconButton(
                          key: const ValueKey('hc_finish_onboarding_btn'),
                          label: 'Continue to Home Dashboard',
                          variant: CareBeaconButtonVariant.secondary,
                          onPressed: () => context.go('/home'),
                        ),
                      ],

                      const SizedBox(height: 20),
                      const CareBeaconSectionHeader(
                        title: 'Approved Read-Only Permissions',
                        subtitle:
                            'Only data granted via Android Health Connect and supported by your watch model is read.',
                      ),
                      const SizedBox(height: 10),
                      CareBeaconCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        child: Column(
                          children: [
                            for (final entry in hc.permissions.entries)
                              ListTile(
                                contentPadding: EdgeInsets.zero,
                                dense: true,
                                title: Text(
                                  entry.key,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                trailing: HealthStatusBadge(
                                  label: entry.value ? 'Allowed' : 'Paused',
                                  icon: entry.value
                                      ? Icons.check_circle_outline_rounded
                                      : Icons.pause_circle_outline_rounded,
                                  foreground: entry.value
                                      ? CareBeaconColors.lowRisk
                                      : CareBeaconColors.moderateRisk,
                                  background: entry.value
                                      ? CareBeaconColors.lowRiskBg
                                      : CareBeaconColors.moderateRiskBg,
                                ),
                              ),
                            const Divider(),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                              title: Text(
                                'Optional Watch ECG (Hardware-Dependent)',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              subtitle: Text(
                                'Future/optional extension (CB_02_04). Does not replace a 12-lead clinical ECG.',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              trailing: HealthStatusBadge.stale('Optional'),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),
                      const SafetyWarningCard(),

                      if (viewModel.isDemoMode) ...[
                        const SizedBox(height: 20),
                        const CareBeaconSectionHeader(
                          title: 'Demo State Inspector (Evaluation Mode)',
                          subtitle:
                              'Inspect how CareBeacon handles denied, missing, offline, and stale states.',
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _StateChip(
                              label: 'Connected',
                              selected: hc.status == HealthConnectStatus.connected,
                              onTap: () => viewModel.previewHealthConnectState(
                                HealthConnectStatus.connected,
                              ),
                            ),
                            _StateChip(
                              label: 'Denied',
                              selected: hc.status ==
                                  HealthConnectStatus.permissionDenied,
                              onTap: () => viewModel.previewHealthConnectState(
                                HealthConnectStatus.permissionDenied,
                              ),
                            ),
                            _StateChip(
                              label: 'Missing Data',
                              selected:
                                  hc.status == HealthConnectStatus.missingData,
                              onTap: () => viewModel.previewHealthConnectState(
                                HealthConnectStatus.missingData,
                              ),
                            ),
                            _StateChip(
                              label: 'Offline 7d Cache',
                              selected:
                                  hc.status == HealthConnectStatus.offlineCached,
                              onTap: () => viewModel.previewHealthConnectState(
                                HealthConnectStatus.offlineCached,
                              ),
                            ),
                            _StateChip(
                              label: 'Stale >6h',
                              selected:
                                  hc.status == HealthConnectStatus.staleOffline,
                              onTap: () => viewModel.previewHealthConnectState(
                                HealthConnectStatus.staleOffline,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StateChip extends StatelessWidget {
  const _StateChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: CareBeaconColors.pineSoft,
      onSelected: (_) => onTap(),
    );
  }
}
