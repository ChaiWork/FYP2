import 'package:flutter/material.dart';
import '../../domain/models/health_models.dart';
import '../theme/carebeacon_tokens.dart';
import '../utils/ui_essentials_extensions.dart';
import 'carebeacon_core_widgets.dart';

/// Mandatory non-diagnostic ChatGPT-style AI usage disclaimer (`CB_03_09`).
class AIDisclaimerBanner extends StatelessWidget {
  const AIDisclaimerBanner({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: compact ? 8 : 12,
      ),
      decoration: BoxDecoration(
        color: CareBeaconColors.subtleWell,
        borderRadius: CareBeaconRadii.inputBorder,
        border: Border.all(color: CareBeaconColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.shield_outlined,
            size: 18,
            color: CareBeaconColors.pine,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              compact
                  ? 'Awareness-only AI: never diagnoses or changes medication. Dial 999 for emergencies.'
                  : 'Wellness AI Notice (Non-Diagnostic): CareBeacon supports health awareness only. Do not rely blindly on AI outputs; it never diagnoses conditions, prescribes medication, or adjusts dosages. Dial 999 for medical emergencies.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: CareBeaconColors.inkPrimary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Mandatory Malaysia MDA / KKM / SIRIM consumer smartwatch hardware limitation card (`CB_03_03`).
class SafetyWarningCard extends StatelessWidget {
  const SafetyWarningCard({
    super.key,
    this.title = 'Consumer Watch Notice (Non-MDA)',
    this.body =
        'Consumer smartwatches are NOT certified by Malaysia\'s Medical Device Authority (MDA / KKM via SIRIM)—unlike clinical arm-cuff BP monitors. Readings are approximate and may vary by brand, motion, skin perfusion, SpO2 sensor limits, or low watch battery.',
  });

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return CareBeaconCard(
      backgroundColor: CareBeaconColors.moderateRiskBg,
      borderColor: CareBeaconColors.moderateRiskBorder,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.health_and_safety_outlined,
            color: CareBeaconColors.moderateRisk,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: CareBeaconColors.moderateRisk,
                      ),
                ),
                const SizedBox(height: 4),
                Text(body, style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: CareBeaconColors.inkPrimary,
                    )),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// High-visibility urgent 999 guidance card (`CB_04_03`).
class EmergencyGuidanceCard extends StatelessWidget {
  const EmergencyGuidanceCard({
    super.key,
    required this.title,
    required this.body,
    required this.onCall999,
    this.actionLabel = 'Open Urgent 999 Guidance',
  });

  final String title;
  final String body;
  final VoidCallback onCall999;
  final String actionLabel;

  @override
  Widget build(BuildContext context) {
    return CareBeaconCard(
      backgroundColor: CareBeaconColors.highRiskBg,
      borderColor: CareBeaconColors.highRiskBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.emergency_rounded,
                color: CareBeaconColors.highRisk,
                size: 22,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: CareBeaconColors.highRisk,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(body, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 12),
          CareBeaconButton(
            label: actionLabel,
            icon: Icons.call_rounded,
            variant: CareBeaconButtonVariant.danger,
            onPressed: onCall999,
          ),
        ],
      ),
    );
  }
}

/// Conversational bubble for AI Virtual Caregiver (`CB_04_01`).
class CaregiverChatBubble extends StatelessWidget {
  const CaregiverChatBubble({
    super.key,
    required this.message,
    this.onRetry,
  });

