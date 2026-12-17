import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/carebeacon_theme.dart';
import '../../../../core/theme/carebeacon_tokens.dart';
import '../../../../core/utils/ui_essentials_extensions.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/carebeacon_core_widgets.dart';
import '../../../../core/widgets/carebeacon_health_widgets.dart';
import '../../../../domain/models/health_models.dart';
import '../../../shared/carebeacon_app_view_model.dart';
import '../../../shared/help_guide_sheet.dart';

/// Alerts Response Tracking (`CB_05_04`) & View-Only Caregiver Pairing (`CB_01_03`) screen (`M6`).
class AlertsAndCaregiverScreen extends StatelessWidget {
  const AlertsAndCaregiverScreen({super.key, required this.viewModel});
  final CareBeaconAppViewModel viewModel;

  Future<void> _respondIgnore(BuildContext context, HealthAlert alert) async {
    final confirmed = await showCareBeaconConfirmDialog(
      context: context,
      title: 'Ignore ${alert.title}?',
      message:
          'Ignoring 3 physiological alerts within 36 hours highlights a clinic-visit recommendation to your linked caregiver. Watch-offline reminders never count toward this limit. You can undo within 15 seconds.',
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

  void _respondSeekingHelp(BuildContext context, HealthAlert alert) {
    final prev =
        viewModel.respondToAlert(alert.id, AlertResponseStatus.seekingHelp);
    if (prev == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 15),
        content: const Text('Recorded "Seeking Help" and notified linked caregivers.'),
        action: SnackBarAction(
          label: 'Undo',
          textColor: CareBeaconColors.moderateRiskBorder,
          onPressed: () => viewModel.undoAlertResponse(prev),
        ),
      ),
    );
  }

