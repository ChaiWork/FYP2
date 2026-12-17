import 'package:flutter/material.dart';
import '../../domain/models/health_models.dart';
import '../theme/carebeacon_theme.dart';
import '../theme/carebeacon_tokens.dart';
import '../utils/ui_essentials_extensions.dart';
import 'carebeacon_core_widgets.dart';

/// Never communicates risk by color alone: always pairs icon + text label + accessible contrast.
class HealthStatusBadge extends StatelessWidget {
  const HealthStatusBadge({
    super.key,
    required this.label,
    required this.icon,
    required this.foreground,
    required this.background,
    this.borderColor,
  });

  factory HealthStatusBadge.fromRisk(RiskLevel level) {
    switch (level) {
      case RiskLevel.lowFit:
        return const HealthStatusBadge(
          label: 'Low · Fit',
          icon: Icons.check_circle_outline_rounded,
          foreground: CareBeaconColors.lowRisk,
          background: CareBeaconColors.lowRiskBg,
          borderColor: CareBeaconColors.lowRiskBorder,
        );
      case RiskLevel.moderateUnfit:
        return const HealthStatusBadge(
          label: 'Moderate · Unfit',
          icon: Icons.warning_amber_rounded,
          foreground: CareBeaconColors.moderateRisk,
          background: CareBeaconColors.moderateRiskBg,
          borderColor: CareBeaconColors.moderateRiskBorder,
        );
      case RiskLevel.highEmergency:
        return const HealthStatusBadge(
          label: 'High · Emergency',
          icon: Icons.error_outline_rounded,
          foreground: CareBeaconColors.highRisk,
          background: CareBeaconColors.highRiskBg,
          borderColor: CareBeaconColors.highRiskBorder,
        );
    }
  }

  factory HealthStatusBadge.stale(String label) {
    return HealthStatusBadge(
      label: label,
      icon: Icons.watch_off_outlined,
      foreground: CareBeaconColors.stale,
      background: CareBeaconColors.staleBg,
      borderColor: CareBeaconColors.staleBorder,
    );
  }

  final String label;
  final IconData icon;
  final Color foreground;
  final Color background;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: CareBeaconRadii.pillBorder,
        border: borderColor != null ? Border.all(color: borderColor!) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: foreground,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Primary risk hero banner with plain-language rationale (`CB_03_05`, `CB_03_06`).
class RiskStatusBanner extends StatelessWidget {
  const RiskStatusBanner({
    super.key,
    required this.risk,
    this.onSeekingHelp,
    this.onIgnore,
    this.onOpenEmergency,
  });

  final RiskAssessmentSummary risk;
  final VoidCallback? onSeekingHelp;
  final VoidCallback? onIgnore;
  final VoidCallback? onOpenEmergency;

