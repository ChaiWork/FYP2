import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/carebeacon_theme.dart';
import '../../../../core/theme/carebeacon_tokens.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/carebeacon_ai_and_system_widgets.dart';
import '../../../../core/widgets/carebeacon_core_widgets.dart';

/// Splash & Welcome screen (`A1 · Splash & Welcome`, Figma Node `101:2`).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Scrollbar(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            24,
            MediaQuery.viewPaddingOf(context).top + 36,
            24,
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
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: CareBeaconColors.pine,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.monitor_heart_outlined,
                      size: 34,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'CareBeacon',
                    style: CareBeaconTheme.displayTitle(
                      color: CareBeaconColors.pine,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Calm, clear wearable health monitoring for you and your family caregiver.',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                          color: CareBeaconColors.inkPrimary,
                        ),
                  ),
                  const SizedBox(height: 20),
                  const CareBeaconCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _FeatureRow(
                          icon: Icons.watch_rounded,
                          text:
                              'Syncs consumer smartwatches via Android Health Connect (Android 9.0+)',
                        ),
                        SizedBox(height: 12),
                        _FeatureRow(
                          icon: Icons.insights_rounded,
                          text:
                              'Adaptive rolling 30-day personal baseline with post-illness recalibration',
                        ),
                        SizedBox(height: 12),
                        _FeatureRow(
                          icon: Icons.chat_bubble_outline_rounded,
                          text:
                              'Plain-language risk explanations & Asian-context AI wellness support',
                        ),
                        SizedBox(height: 12),
                        _FeatureRow(
                          icon: Icons.visibility_outlined,
                          text:
                              'Strictly view-only family caregiver web monitoring with instant revoke',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const SafetyWarningCard(
                    title: 'Important Clinical Boundary',
                    body:
                        'Consumer smartwatches are non-MDA approximate devices. CareBeacon supports health awareness only and never replaces a doctor. Dial 999 for medical emergencies.',
                  ),
                  const SizedBox(height: 28),
                  CareBeaconButton(
                    key: const ValueKey('splash_create_account_btn'),
                    label: 'Create New Account',
                    icon: Icons.person_add_alt_1_rounded,
                    onPressed: () => context.push('/register'),
                  ),
                  const SizedBox(height: 12),
                  CareBeaconButton(
                    key: const ValueKey('splash_sign_in_btn'),
                    label: 'Returning User? Sign In',
                    variant: CareBeaconButtonVariant.secondary,
                    onPressed: () => context.push('/sign-in'),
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

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: CareBeaconColors.pine),
        const SizedBox(width: 10),
        Expanded(
          child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    );
  }
}
