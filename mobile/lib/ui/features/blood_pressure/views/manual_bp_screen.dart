import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/carebeacon_tokens.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/carebeacon_core_widgets.dart';
import '../../../../core/widgets/carebeacon_health_widgets.dart';
import '../../../shared/carebeacon_app_view_model.dart';
import '../../../shared/help_guide_sheet.dart';

/// Manual Home Arm-Cuff Blood Pressure entry, validation & history (`A8`, `M1c`, `CB_02_01`).
class ManualBpScreen extends StatefulWidget {
  const ManualBpScreen({super.key, required this.viewModel});
  final CareBeaconAppViewModel viewModel;

  @override
  State<ManualBpScreen> createState() => _ManualBpScreenState();
}

class _ManualBpScreenState extends State<ManualBpScreen> {
  final _formKey = GlobalKey<FormState>();
  final _sysCtrl = TextEditingController();
  final _diaCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  String? _validationBanner;
  bool _saving = false;

  @override
  void dispose() {
    _sysCtrl.dispose();
    _diaCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _validationBanner = null);

    if (!(_formKey.currentState?.validate() ?? false)) return;
    final sys = int.tryParse(_sysCtrl.text.trim());
    final dia = int.tryParse(_diaCtrl.text.trim());

    if (sys == null || dia == null) {
      setState(() => _validationBanner = 'Enter both systolic and diastolic numbers in mmHg.');
      return;
    }
    if (sys <= dia) {
      setState(() => _validationBanner =
          'Systolic (top number, $sys mmHg) must be higher than Diastolic (bottom number, $dia mmHg). Please check your cuff screen.');
      return;
    }
    if (sys < 70 || sys > 250 || dia < 40 || dia > 160) {
      setState(() => _validationBanner =
          'Reading $sys/$dia mmHg is outside plausible cuff bounds (Systolic 70–250, Diastolic 40–160 mmHg).');
      return;
    }

    setState(() => _saving = true);
    try {
      final saved = await widget.viewModel.addManualBloodPressure(
        systolic: sys,
        diastolic: dia,
        recordedAt: DateTime.now(),
        note: _noteCtrl.text.trim(),
      );
      _sysCtrl.clear();
      _diaCtrl.clear();
      _noteCtrl.clear();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 15),
          content: Text('Saved manual cuff BP ${saved.formatted} mmHg.'),
          action: SnackBarAction(
            label: 'Undo',
            textColor: CareBeaconColors.moderateRiskBorder,
            onPressed: () => widget.viewModel.undoBloodPressure(saved.id),
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CareBeaconAppBar(
        title: 'Log Home-Cuff BP',
        trailing: CareBeaconIconButton(
          icon: Icons.help_outline_rounded,
          tooltip: 'BP Measurement Guide',
          onPressed: () => showCareBeaconHelpSheet(context),
        ),
      ),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          return Scrollbar(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CareBeaconCard(
                          backgroundColor: CareBeaconColors.infoBg,
                          borderColor: CareBeaconColors.infoBorder,
                          child: const Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.monitor_heart_outlined,
                                  color: CareBeaconColors.info),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Manual Home Arm-Cuff Only: Standard consumer smartwatches do not measure cuff blood pressure. Sit quietly for 5 minutes with arm at heart level before logging.',
                                  style: TextStyle(fontSize: 14, height: 1.4),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        if (_validationBanner != null) ...[
                          CareBeaconCard(
                            backgroundColor: CareBeaconColors.highRiskBg,
                            borderColor: CareBeaconColors.highRiskBorder,
                            child: Text(
                              _validationBanner!,
                              style: const TextStyle(
                                color: CareBeaconColors.highRisk,
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: CareBeaconTextField(
                                key: const ValueKey('bp_systolic_field'),
                                label: 'Systolic (Top)',
                                controller: _sysCtrl,
                                hintText: 'e.g., 128',
                                suffixText: 'mmHg',
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(3),
                                ],
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Required'
                                        : null,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: CareBeaconTextField(
                                key: const ValueKey('bp_diastolic_field'),
                                label: 'Diastolic (Bottom)',
                                controller: _diaCtrl,
                                hintText: 'e.g., 82',
                                suffixText: 'mmHg',
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.next,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(3),
                                ],
                                validator: (v) =>
                                    (v == null || v.trim().isEmpty)
                                        ? 'Required'
                                        : null,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        CareBeaconTextField(
                          label: 'Optional Measurement Note',
                          controller: _noteCtrl,
                          hintText: 'e.g., Seated 5 min after morning walk',
                          textInputAction: TextInputAction.done,
                          autocorrect: true,
                          onFieldSubmitted: (_) => _save(),
                        ),
                        const SizedBox(height: 18),
                        CareBeaconButton(
                          key: const ValueKey('bp_save_btn'),
                          label: 'Save Arm-Cuff Reading (15s Undo)',
                          icon: Icons.check_circle_outline_rounded,
                          isLoading: _saving,
                          onPressed: _save,
                        ),
                        const SizedBox(height: 24),
                        const CareBeaconSectionHeader(
                          title: 'Manual Arm-Cuff BP History',
                          subtitle:
                              'Saved locally in SQLite and included in your Clinic Summary PDF.',
                        ),
                        const SizedBox(height: 10),
                        for (final record in widget.viewModel.bpHistory) ...[
                          ManualBloodPressureCard(record: record),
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
      ),
    );
  }
}
