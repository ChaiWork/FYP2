import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/carebeacon_tokens.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/carebeacon_ai_and_system_widgets.dart';
import '../../../../core/widgets/carebeacon_core_widgets.dart';
import '../../../shared/carebeacon_app_view_model.dart';

/// New-User Account Registration screen (`A2 · Register Account`, `CB_01_01`).
///
/// Applies `/flutter-ui-essentials` name input formatters (no digits, no leading space,
/// collapse double spaces, max 50 chars, `TextCapitalization.words`, international letters allowed)
/// and `AutofillHints.newPassword` inside an `AutofillGroup`.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.viewModel});
  final CareBeaconAppViewModel viewModel;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final result = await widget.viewModel.register(
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;
    if (result.success) {
      TextInput.finishAutofillContext();
      context.push('/disclaimers');
    } else {
      setState(() => _error = result.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CareBeaconAppBar(
        title: 'Create Account',
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: CareBeaconColors.pineSoft,
            borderRadius: CareBeaconRadii.pillBorder,
          ),
          child: const Text(
            'Step 1 of 4',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: CareBeaconColors.pine,
            ),
          ),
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
                    child: AutofillGroup(
                      onDisposeAction: AutofillContextAction.cancel,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Register Primary User Account',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Protected under Malaysia PDPA with bcrypt password hashing and JWT sessions. Designated Caregivers register on the CareBeacon Web Portal.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 18),
                          if (_error != null) ...[
                            ErrorState(
                              title: 'Check Registration Details',
                              message: _error!,
                            ),
                            const SizedBox(height: 14),
                          ],
                          CareBeaconTextField(
                            key: const ValueKey('register_name_field'),
                            label: 'Full Name',
                            controller: _nameController,
                            hintText: 'e.g., Aminah binti Ahmad',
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
                            autocorrect: false,
                            validator: (v) {
                              if (v == null || v.trim().length < 2) {
                                return 'Enter your full name.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          CareBeaconTextField(
                            key: const ValueKey('register_email_field'),
                            label: 'Email Address',
                            controller: _emailController,
                            hintText: 'aminah.ahmad@gmail.com',
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [AutofillHints.email],
                            textInputAction: TextInputAction.next,
                            autocorrect: false,
                            validator: (v) {
                              if (v == null || !v.trim().contains('@')) {
                                return 'Enter a valid email address.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          CareBeaconTextField(
                            key: const ValueKey('register_password_field'),
                            label: 'Password (8+ characters)',
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            autofillHints: const [AutofillHints.newPassword],
                            textInputAction: TextInputAction.done,
                            autocorrect: false,
                            onFieldSubmitted: (_) => _submit(),
                            suffixIcon: CareBeaconIconButton(
                              icon: _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                              tooltip: _obscurePassword
                                  ? 'Show password'
                                  : 'Hide password',
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.length < 8) {
                                return 'Use at least 8 characters for security.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 22),
                          CareBeaconButton(
                            key: const ValueKey('register_submit_btn'),
                            label: 'Continue to Mandatory Safety Notices',
                            isLoading: widget.viewModel.isBusy,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 12),
                          CareBeaconButton(
                            label: 'Already Have an Account? Sign In',
                            variant: CareBeaconButtonVariant.secondary,
                            onPressed: () => context.pushReplacement('/sign-in'),
                          ),
                        ],
                      ),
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
