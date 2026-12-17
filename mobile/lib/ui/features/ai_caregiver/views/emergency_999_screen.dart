import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/carebeacon_tokens.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/carebeacon_core_widgets.dart';
import '../../../../core/widgets/carebeacon_health_widgets.dart';
import '../../../shared/carebeacon_app_view_model.dart';

/// Red-Flag 999 Emergency Takeover screen (`M5b_RedFlag_Emergency_999`, `CB_04_03`).
///
/// Matches Figma M5b visual hierarchy: bold solid Crimson header band, rose-tinted
/// "Read to 999 Operator" summary, numbered waiting steps (1/2/3), full 48dp Crimson
/// Call 999 CTA, Botanical Pine Call Emergency Contact CTA, and Safe Cancel guard.
class Emergency999Screen extends StatelessWidget {
  const Emergency999Screen({super.key, required this.viewModel});
  final CareBeaconAppViewModel viewModel;

  Future<void> _dial(BuildContext context, String number) async {
    final uri = Uri(scheme: 'tel', path: number.replaceAll(' ', ''));
    final launched = await launchUrl(uri);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please dial $number directly on your phone keypad.'),
        ),
      );
    }
  }

  Future<void> _confirmSafeCancel(BuildContext context) async {
    final confirmed = await showCareBeaconConfirmDialog(
      context: context,
      title: 'Cancel Emergency 999 Screen?',
      message:
          'Confirm that urgent symptoms (chest tightness, shortness of breath, or dizziness) have resolved. ${viewModel.profile.emergencyContactName} will receive an "I Am Safe" update.',
      confirmLabel: 'Yes, I Am Safe',
      cancelLabel: 'Keep 999 Screen Open',
    );
    if (!confirmed || !context.mounted) return;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final p = viewModel.profile;
    final userName = viewModel.currentUser?.fullName ?? 'Mdm. Aminah Ahmad';
    final latestBp =
        viewModel.bpHistory.isNotEmpty ? viewModel.bpHistory.first : null;

    return Scaffold(
      backgroundColor: CareBeaconColors.canvas,
      body: Scrollbar(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            bottom: BottomPadding.of(context, minimum: 24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Solid Crimson Emergency Header Band (matching Figma M5b)
              Container(
                color: CareBeaconColors.highRisk,
                padding: EdgeInsets.fromLTRB(
                  20,
                  MediaQuery.viewPaddingOf(context).top + 18,
                  20,
                  22,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: CareBeaconSpacing.maxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.spaceBetween,
                          children: [
                            const HealthStatusBadge(
                              label: 'High · Emergency',
                              icon: Icons.error_outline_rounded,
                              foreground: Colors.white,
                              background: Color(0xFF991B1B),
                            ),
                            HealthStatusBadge(
                              label: '${p.emergencyContactName} Alerted',
                              icon: Icons.check_rounded,
                              foreground: Colors.white,
                              background: CareBeaconColors.lowRisk,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Seek Immediate Medical Help',
                          style: Theme.of(context)
                              .textTheme
                              .headlineLarge
                              ?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Urgent symptoms reported. Routine AI chat is paused until you are safe.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: CareBeaconSpacing.maxContentWidth,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CareBeaconCard(
                          backgroundColor: CareBeaconColors.highRiskBg,
                          borderColor: CareBeaconColors.highRiskBorder,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Read to 999 Operator',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleMedium
                                    ?.copyWith(
                                      color: CareBeaconColors.highRisk,
                                    ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '$userName, ${p.age} ${p.biologicalSex}  |  ${p.chronicCondition.label}\n'
                                'HR 94 bpm, Watch SpO2 97%${latestBp != null ? ', Cuff BP ${latestBp.formatted} mmHg' : ''}\n'
                                'Address: ${p.homeAddress}',
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        const CareBeaconCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'While Waiting for Help',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              SizedBox(height: 10),
                              _NumberedStep(
                                number: '1',
                                text: 'Sit upright and loosen tight clothing.',
                              ),
                              SizedBox(height: 8),
                              _NumberedStep(
                                number: '2',
                                text:
                                    'Do not drive yourself to the clinic or walk alone.',
                              ),
                              SizedBox(height: 8),
                              _NumberedStep(
                                number: '3',
                                text:
                                    'Keep phone nearby so emergency responders or family can call back.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        CareBeaconButton(
                          key: const ValueKey('emergency_call_999_btn'),
                          label: 'Call 999 Emergency Services',
                          icon: Icons.call_rounded,
                          variant: CareBeaconButtonVariant.danger,
                          onPressed: () => _dial(context, '999'),
                        ),
                        const SizedBox(height: 12),
                        CareBeaconButton(
                          key: const ValueKey('emergency_call_caregiver_btn'),
                          label:
                              'Call ${p.emergencyContactName} (${p.emergencyContactPhone})',
                          icon: Icons.phone_in_talk_rounded,
                          variant: CareBeaconButtonVariant.primary,
                          onPressed: () => _dial(context, p.emergencyContactPhone),
                        ),
                        const SizedBox(height: 12),
                        CareBeaconButton(
                          key: const ValueKey('emergency_safe_cancel_btn'),
                          label: 'I Am Safe  |  Cancel Alert',
                          variant: CareBeaconButtonVariant.ghost,
                          onPressed: () => _confirmSafeCancel(context),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'CareBeacon is not an emergency medical device. Always dial 999 for life-threatening symptoms.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NumberedStep extends StatelessWidget {
  const _NumberedStep({required this.number, required this.text});
  final String number;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: CareBeaconColors.highRiskBg,
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: CareBeaconColors.highRisk,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}
