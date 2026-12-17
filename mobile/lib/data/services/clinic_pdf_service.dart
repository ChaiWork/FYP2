import 'dart:typed_data';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../domain/models/health_models.dart';

/// Generates and shares a genuine clinic-ready A4 PDF (`CB_03_08`).
///
/// Stamped with the mandatory Malaysia Non-MDA wearable hardware disclaimer
/// and non-diagnostic AI limitation header for doctor consultations.
class ClinicPdfService {
  Future<Uint8List> buildClinicSummaryPdf({
    required UserAccount user,
    required HealthProfile profile,
    required RiskAssessmentSummary risk,
    required PersonalBaseline baseline,
    required List<HealthMetricReading> metrics,
    required List<BloodPressureRecord> bpHistory,
    required List<HealthAlert> alerts,
    required List<SymptomMoodCheckIn> checkIns,
    required int windowDays,
  }) async {
    final doc = pw.Document(
      title: 'CareBeacon Clinic Summary Report',
      author: 'CareBeacon Health Monitoring Platform',
    );

    final now = DateTime.now();
    final start = now.subtract(Duration(days: windowDays));
    final dateFmt = DateFormat('d MMM yyyy');
    final dtFmt = DateFormat('d MMM yyyy, HH:mm');

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          // Header
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'CareBeacon - Clinic Summary Report',
                    style: pw.TextStyle(
                      fontSize: 18,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColor.fromHex('#0B4F4A'),
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    'Window: ${dateFmt.format(start)} - ${dateFmt.format(now)} ($windowDays Days)',
                    style: const pw.TextStyle(fontSize: 10),
                  ),
                ],
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: PdfColor.fromHex('#9A4D09')),
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Text(
                  'CURRENT TIER: ${risk.level.label.toUpperCase()}',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 12),

          // Mandatory Non-MDA & Non-Diagnostic Header Box
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#FFF7E6'),
              border: pw.Border.all(color: PdfColor.fromHex('#D97706')),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Text(
              'CLINICAL LIMITATION HEADER: Consumer smartwatch readings (HR, SpO2, Steps, Stress, Sleep) are approximate estimates from non-MDA (Malaysia KKM/SIRIM) devices and may be affected by motion, skin perfusion, or battery level. Blood pressure values below are manually entered home arm-cuff readings. CareBeacon is non-diagnostic and supports physician consultation only.',
              style: const pw.TextStyle(fontSize: 8.5, lineSpacing: 2),
            ),
          ),
          pw.SizedBox(height: 14),

          // Patient Profile Summary
          pw.Text(
            '1. Monitored Individual Summary',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Text(
            'Name: ${user.fullName}  |  Age/Sex: ${profile.age} / ${profile.biologicalSex}  |  Chronic Profile: ${profile.chronicCondition.label}\n'
            'Emergency Contact: ${profile.emergencyContactName} (${profile.emergencyContactPhone})  |  Baseline Window: ${baseline.daysCollected}/30 days',
            style: const pw.TextStyle(fontSize: 9.5, lineSpacing: 3),
          ),
          pw.SizedBox(height: 14),

          // 6 Metrics Table
          pw.Text(
            '2. Latest Six Health Metrics vs. 30-Day Personal Baseline',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
            ),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#EEF3F1'),
            ),
            headers: const [
              'Metric',
              'Latest Value',
              'Source',
              '30d Baseline / Reference',
              'Status',
            ],
            data: metrics.map((m) {
              final valText = m.isAvailable && m.formattedValue != null
                  ? '${m.formattedValue} ${m.type.unit}'
                  : 'Unavailable';
              return [
                m.type.label,
                valText,
                m.isManual ? 'Manual Arm-Cuff' : m.type.sourceLabel,
                m.baselineComparison,
                m.isElevated ? 'Elevated' : (m.isAvailable ? 'Within Range' : 'Missing'),
              ];
            }).toList(),
          ),
          pw.SizedBox(height: 14),

          // Manual BP Log
          pw.Text(
            '3. Manual Home Arm-Cuff Blood Pressure Log',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          if (bpHistory.isEmpty)
            pw.Text(
              'No manual home-cuff blood pressure readings logged in this window.',
              style: const pw.TextStyle(fontSize: 9),
            )
          else
            pw.TableHelper.fromTextArray(
              headerStyle: pw.TextStyle(
                fontSize: 9,
                fontWeight: pw.FontWeight.bold,
              ),
              cellStyle: const pw.TextStyle(fontSize: 9),
              headerDecoration: pw.BoxDecoration(
                color: PdfColor.fromHex('#EEF3F1'),
              ),
              headers: const ['Timestamp', 'Systolic/Diastolic', 'Tag', 'Note'],
              data: bpHistory.take(8).map((bp) {
                return [
                  dtFmt.format(bp.recordedAt),
                  '${bp.systolic}/${bp.diastolic} mmHg',
                  bp.isElevated ? 'Elevated (>=135/85)' : 'Normal',
                  bp.note ?? 'Home arm-cuff',
                ];
              }).toList(),
            ),
          pw.SizedBox(height: 14),

          // Alert & Response History
          pw.Text(
            '4. Alert History & Seeking Help / Ignore Responses',
            style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.TableHelper.fromTextArray(
            headerStyle: pw.TextStyle(
              fontSize: 9,
              fontWeight: pw.FontWeight.bold,
            ),
            cellStyle: const pw.TextStyle(fontSize: 9),
            headerDecoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#EEF3F1'),
            ),
            headers: const ['Time', 'Tier', 'Summary', 'Response'],
            data: alerts.map((a) {
              return [
                dtFmt.format(a.triggeredAt),
                a.isStaleDataNotice ? 'Watch Offline (Non-Clinical)' : a.level.label,
                a.explanation,
                '${a.responseStatus.label}${a.respondedBy != null ? ' (${a.respondedBy})' : ''}',
              ];
            }).toList(),
          ),
          if (checkIns.isNotEmpty) ...[
            pw.SizedBox(height: 14),
            pw.Text(
              '5. Optional Mood & Symptom Check-In Notes',
              style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 6),
            for (final c in checkIns.take(5))
              pw.Padding(
                padding: const pw.EdgeInsets.only(bottom: 4),
                child: pw.Text(
                  '* ${dtFmt.format(c.recordedAt)} - ${c.moodTag}${c.notes != null && c.notes!.isNotEmpty ? ': ${c.notes}' : ''}',
                  style: const pw.TextStyle(fontSize: 9),
                ),
              ),
          ],
          pw.SizedBox(height: 16),
          pw.Divider(),
          pw.Text(
            'Generated by CareBeacon Mobile (${risk.isDemoData ? 'Demo Dataset' : 'Synced Telemetry'}) on ${dtFmt.format(now)}. Optional ECG: Not recorded on current watch.',
            style: const pw.TextStyle(fontSize: 8),
          ),
        ],
      ),
    );

    return doc.save();
  }

  /// Opens the native Android Share / Save PDF dialog.
  Future<void> sharePdf(Uint8List bytes, {required int windowDays}) async {
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'CareBeacon_Clinic_Summary_${windowDays}d.pdf',
    );
  }
}
