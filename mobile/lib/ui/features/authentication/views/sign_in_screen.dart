import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/carebeacon_tokens.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/carebeacon_ai_and_system_widgets.dart';
import '../../../../core/widgets/carebeacon_core_widgets.dart';
import '../../../shared/carebeacon_app_view_model.dart';

/// Returning-User Sign In screen (`M1_Returning_SignIn` / `A3`, `CB_01_01`).
///
/// Follows `/flutter-ui-essentials`:
/// - `AutofillGroup(onDisposeAction: AutofillContextAction.cancel)`
/// - `TextInput.finishAutofillContext()` called ONLY after sign-in succeeds
/// - `keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag`
/// - `autocorrect: false` on email & password, proper `textInputAction`
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.viewModel});
  final CareBeaconAppViewModel viewModel;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController =
      TextEditingController(text: 'aminah.ahmad@gmail.com');
  final _passwordController = TextEditingController(text: 'carebeacon2026');
  bool _obscurePassword = true;
  String? _authError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final result = await widget.viewModel.signIn(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted) return;
    if (result.success) {
      // Save credentials in Android Autofill only on verified sign-in
      TextInput.finishAutofillContext();
      context.go('/home');
    } else {
      setState(() => _authError = result.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CareBeaconAppBar(title: 'Sign In'),
      body: ListenableBuilder(
        listenable: widget.viewModel,
        builder: (context, _) {
          return Scrollbar(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                20,
                16,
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
                            'Welcome back',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Sign in directly to view your 30-day wearable health trends and alerts—no repeated onboarding.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 20),
                          if (_authError != null) ...[
                            ErrorState(
                              title: 'Sign-In Attention Needed',
                              message: _authError!,
                            ),
                            const SizedBox(height: 16),
                          ],
                          CareBeaconTextField(
                            key: const ValueKey('signin_email_field'),
                            label: 'Email Address',
                            controller: _emailController,
                            hintText: 'you@example.com',
                            keyboardType: TextInputType.emailAddress,
                            autofillHints: const [
                              AutofillHints.username,
                              AutofillHints.email,
                            ],
                            textInputAction: TextInputAction.next,
                            autocorrect: false,
                            validator: (v) {
                              if (v == null || !v.trim().contains('@')) {
                                return 'Enter a valid email address.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          CareBeaconTextField(
                            key: const ValueKey('signin_password_field'),
                            label: 'Password',
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            autofillHints: const [AutofillHints.password],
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
                              if (v == null || v.length < 6) {
                                return 'Password must be at least 6 characters.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 22),
                          CareBeaconButton(
                            key: const ValueKey('signin_submit_btn'),
                            label: 'Sign In',
                            isLoading: widget.viewModel.isBusy,
                            onPressed: _submit,
                          ),
                          const SizedBox(height: 12),
                          CareBeaconButton(
                            label: 'Create New Account',
                            variant: CareBeaconButtonVariant.secondary,
                            onPressed: () => context.pushReplacement('/register'),
                          ),
                          const SizedBox(height: 16),
                          const AIDisclaimerBanner(compact: true),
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