  Future<void> _revokeCaregiver(
    BuildContext context,
    CaregiverLink caregiver,
  ) async {
    final confirmed = await showCareBeaconConfirmDialog(
      context: context,
      title: 'Revoke ${caregiver.name}\'s View-Only Access?',
      message:
          '${caregiver.name} will immediately lose access to your CareBeacon Web Dashboard and all cached readings will be purged from their session under Malaysia PDPA.',
      confirmLabel: 'Revoke Access Immediately',
      cancelLabel: 'Keep Linked',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;
    viewModel.revokeCaregiver(caregiver.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Revoked view-only access for ${caregiver.name}.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final alerts = viewModel.alerts;
        final code = viewModel.pairingCode;
        final caregivers = viewModel.caregivers;
        final consecutiveIgnores = viewModel.consecutiveClinicalIgnores;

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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Alerts & Family Sharing',
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                          ),
                          CareBeaconIconButton(
                            icon: Icons.help_outline_rounded,
                            tooltip: 'Alert & Pairing Help',
                            onPressed: () => showCareBeaconHelpSheet(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      if (consecutiveIgnores >= 3) ...[
                        CareBeaconCard(
                          backgroundColor: CareBeaconColors.highRiskBg,
                          borderColor: CareBeaconColors.highRiskBorder,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.local_hospital_outlined,
                                color: CareBeaconColors.highRisk,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Clinic Visit Recommended: $consecutiveIgnores consecutive physiological alerts were marked Ignore. Please arrange a clinic review or call your caregiver.',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: CareBeaconColors.highRisk,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],

                      const CareBeaconSectionHeader(
                        title: 'Health Alerts & Responses',
                        subtitle:
                            'Use the two approved actions: Seeking Help or Ignore.',
                      ),
                      const SizedBox(height: 10),
                      for (final alert in alerts) ...[
                        _AlertCard(
                          alert: alert,
                          lang: lang,
                          onSeekingHelp: () =>
                              _respondSeekingHelp(context, alert),
                          onIgnore: () => _respondIgnore(context, alert),
                        ),
                        const SizedBox(height: 12),
                      ],

                      const SizedBox(height: 12),
                      const CareBeaconSectionHeader(
                        title: 'View-Only Family Caregiver Pairing',
                        subtitle:
                            'Share your 6-digit expiring code so a family member can monitor on CareBeacon Web (strictly View-Only).',
                      ),
                      const SizedBox(height: 10),
                      CareBeaconCard(
                        borderColor: code.isExpired
                            ? CareBeaconColors.moderateRiskBorder
                            : CareBeaconColors.border,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    '6-Digit Pairing Code',
                                    style:
                                        Theme.of(context).textTheme.titleMedium,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: HealthStatusBadge(
                                    label: code.isExpired
                                        ? 'Expired'
                                        : 'Expires ${code.expiresAt.formattedTime}',
                                    icon: code.isExpired
                                        ? Icons.timer_off_outlined
                                        : Icons.timer_outlined,
                                    foreground: code.isExpired
                                        ? CareBeaconColors.highRisk
                                        : CareBeaconColors.pine,
                                    background: code.isExpired
                                        ? CareBeaconColors.highRiskBg
                                        : CareBeaconColors.pineSoft,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                vertical: 14,
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color: CareBeaconColors.subtleWell,
                                borderRadius: CareBeaconRadii.inputBorder,
                              ),
                              child: Center(
                                child: Text(
                                  code.formattedCode,
                                  key: const ValueKey('pairing_code_text'),
                                  style: CareBeaconTheme.monoCode(
                                    fontSize: 28,
                                    color: code.isExpired
                                        ? CareBeaconColors.inkSubtle
                                        : CareBeaconColors.pine,
                                  ),
                                ),
                              ),
                            ),
                            if (code.isExpired) ...[
                              const SizedBox(height: 8),
                              const Text(
                                'Code expired after 15 minutes. Tap New Code to generate a fresh pairing code.',
                                style: TextStyle(
                                  color: CareBeaconColors.highRisk,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: CareBeaconButton(
                                    label: 'Copy Code',
                                    icon: Icons.copy_rounded,
                                    variant: CareBeaconButtonVariant.secondary,
                                    onPressed: code.isExpired
                                        ? null
                                        : () async {
                                            await Clipboard.setData(
                                              ClipboardData(text: code.code),
                                            );
                                            if (!context.mounted) return;
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(
                                              const SnackBar(
                                                content: Text(
                                                  '6-digit pairing code copied.',
                                                ),
                                              ),
                                            );
                                          },
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: CareBeaconButton(
                                    key: const ValueKey('pairing_new_code_btn'),
                                    label: 'New Code',
                                    icon: Icons.refresh_rounded,
                                    onPressed: viewModel.generatePairingCode,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 14),
                      const CareBeaconSectionHeader(
                        title: 'Authorized View-Only Caregivers',
                      ),
                      const SizedBox(height: 8),
                      if (caregivers.isEmpty)
                        CareBeaconCard(
                          child: Text(
                            'No active caregivers linked. Share a 6-digit pairing code above to grant strictly View-Only access.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        )
                      else
                        for (final cg in caregivers) ...[
                          CareBeaconCard(
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${cg.name} (${cg.relationship})',
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'View-Only · Linked ${cg.linkedAt.formattedDate(lang)}',
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                CareBeaconButton(
                                  key: ValueKey('revoke_caregiver_${cg.id}'),
                                  label: 'Revoke',
                                  fullWidth: false,
                                  variant: CareBeaconButtonVariant.ghost,
                                  onPressed: () =>
                                      _revokeCaregiver(context, cg),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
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

class _AlertCard extends StatelessWidget {
  const _AlertCard({
    required this.alert,
    required this.lang,
    required this.onSeekingHelp,
    required this.onIgnore,
  });

  final HealthAlert alert;
  final String lang;
  final VoidCallback onSeekingHelp;
  final VoidCallback onIgnore;

  @override
  Widget build(BuildContext context) {
    final bool isPending =
        !alert.isStaleDataNotice && alert.responseStatus == AlertResponseStatus.pending;

    return CareBeaconCard(
      borderColor: alert.isStaleDataNotice
          ? CareBeaconColors.staleBorder
          : (alert.level == RiskLevel.highEmergency
              ? CareBeaconColors.highRiskBorder
              : CareBeaconColors.moderateRiskBorder),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              alert.isStaleDataNotice
                  ? HealthStatusBadge.stale('Watch Offline · Non-Clinical')
                  : HealthStatusBadge.fromRisk(alert.level),
              HealthStatusBadge(
                label: alert.responseStatus.label,
                icon: alert.responseStatus == AlertResponseStatus.seekingHelp
                    ? Icons.check_circle_outline_rounded
                    : (alert.responseStatus == AlertResponseStatus.ignore
                        ? Icons.do_not_disturb_on_outlined
                        : Icons.pending_outlined),
                foreground: CareBeaconColors.inkPrimary,
                background: CareBeaconColors.subtleWell,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(alert.title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 4),
          Text(alert.explanation, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 6),
          Text(
            'Triggered ${alert.triggeredAt.formattedDayOrDate(lang)}, ${alert.triggeredAt.formattedTime}'
            '${alert.respondedBy != null ? ' · ${alert.responseStatus.label} by ${alert.respondedBy}' : ''}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (alert.cooldownNotice.isUsable) ...[
            const SizedBox(height: 4),
            Text(
              alert.cooldownNotice!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: CareBeaconColors.pine,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
          if (isPending) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: CareBeaconButton(
                    key: ValueKey('alert_seeking_help_${alert.id}'),
                    label: 'Seeking Help',
                    onPressed: onSeekingHelp,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: CareBeaconButton(
                    key: ValueKey('alert_ignore_${alert.id}'),
                    label: 'Ignore',
                    variant: CareBeaconButtonVariant.secondary,
                    onPressed: onIgnore,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