  final AiChatMessage message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final bool isUser = message.isUser;
    final Color bg = isUser
        ? CareBeaconColors.pine
        : (message.isRedFlag || message.isFailed
            ? CareBeaconColors.highRiskBg
            : CareBeaconColors.surface);
    final Color textColor = isUser ? Colors.white : CareBeaconColors.inkPrimary;
    final Color borderColor = isUser
        ? CareBeaconColors.pine
        : (message.isRedFlag || message.isFailed
            ? CareBeaconColors.highRiskBorder
            : CareBeaconColors.border);

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!isUser && message.sourceTag.isUsable) ...[
                Text(
                  message.sourceTag!,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: message.isRedFlag || message.isFailed
                        ? CareBeaconColors.highRisk
                        : CareBeaconColors.pine,
                  ),
                ),
                const SizedBox(height: 4),
              ],
              Text(
                message.text,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: textColor),
              ),
              const SizedBox(height: 6),
              Text(
                message.sentAt.formattedTime,
                style: TextStyle(
                  fontSize: 12,
                  color: isUser
                      ? Colors.white.withValues(alpha: 0.8)
                      : CareBeaconColors.inkMuted,
                ),
              ),
              if (message.isFailed && onRetry != null) ...[
                const SizedBox(height: 10),
                CareBeaconButton(
                  label: 'Retry Message',
                  icon: Icons.refresh_rounded,
                  variant: CareBeaconButtonVariant.secondary,
                  onPressed: onRetry,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class AIResponseLoading extends StatelessWidget {
  const AIResponseLoading({super.key, this.onStop});

  final VoidCallback? onStop;

  @override
  Widget build(BuildContext context) {
    return CareBeaconCard(
      backgroundColor: CareBeaconColors.pineSoft,
      borderColor: CareBeaconColors.border,
      child: Row(
        children: [
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: CareBeaconColors.pine,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CareBeacon AI is reviewing your 30-day normal...',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                Text(
                  'Target first token <= 3.5 seconds (NFR 1.2).',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (onStop != null)
            TextButton(
              onPressed: onStop,
              child: const Text('Stop'),
            ),
        ],
      ),
    );
  }
}

class LoadingSkeleton extends StatelessWidget {
  const LoadingSkeleton({super.key, this.height = 88});
  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: CareBeaconColors.subtleWell,
        borderRadius: CareBeaconRadii.cardBorder,
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return CareBeaconCard(
      child: Column(
        children: [
          Icon(icon, size: 36, color: CareBeaconColors.inkMuted),
          const SizedBox(height: 10),
          Text(title, style: Theme.of(context).textTheme.titleMedium, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(message, style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: 14),
            CareBeaconButton(
              label: actionLabel!,
              variant: CareBeaconButtonVariant.secondary,
              onPressed: onAction,
            ),
          ],
        ],
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({
    super.key,
    required this.title,
    required this.message,
    this.retryLabel = 'Try Again',
    this.onRetry,
  });

  final String title;
  final String message;
  final String retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return CareBeaconCard(
      backgroundColor: CareBeaconColors.highRiskBg,
      borderColor: CareBeaconColors.highRiskBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: CareBeaconColors.highRisk),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: CareBeaconColors.highRisk,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            CareBeaconButton(
              label: retryLabel,
              variant: CareBeaconButtonVariant.secondary,
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    );
  }
}

class OfflineState extends StatelessWidget {
  const OfflineState({
    super.key,
    required this.cachedDays,
    required this.message,
    this.onRetry,
  });

  final int cachedDays;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return CareBeaconCard(
      backgroundColor: CareBeaconColors.staleBg,
      borderColor: CareBeaconColors.staleBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.wifi_off_rounded, color: CareBeaconColors.stale),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Offline · $cachedDays of 7 Days Cached Locally',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: CareBeaconColors.stale,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
          if (onRetry != null) ...[
            const SizedBox(height: 12),
            CareBeaconButton(
              label: 'Retry Sync Now',
              icon: Icons.sync_rounded,
              variant: CareBeaconButtonVariant.primary,
              onPressed: onRetry,
            ),
          ],
        ],
      ),
    );
  }
}

class PermissionDeniedState extends StatelessWidget {
  const PermissionDeniedState({
    super.key,
    required this.title,
    required this.message,
    required this.onRestore,
  });

  final String title;
  final String message;
  final VoidCallback onRestore;

  @override
  Widget build(BuildContext context) {
    return CareBeaconCard(
      backgroundColor: CareBeaconColors.moderateRiskBg,
      borderColor: CareBeaconColors.moderateRiskBorder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                color: CareBeaconColors.moderateRisk,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: CareBeaconColors.moderateRisk,
                      ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(message, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(height: 12),
          CareBeaconButton(
            label: 'Restore Health Connect Access',
            icon: Icons.health_and_safety_outlined,
            onPressed: onRestore,
          ),
        ],
      ),
    );
  }
}
