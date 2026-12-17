import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/carebeacon_tokens.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/carebeacon_core_widgets.dart';
import '../../../../core/widgets/carebeacon_health_widgets.dart';
import '../../../../domain/models/health_models.dart';
import '../../../shared/carebeacon_app_view_model.dart';
import '../../../shared/help_guide_sheet.dart';

/// Daily, Weekly & 30-Day Health Trends vs. Personal Baseline (`M4_Health_Analytics`, `CB_03_02`).
///
/// Follows `/flutter-ui-essentials` edge-to-edge horizontal list rule:
/// outer scroll view has NO horizontal padding so the horizontal metric chip strip scrolls
/// all the way to the screen edges cleanly.
class HealthTrendsScreen extends StatelessWidget {
  const HealthTrendsScreen({super.key, required this.viewModel});
  final CareBeaconAppViewModel viewModel;

  static const List<String> _horizons = ['Daily', 'Weekly', '30-Day'];

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final metric = viewModel.selectedTrendMetric;
        final horizon = viewModel.selectedTrendHorizon;
        final points = viewModel.currentTrendPoints;
        final latestBp =
            viewModel.bpHistory.isNotEmpty ? viewModel.bpHistory.first : null;

        return Scaffold(
          body: Scrollbar(
            child: SingleChildScrollView(
              // No horizontal padding on scroll view so horizontal chip list is edge-to-edge
              padding: EdgeInsets.only(
                top: MediaQuery.viewPaddingOf(context).top + 14,
                bottom: BottomPadding.of(context, minimum: 24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Trends vs. 30d Normal',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ),
                        CareBeaconIconButton(
                          icon: Icons.help_outline_rounded,
                          tooltip: 'BP & Baseline Guide',
                          onPressed: () => showCareBeaconHelpSheet(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Daily / Weekly / 30-Day Horizon Selector
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: SegmentedButton<String>(
                      segments: _horizons
                          .map((h) => ButtonSegment<String>(
                                value: h,
                                label: Text(h),
                              ))
                          .toList(),
                      selected: {horizon},
                      onSelectionChanged: (sel) =>
                          viewModel.selectTrendHorizon(sel.first),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Edge-to-edge horizontal metric selector chips (`>= 48dp` height)
                  SizedBox(
                    height: 50,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: HealthMetricType.values.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final item = HealthMetricType.values[index];
                        final selected = item == metric;
                        return GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => viewModel.selectTrendMetric(item),
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            decoration: BoxDecoration(
                              color: selected
                                  ? CareBeaconColors.pine
                                  : CareBeaconColors.surface,
                              borderRadius: CareBeaconRadii.pillBorder,
                              border: Border.all(
                                color: selected
                                    ? CareBeaconColors.pine
                                    : CareBeaconColors.borderStrong,
                              ),
                            ),
                            child: Text(
                              item.label,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: selected
                                    ? Colors.white
                                    : CareBeaconColors.inkPrimary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CareBeaconSectionHeader(
                          title: '${metric.label} ($horizon)',
                          subtitle: metric == HealthMetricType.bloodPressure
                              ? 'Manually logged home arm-cuff readings (Asian home reference < 135/85 mmHg).'
                              : 'Compared against your rolling 30-day personal normal (${metric.sourceLabel}).',
                        ),
                        const SizedBox(height: 10),
                        HealthTrendChart(
                          points: points,
                          unit: metric.unit,
                          baselineLabel: '30d personal normal',
                        ),
                        const SizedBox(height: 16),
                        PersonalBaselineCard(baseline: viewModel.baseline),
                        const SizedBox(height: 16),
                        if (latestBp != null) ...[
                          const CareBeaconSectionHeader(
                            title: 'Latest Home Arm-Cuff BP',
                          ),
                          const SizedBox(height: 8),
                          ManualBloodPressureCard(
                            record: latestBp,
                            onLogNew: () => context.push('/blood-pressure'),
                          ),
                          const SizedBox(height: 16),
                        ],
                        CareBeaconButton(
                          key: const ValueKey('trends_export_pdf_btn'),
                          label: 'Export Clinic Summary PDF (7 / 14 / 30d)',
                          icon: Icons.picture_as_pdf_outlined,
                          onPressed: () => context.push('/clinic-report'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
