import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/carebeacon_tokens.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/carebeacon_ai_and_system_widgets.dart';
import '../../../../core/widgets/carebeacon_core_widgets.dart';
import '../../../shared/carebeacon_app_view_model.dart';

/// Mandatory dual-disclaimer onboarding consent gate (`M1b` / `A4`, `CB_03_03` & `CB_03_09`).
class DisclaimersScreen extends StatefulWidget {
  const DisclaimersScreen({super.key, required this.viewModel});
  final CareBeaconAppViewModel viewModel;

  @override
  State<DisclaimersScreen> createState() => _DisclaimersScreenState();
}

class _DisclaimersScreenState extends State<DisclaimersScreen> {
  bool _acknowledgedHardware = false;
  bool _acknowledgedAi = false;

  bool get _canContinue => _acknowledgedHardware && _acknowledgedAi;

  void _continue() {
    if (!_canContinue) return;
    widget.viewModel.acceptMandatoryDisclaimers();
    context.go('/profile-setup');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CareBeaconAppBar(
        title: 'Mandatory Safety Notices',
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: CareBeaconColors.pineSoft,
            borderRadius: CareBeaconRadii.pillBorder,
          ),
          child: const Text(
            'Step 2 of 4',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: CareBeaconColors.pine,
            ),
          ),
        ),
      ),
      body: Scrollbar(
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
                    'Review safety limits before continuing',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Both clinical safety acknowledgments are required by CareBeacon\'s validated design before monitoring begins.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 16),
                  const SafetyWarningCard(),
                  const SizedBox(height: 10),
                  CareBeaconCard(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: CheckboxListTile(
                      key: const ValueKey('disclaimer_hardware_checkbox'),
                      value: _acknowledgedHardware,
                      activeColor: CareBeaconColors.pine,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text(
                        'I understand consumer smartwatches are non-MDA approximate sensors (unlike clinical arm-cuff BP monitors).',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      onChanged: (v) =>
                          setState(() => _acknowledgedHardware = v ?? false),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const AIDisclaimerBanner(),
                  const SizedBox(height: 10),
                  CareBeaconCard(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: CheckboxListTile(
                      key: const ValueKey('disclaimer_ai_checkbox'),
                      value: _acknowledgedAi,
                      activeColor: CareBeaconColors.pine,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: const Text(
                        'I understand CareBeacon AI is non-diagnostic, never prescribes or adjusts medication, and I will dial 999 for emergencies.',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                      onChanged: (v) => setState(() => _acknowledgedAi = v ?? false),
                    ),
                  ),
                  const SizedBox(height: 24),
                  CareBeaconButton(
                    key: const ValueKey('disclaimer_continue_btn'),
                    label: _canContinue
                        ? 'Confirm Both Notices & Continue'
                        : 'Check Both Notices Above to Continue',
                    onPressed: _canContinue ? _continue : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