  @override
  Widget build(BuildContext context) {
    final Color railColor;
    final Color border;
    final Color accent;
    switch (risk.level) {
      case RiskLevel.lowFit:
        railColor = CareBeaconColors.lowRisk;
        border = CareBeaconColors.lowRiskBorder;
        accent = CareBeaconColors.lowRisk;
      case RiskLevel.moderateUnfit:
        railColor = CareBeaconColors.moderateRiskAccent;
        border = CareBeaconColors.moderateRiskBorder;
        accent = CareBeaconColors.moderateRisk;
      case RiskLevel.highEmergency:
        railColor = CareBeaconColors.highRisk;
        border = CareBeaconColors.highRiskBorder;
        accent = CareBeaconColors.highRisk;
    }

    return Container(
      decoration: BoxDecoration(
        color: CareBeaconColors.surface,
        borderRadius: CareBeaconRadii.cardBorder,
        border: Border.all(color: border, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          // Signature CareBeacon 4.5px left semantic rail (Figma M3)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 4.5,
            child: ColoredBox(color: railColor),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    HealthStatusBadge.fromRisk(risk.level),
                    if (risk.dailyAlertCount > 0)
                      Text(
                        'Alert #${risk.dailyAlertCount} Today',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  risk.explanation,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: CareBeaconColors.inkPrimary,
                      ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  children: [
                    const Text(
                      '30d normal: 68-80 (avg 76)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: CareBeaconColors.pineAccent,
                      ),
                    ),
                    Text(
                      '${risk.anomalyDurationHours}h duration',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: CareBeaconRadii.pillBorder,
                  child: SizedBox(
                    height: 6,
                    child: Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: Container(color: CareBeaconColors.subtleWell),
                        ),
                        Expanded(
                          flex: 4,
                          child: Container(
                            color: CareBeaconColors.pineAccent
                                .withValues(alpha: 0.45),
                          ),
                        ),
                        Expanded(
                          flex: 3,
                          child: Container(color: railColor),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                MeasurementTimestamp(
                  timestamp: risk.assessedAt,
                  prefix: 'Assessed',
                ),
                if (risk.level == RiskLevel.highEmergency &&
                    onOpenEmergency != null) ...[
                  const SizedBox(height: 14),
                  CareBeaconButton(
                    label: 'Open Urgent 999 Guidance',
                    icon: Icons.emergency_outlined,
                    variant: CareBeaconButtonVariant.danger,
                    onPressed: onOpenEmergency,
                  ),
                ] else if (onSeekingHelp != null && onIgnore != null) ...[
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: CareBeaconButton(
                          label: 'Seeking Help',
                          variant: CareBeaconButtonVariant.primary,
                          onPressed: onSeekingHelp,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: CareBeaconButton(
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
          ),
        ],
      ),
    );
  }
}

/// Human-readable timestamp chip (`DateTimeX` from `/flutter-ui-essentials`).
class MeasurementTimestamp extends StatelessWidget {
  const MeasurementTimestamp({
    super.key,
    required this.timestamp,
    this.prefix = 'Updated',
  });

  final DateTime? timestamp;
  final String prefix;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final formatted = timestamp == null
        ? 'No recent timestamp'
        : '${timestamp.formattedDayOrDate(lang)}, ${timestamp.formattedTime}';
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.schedule_rounded,
          size: 14,
          color: CareBeaconColors.inkMuted,
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            '$prefix $formatted',
            style: Theme.of(context).textTheme.bodySmall,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Individual vital metric card for the six-metric dashboard (`CB_03_01`).
/// Uses tabular numerals, humanized counts, missing-value protection (`orPlaceholder`),
/// and clear distinction between wearable estimates and manual home-cuff BP.
class VitalMetricCard extends StatelessWidget {
  const VitalMetricCard({
    super.key,
    required this.reading,
    this.onTap,
  });

  final HealthMetricReading reading;
  final VoidCallback? onTap;

  String _displayValue() {
    if (!reading.isAvailable) return '-';
    if (reading.type == HealthMetricType.steps && reading.numericValue != null) {
      return reading.numericValue!.round().humanizedCount();
    }
    return reading.formattedValue.orPlaceholder();
  }

  @override
  Widget build(BuildContext context) {
    final bool elevated = reading.isAvailable && reading.isElevated;
    final Color borderColor = !reading.isAvailable
        ? CareBeaconColors.staleBorder
        : (elevated ? CareBeaconColors.moderateRiskBorder : CareBeaconColors.border);
    final Color accentColor = !reading.isAvailable
        ? CareBeaconColors.stale
        : (elevated ? CareBeaconColors.moderateRisk : CareBeaconColors.pine);

    final Color railColor = !reading.isAvailable
        ? CareBeaconColors.stale
        : (elevated ? CareBeaconColors.moderateRiskAccent : CareBeaconColors.lowRisk);

    return Container(
      decoration: BoxDecoration(
        color: CareBeaconColors.surface,
        borderRadius: CareBeaconRadii.cardBorder,
        border: Border.all(color: borderColor, width: 1),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 4,
                child: ColoredBox(color: railColor),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            reading.type.label,
                            style: Theme.of(context)
                                .textTheme
                                .labelMedium
                                ?.copyWith(
                                  color: CareBeaconColors.inkPrimary,
                                ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          !reading.isAvailable
                              ? Icons.help_outline_rounded
                              : (elevated
                                  ? Icons.warning_amber_rounded
                                  : Icons.check_rounded),
                          size: 16,
                          color: accentColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    if (!reading.isAvailable) ...[
                      Text(
                        'Unavailable',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: CareBeaconColors.stale),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        reading.unavailableReason
                            .orPlaceholder('No watch record'),
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ] else ...[
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Flexible(
                            child: Text(
                              _displayValue(),
                              style: CareBeaconTheme.vitalNumber(
                                fontSize:
                                    reading.type ==
                                            HealthMetricType.bloodPressure
                                        ? 21
                                        : 25,
                                color: CareBeaconColors.inkPrimary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            reading.type.unit,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        reading.baselineComparison,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontSize: 13,
                              color: elevated
                                  ? CareBeaconColors.moderateRisk
                                  : CareBeaconColors.lowRisk,
                              fontWeight: FontWeight.w600,
                            ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: reading.isManual
                            ? CareBeaconColors.infoBg
                            : CareBeaconColors.subtleWell,
                        borderRadius: CareBeaconRadii.pillBorder,
                      ),
                      child: Text(
                        reading.isManual
                            ? 'Manual Cuff'
                            : reading.type.sourceLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: reading.isManual
                              ? CareBeaconColors.info
                              : CareBeaconColors.inkMuted,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Rolling 30-day personal baseline & calibration card (`CB_02_03`).
class PersonalBaselineCard extends StatelessWidget {
  const PersonalBaselineCard({
    super.key,
    required this.baseline,
    this.onTap,
  });

  final PersonalBaseline baseline;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    final progress = (baseline.daysCollected / 30).clamp(0.0, 1.0);
    return CareBeaconCard(
      onTap: onTap,
      backgroundColor: CareBeaconColors.subtleWell,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.insights_rounded,
                size: 20,
                color: CareBeaconColors.pine,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  baseline.isCalibrating
                      ? 'Learning Your 30-Day Normal (Day ${baseline.daysCollected}/30)'
                      : '30-Day Personal Baseline Active',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (baseline.isCalibrating) ...[
            ClipRRect(
              borderRadius: CareBeaconRadii.pillBorder,
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: CareBeaconColors.border,
                valueColor:
                    const AlwaysStoppedAnimation<Color>(CareBeaconColors.pine),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${baseline.daysRemaining} days left for personalized baseline alerts. Until Day 30, CareBeacon protects you using clinically validated adult ranges (HR 60–90 bpm, SpO2 >= 95%, Sleep 6–9h).',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ] else ...[
            Text(
              'Personal Normal: HR ${baseline.restingHrLow.round()}–${baseline.restingHrHigh.round()} bpm (avg ${baseline.restingHrAvg.round()}) · SpO2 ${baseline.spo2Avg.toStringAsFixed(1)}% · Sleep ${baseline.sleepAvgHrs.toStringAsFixed(1)}h · Steps ${baseline.stepsAvg.humanizedCount()}',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: CareBeaconColors.inkPrimary,
                  ),
            ),
            if (baseline.lastRecalibratedAt != null) ...[
              const SizedBox(height: 6),
              Text(
                'Post-illness recalibrated ${baseline.lastRecalibratedAt.formattedDate(lang)} — ${baseline.recalibrationNote.orPlaceholder()}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ],
        ],
      ),
    );
  }
}

/// Interactive trend chart clearly separating missing (`null`) points from `0` readings (`CB_03_02`).
class HealthTrendChart extends StatelessWidget {
  const HealthTrendChart({
    super.key,
    required this.points,
    required this.unit,
    required this.baselineLabel,
  });

  final List<HealthTrendPoint> points;
  final String unit;
  final String baselineLabel;

  @override
  Widget build(BuildContext context) {
    final validValues =
        points.map((e) => e.value).whereType<double>().toList();
    if (validValues.isEmpty) {
      return CareBeaconCard(
        child: Text(
          'No recorded readings in this period.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      );
    }
    final hasMissing = points.any((e) => e.value == null);

    return CareBeaconCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 190,
            width: double.infinity,
            child: CustomPaint(
              painter: _TrendPainter(points: points),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: points
                .map(
                  (p) => Flexible(
                    child: Text(
                      p.label,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 14,
            runSpacing: 6,
            children: [
              _LegendItem(
                color: CareBeaconColors.pine,
                label: 'Current reading ($unit)',
              ),
              _LegendItem(
                color: CareBeaconColors.pineAccent.withValues(alpha: 0.35),
                label: baselineLabel,
              ),
              const _LegendItem(
                color: CareBeaconColors.moderateRiskAccent,
                label: 'Abnormal peak',
              ),
              if (hasMissing)
                const _LegendItem(
                  color: CareBeaconColors.stale,
                  label: 'Gap = Missing data (not 0)',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontSize: 13)),
      ],
    );
  }
}

class _TrendPainter extends CustomPainter {
  _TrendPainter({required this.points});
  final List<HealthTrendPoint> points;

  @override
  void paint(Canvas canvas, Size size) {
    final vals = <double>[
      ...points.map((e) => e.value).whereType<double>(),
      ...points.map((e) => e.baselineValue).whereType<double>(),
    ];
    if (vals.isEmpty) return;
    final minVal = vals.reduce((a, b) => a < b ? a : b) * 0.92;
    final maxVal = vals.reduce((a, b) => a > b ? a : b) * 1.06;
    final range = (maxVal - minVal).abs() < 0.01 ? 1.0 : (maxVal - minVal);

    const leftPad = 36.0;
    const rightPad = 12.0;
    const topPad = 14.0;
    const bottomPad = 12.0;
    final chartW = size.width - leftPad - rightPad;
    final chartH = size.height - topPad - bottomPad;

    double yFor(double v) => topPad + chartH - ((v - minVal) / range) * chartH;
    double xFor(int idx) => points.length <= 1
        ? leftPad + chartW / 2
        : leftPad + (idx / (points.length - 1)) * chartW;

    // Grid lines & Y-axis ticks
    final gridPaint = Paint()
      ..color = CareBeaconColors.border
      ..strokeWidth = 1;
    for (int i = 0; i <= 2; i++) {
      final frac = i / 2;
      final tickVal = minVal + (1 - frac) * range;
      final y = topPad + frac * chartH;
      canvas.drawLine(Offset(leftPad, y), Offset(size.width - rightPad, y), gridPaint);
      final tp = TextPainter(
        text: TextSpan(
          text: tickVal >= 100
              ? tickVal.round().toString()
              : tickVal.toStringAsFixed(0),
          style: const TextStyle(color: CareBeaconColors.inkMuted, fontSize: 11),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - 6));
    }

    // 30-day personal baseline band
    final baseVal = points.firstWhere(
      (p) => p.baselineValue != null,
      orElse: () => points.first,
    ).baselineValue;
    if (baseVal != null) {
      final by = yFor(baseVal);
      final bandPaint = Paint()
        ..color = CareBeaconColors.pineSoft
        ..style = PaintingStyle.fill;
      canvas.drawRect(
        Rect.fromLTRB(leftPad, (by - 12).clamp(topPad, size.height - bottomPad),
            size.width - rightPad, (by + 12).clamp(topPad, size.height - bottomPad)),
        bandPaint,
      );
      final baseLinePaint = Paint()
        ..color = CareBeaconColors.pineAccent
        ..strokeWidth = 1.5;
      canvas.drawLine(
        Offset(leftPad, by),
        Offset(size.width - rightPad, by),
        baseLinePaint,
      );
    }

    // Connect contiguous non-null readings (gaps break line to distinguish missing data from 0)
    final linePaint = Paint()
      ..color = CareBeaconColors.pine
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;

    Offset? prev;
    for (int i = 0; i < points.length; i++) {
      final v = points[i].value;
      if (v == null) {
        prev = null; // Explicitly break the line on missing reading
        continue;
      }
      final cur = Offset(xFor(i), yFor(v));
      if (prev != null) {
        canvas.drawLine(prev, cur, linePaint);
      }
      prev = cur;
    }

    // Draw data point dots
    for (int i = 0; i < points.length; i++) {
      final p = points[i];
      if (p.value == null) continue;
      final c = Offset(xFor(i), yFor(p.value!));
      final dotColor = p.isAbnormal
          ? CareBeaconColors.moderateRiskAccent
          : CareBeaconColors.pine;
      canvas.drawCircle(c, 5.5, Paint()..color = Colors.white);
      canvas.drawCircle(c, 4.0, Paint()..color = dotColor);
    }
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) =>
      oldDelegate.points != points;
}

/// Wearable & Health Connect status strip card (`CB_02_01`, `CB_02_02`).
class HealthConnectStatusCard extends StatelessWidget {
  const HealthConnectStatusCard({
    super.key,
    required this.snapshot,
    this.onTap,
  });

  final HealthConnectSnapshot snapshot;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool isHealthy = snapshot.status == HealthConnectStatus.connected;
    final Color bg = isHealthy
        ? CareBeaconColors.surface
        : (snapshot.status == HealthConnectStatus.permissionDenied
            ? CareBeaconColors.moderateRiskBg
            : CareBeaconColors.staleBg);
    final Color border = isHealthy
        ? CareBeaconColors.border
        : (snapshot.status == HealthConnectStatus.permissionDenied
            ? CareBeaconColors.moderateRiskBorder
            : CareBeaconColors.staleBorder);

    return CareBeaconCard(
      onTap: onTap,
      backgroundColor: bg,
      borderColor: border,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isHealthy
                  ? CareBeaconColors.pineSoft
                  : CareBeaconColors.surface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isHealthy
                  ? Icons.watch_rounded
                  : Icons.sync_problem_rounded,
              color: isHealthy ? CareBeaconColors.pine : CareBeaconColors.stale,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  snapshot.deviceName,
                  style: Theme.of(context).textTheme.titleMedium,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${snapshot.status.label}${snapshot.batteryPercent != null ? ' · ${snapshot.batteryPercent}% battery' : ''}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 2),
                MeasurementTimestamp(
                  timestamp: snapshot.lastSyncedAt,
                  prefix: 'Synced',
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: CareBeaconColors.inkMuted,
          ),
        ],
      ),
    );
  }
}

/// Explicitly informs the user that missing watch metrics are NOT clinical deterioration (`CB_02_02`).
class MissingDataCard extends StatelessWidget {
  const MissingDataCard({
    super.key,
    required this.message,
    this.onManageSync,
  });

  final String message;
  final VoidCallback? onManageSync;

  @override
  Widget build(BuildContext context) {
    return CareBeaconCard(
      backgroundColor: CareBeaconColors.infoBg,
      borderColor: CareBeaconColors.infoBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.info_outline_rounded, color: CareBeaconColors.info),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Missing Data Is Not Health Deterioration',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: CareBeaconColors.info,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
          if (onManageSync != null) ...[
            const SizedBox(height: 12),
            CareBeaconButton(
              label: 'Check Watch Sync & Permissions',
              variant: CareBeaconButtonVariant.secondary,
              onPressed: onManageSync,
            ),
          ],
        ],
      ),
    );
  }
}

/// Displays a manually entered home arm-cuff BP record clearly distinct from watch estimates.
class ManualBloodPressureCard extends StatelessWidget {
  const ManualBloodPressureCard({
    super.key,
    required this.record,
    this.onLogNew,
  });

  final BloodPressureRecord record;
  final VoidCallback? onLogNew;

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return CareBeaconCard(
      backgroundColor: CareBeaconColors.surface,
      borderColor: record.isElevated
          ? CareBeaconColors.moderateRiskBorder
          : CareBeaconColors.border,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${record.systolic}/${record.diastolic} mmHg',
                  style: CareBeaconTheme.vitalNumber(
                    fontSize: 22,
                    color: record.isElevated
                        ? CareBeaconColors.moderateRisk
                        : CareBeaconColors.inkPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${record.recordedAt.formattedDateTime(lang)} · ${record.note.orPlaceholder('Manual home cuff')}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (onLogNew != null)
            CareBeaconButton(
              label: 'Log BP',
              fullWidth: false,
              variant: CareBeaconButtonVariant.secondary,
              onPressed: onLogNew,
            ),
        ],
      ),
    );
  }
}
