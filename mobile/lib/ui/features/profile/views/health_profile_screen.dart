import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/config/app_config.dart';
import '../../../../core/theme/carebeacon_tokens.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/carebeacon_core_widgets.dart';
import '../../../../domain/models/health_models.dart';
import '../../../shared/carebeacon_app_view_model.dart';
import '../../../shared/help_guide_sheet.dart';

/// Structured Health Profile screen (`M2_Health_Profile` / `A5`, `CB_01_02`).
///
/// Strictly preserves the clinically validated chronic-condition dropdown:
/// `None`, `Diabetes Mellitus`, `Hypertension`, `Dyslipidemia`.
class HealthProfileScreen extends StatefulWidget {
  const HealthProfileScreen({
    super.key,
    required this.viewModel,
    this.isOnboarding = false,
  });

  final CareBeaconAppViewModel viewModel;
  final bool isOnboarding;

  @override
  State<HealthProfileScreen> createState() => _HealthProfileScreenState();
}

class _HealthProfileScreenState extends State<HealthProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _ageCtrl;
  late final TextEditingController _contactNameCtrl;
  late final TextEditingController _contactPhoneCtrl;
  late final TextEditingController _addressCtrl;
  late String _biologicalSex;
  late ChronicCondition _chronicCondition;

  @override
  void initState() {
    super.initState();
    final p = widget.viewModel.profile;
    _ageCtrl = TextEditingController(text: p.age.toString());
    _contactNameCtrl = TextEditingController(text: p.emergencyContactName);
    _contactPhoneCtrl = TextEditingController(text: p.emergencyContactPhone);
    _addressCtrl = TextEditingController(text: p.homeAddress);
    _biologicalSex = p.biologicalSex;
    _chronicCondition = p.chronicCondition;
  }

  @override
  void dispose() {
    _ageCtrl.dispose();
    _contactNameCtrl.dispose();
    _contactPhoneCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  void _save() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final age = int.tryParse(_ageCtrl.text.trim()) ?? widget.viewModel.profile.age;
    widget.viewModel.saveHealthProfile(
      widget.viewModel.profile.copyWith(
        age: age,
        biologicalSex: _biologicalSex,
        chronicCondition: _chronicCondition,
        emergencyContactName: _contactNameCtrl.text.trim(),
        emergencyContactPhone: _contactPhoneCtrl.text.trim(),
        homeAddress: _addressCtrl.text.trim(),
      ),
    );

    if (widget.isOnboarding) {
      context.go('/health-connect?onboarding=true');
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Health profile saved and synced to baseline engine.'),
        ),
      );
      context.pop();
    }
  }

  Future<void> _confirmSignOut() async {
    final confirmed = await showCareBeaconConfirmDialog(
      context: context,
      title: 'Sign Out of CareBeacon?',
      message:
          'Your local 7-day offline telemetry cache remains safe on this device. You can sign back in anytime.',
      confirmLabel: 'Sign Out',
      cancelLabel: 'Stay Signed In',
      isDestructive: true,
    );
    if (!confirmed || !mounted) return;
    widget.viewModel.signOut();
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CareBeaconAppBar(
        title: 'Health Profile',
        trailing: widget.isOnboarding
            ? Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: CareBeaconColors.pineSoft,
                  borderRadius: CareBeaconRadii.pillBorder,
                ),
                child: const Text(
                  'Step 3 of 4',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: CareBeaconColors.pine,
                  ),
                ),
              )
            : CareBeaconIconButton(
                icon: Icons.help_outline_rounded,
                tooltip: 'Help & Safety Guide',
                onPressed: () => showCareBeaconHelpSheet(context),
              ),
      ),
      body: Scrollbar(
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
                    Text(
                      'Personal Health Context',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Encrypted at rest (AES-256). Used strictly to contextualize your rolling 30-day baseline without ambiguous free-text diagnoses.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 18),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: CareBeaconTextField(
                            key: const ValueKey('profile_age_field'),
                            label: 'Age (Years)',
                            controller: _ageCtrl,
                            keyboardType: TextInputType.number,
                            textInputAction: TextInputAction.next,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              LengthLimitingTextInputFormatter(3),
                            ],
                            validator: (v) {
                              final parsed = int.tryParse(v ?? '');
                              if (parsed == null || parsed < 18 || parsed > 120) {
                                return 'Enter age (18–120).';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Biological Sex',
                                style: Theme.of(context)
                                    .textTheme
                                    .labelMedium
                                    ?.copyWith(
                                      color: CareBeaconColors.inkPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                initialValue: _biologicalSex,
                                items: const [
                                  DropdownMenuItem(
                                    value: 'Female',
                                    child: Text('Female'),
                                  ),
                                  DropdownMenuItem(
                                    value: 'Male',
                                    child: Text('Male'),
                                  ),
                                ],
                                onChanged: (v) {
                                  FocusManager.instance.primaryFocus?.unfocus();
                                  if (v != null) {
                                    setState(() => _biologicalSex = v);
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Chronic Condition (Approved Clinical Dropdown)',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: CareBeaconColors.inkPrimary,
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<ChronicCondition>(
                      key: const ValueKey('profile_condition_dropdown'),
                      initialValue: _chronicCondition,
                      items: ChronicCondition.values
                          .map(
                            (c) => DropdownMenuItem<ChronicCondition>(
                              value: c,
                              child: Text(c.label),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        FocusManager.instance.primaryFocus?.unfocus();
                        if (v != null) setState(() => _chronicCondition = v);
                      },
                    ),
                    const SizedBox(height: 14),
                    CareBeaconCard(
                      backgroundColor: CareBeaconColors.subtleWell,
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            color: CareBeaconColors.pine,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'SpO2 < 95% Emergency Floor: Active (Doctor-Only)',
                                  style: Theme.of(context).textTheme.labelLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Any SpO2 below 95% triggers High Risk unless a licensed doctor authorizes a chronic respiratory exception.',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    CareBeaconTextField(
                      key: const ValueKey('profile_emergency_name_field'),
                      label: 'Emergency Contact Name',
                      controller: _contactNameCtrl,
                      maxLength: 50,
                      inputFormatters: [
                        FilteringTextInputFormatter.deny(RegExp('[0-9]')),
                        FilteringTextInputFormatter.deny(RegExp(r'^\s')),
                        FilteringTextInputFormatter.deny(
                          RegExp(r'\s\s'),
                          replacementString: ' ',
                        ),
                      ],
                      textCapitalization: TextCapitalization.words,
                      keyboardType: TextInputType.name,
                      autofillHints: const [AutofillHints.name],
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Enter an emergency contact name.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    CareBeaconTextField(
                      key: const ValueKey('profile_emergency_phone_field'),
                      label: 'Emergency Contact Phone',
                      controller: _contactPhoneCtrl,
                      keyboardType: TextInputType.phone,
                      autofillHints: const [AutofillHints.telephoneNumber],
                      textInputAction: TextInputAction.next,
                      validator: (v) => (v == null || v.trim().length < 7)
                          ? 'Enter a valid phone number.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    CareBeaconTextField(
                      key: const ValueKey('profile_address_field'),
                      label: 'Home Address (Shown on 999 Operator Card)',
                      controller: _addressCtrl,
                      keyboardType: TextInputType.streetAddress,
                      autofillHints: const [AutofillHints.fullStreetAddress],
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _save(),
                    ),
                    const SizedBox(height: 22),
                    CareBeaconButton(
                      key: const ValueKey('profile_save_btn'),
                      label: widget.isOnboarding
                          ? 'Save Profile & Connect Wearable'
                          : 'Save Health Profile',
                      onPressed: _save,
                    ),
                    if (!widget.isOnboarding) ...[
                      const SizedBox(height: 12),
                      CareBeaconButton(
                        label: 'Manage Android Health Connect Sync',
                        icon: Icons.watch_rounded,
                        variant: CareBeaconButtonVariant.secondary,
                        onPressed: () => context.push('/health-connect'),
                      ),
                      const SizedBox(height: 12),
                      CareBeaconCard(
                        backgroundColor: CareBeaconColors.subtleWell,
                        child: Text(
                          'Data Source: ${AppConfig.dataSourceLabel}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                      const SizedBox(height: 12),
                      CareBeaconButton(
                        label: 'Sign Out',
                        icon: Icons.logout_rounded,
                        variant: CareBeaconButtonVariant.ghost,
                        onPressed: _confirmSignOut,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
