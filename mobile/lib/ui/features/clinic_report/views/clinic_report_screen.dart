import 'package:flutter/material.dart';
import '../../../../core/theme/carebeacon_tokens.dart';
import '../../../../core/utils/ui_essentials_extensions.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/carebeacon_ai_and_system_widgets.dart';
import '../../../../core/widgets/carebeacon_core_widgets.dart';
import '../../../shared/carebeacon_app_view_model.dart';

/// Clinic Summary PDF Export & Preview screen (`A14` / `W3`, `CB_03_08`).
///
/// Generates a real A4 PDF via `ClinicPdfService` (`pdf` + `printing`) and opens
/// the native Android share/save sheet. There is no separate doctor portal.
class ClinicReportScreen extends StatelessWidget {
  const ClinicReportScreen({super.key, required this.viewModel});
  final CareBeaconAppViewModel viewModel;

  static const List<int> _windows = [7, 14, 30];

  Future<void> _exportAndShare(BuildContext context) async {
    try {
      await viewModel.shareClinicPdf();
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not export PDF right now: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: const CareBeaconAppBar(title: 'Clinic Summary PDF'),
      body: ListenableBuilder(
        listenable: viewModel,
        builder: (context, _) {
          final days = viewModel.selectedPdfWindowDays;
          final now = DateTime.now();
          final start = now.subtract(Duration(days: days));
          final p = viewModel.profile;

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
                      Text(
                        'Doctor-Ready Clinic Summary',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Export a structured A4 PDF summarizing your 6 metrics, 30-day personal baseline, manual arm-cuff BP log, optional check-ins, and alert responses for clinic consultations.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Select Report Date Range',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<int>(
                        segments: _windows
                            .map((w) => ButtonSegment<int>(
                                  value: w,
                                  label: Text('$w Days'),
                                ))
                            .toList(),
                        selected: {days},
                        onSelectionChanged: (s) =>
                            viewModel.selectPdfWindowDays(s.first),
                      ),
                      const SizedBox(height: 16),

                      // Report Preview Card
                      CareBeaconCard(
                        borderColor: CareBeaconColors.borderStrong,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'A4 Report Preview · ${start.formattedDate(lang)} – ${now.formattedDate(lang)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelLarge
                                  ?.copyWith(color: CareBeaconColors.pine),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Patient: ${viewModel.currentUser?.fullName ?? 'Mdm. Aminah Ahmad'} (${p.age} ${p.biologicalSex}) · ${p.chronicCondition.label}\n'
                              'Current Risk Tier: ${viewModel.riskSummary.level.label}\n'
                              'Baseline Coverage: ${viewModel.baseline.daysCollected}/30 days',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: CareBeaconColors.inkPrimary,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            const Divider(),
                            const SizedBox(height: 10),
                            for (final m in viewModel.metrics)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      m.type.label,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium,
                                    ),
                                    Text(
                                      m.isAvailable
                                          ? '${m.formattedValue.orPlaceholder()} ${m.type.unit}'
                                          : 'Unavailable',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelLarge,
                                    ),
                                  ],
                                ),
                              ),
                            const SizedBox(height: 8),
                            Text(
                              'Includes ${viewModel.bpHistory.length} manual arm-cuff BP logs, ${viewModel.alerts.length} alert records, and mandatory Malaysia Non-MDA + Non-Diagnostic clinical header.',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      const SafetyWarningCard(),
                      const SizedBox(height: 20),
                      CareBeaconButton(
                        key: const ValueKey('pdf_generate_share_btn'),
                        label: 'Generate & Share Clinic Summary PDF',
                        icon: Icons.share_rounded,
                        isLoading: viewModel.isGeneratingPdf,
                        onPressed: () => _exportAndShare(context),
                      ),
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
