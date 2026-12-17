import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/carebeacon_tokens.dart';
import '../../../../core/widgets/carebeacon_ai_and_system_widgets.dart';
import '../../../../core/widgets/carebeacon_core_widgets.dart';
import '../../../shared/carebeacon_app_view_model.dart';

/// AI Virtual Caregiver Chat screen (`M5a`, `M5c`, `M5d`, `CB_04_01`–`CB_04_03`).
///
/// Follows `/flutter-ui-essentials`:
/// - Does NOT set `keyboardDismissBehavior: onDrag` on chat message list so users can scroll
///   up to read previous wellness guidance while composing a message.
/// - Wraps `Scaffold` in `PrimaryScrollController` when passing a custom `ScrollController`
///   to both `Scrollbar` and `ListView.builder`.
class AiCaregiverScreen extends StatefulWidget {
  const AiCaregiverScreen({super.key, required this.viewModel});
  final CareBeaconAppViewModel viewModel;

  @override
  State<AiCaregiverScreen> createState() => _AiCaregiverScreenState();
}

class _AiCaregiverScreenState extends State<AiCaregiverScreen> {
  final _inputCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();

  static const List<String> _suggestedPrompts = [
    'Why is my resting heart rate higher today?',
    'How does 4.8h sleep affect my pulse?',
    'What questions should I ask my clinic doctor?',
  ];

  @override
  void dispose() {
    _inputCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send([String? preset]) async {
    final text = (preset ?? _inputCtrl.text).trim();
    if (text.isEmpty) return;
    _inputCtrl.clear();

    final triggerEmergency = await widget.viewModel.sendAiMessage(text);
    if (!mounted) return;
    if (_scrollCtrl.hasClients) {
      _scrollCtrl.animateTo(
        _scrollCtrl.position.maxScrollExtent + 140,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
    if (triggerEmergency) {
      context.push('/emergency');
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final messages = widget.viewModel.chatMessages;
        return PrimaryScrollController(
          controller: _scrollCtrl,
          child: Scaffold(
            body: Column(
              children: [
                // Header
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    MediaQuery.viewPaddingOf(context).top + 12,
                    16,
                    8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'AI Virtual Caregiver',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium,
                                ),
                                Text(
                                  '30d Personal Baseline · Asian Reference Context · English',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          if (widget.viewModel.isDemoMode)
                            Tooltip(
                              message: 'Toggle offline recovery preview',
                              child: IconButton(
                                icon: Icon(
                                  widget.viewModel.simulateAiOffline
                                      ? Icons.wifi_off_rounded
                                      : Icons.wifi_rounded,
                                  color: widget.viewModel.simulateAiOffline
                                      ? CareBeaconColors.highRisk
                                      : CareBeaconColors.pine,
                                ),
                                onPressed: () =>
                                    widget.viewModel.setSimulateAiOffline(
                                  !widget.viewModel.simulateAiOffline,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Full 48dp accessible urgent 999 CTA (from Impeccable v11 requirement)
                      CareBeaconButton(
                        key: const ValueKey('ai_urgent_999_btn'),
                        label: 'Chest Pain or Severe Dizziness? Open 999 Guidance',
                        icon: Icons.emergency_rounded,
                        variant: CareBeaconButtonVariant.danger,
                        onPressed: () => context.push('/emergency'),
                      ),
                      const SizedBox(height: 8),
                      const AIDisclaimerBanner(compact: true),
                    ],
                  ),
                ),

                // Suggested question chips (edge-to-edge horizontal strip)
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _suggestedPrompts.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, idx) {
                      final q = _suggestedPrompts[idx];
                      return ActionChip(
                        backgroundColor: CareBeaconColors.surface,
                        side: const BorderSide(color: CareBeaconColors.border),
                        label: Text(q, style: const TextStyle(fontSize: 13)),
                        onPressed: () => _send(q),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 6),

                // Conversation transcript
                Expanded(
                  child: Scrollbar(
                    controller: _scrollCtrl,
                    child: ListView.builder(
                      controller: _scrollCtrl,
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                      itemCount: messages.length +
                          (widget.viewModel.isAiResponding ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == messages.length) {
                          return AIResponseLoading(
                            onStop: widget.viewModel.cancelAiGeneration,
                          );
                        }
                        final msg = messages[index];
                        return CaregiverChatBubble(
                          message: msg,
                          onRetry: msg.isFailed
                              ? () {
                                  widget.viewModel.setSimulateAiOffline(false);
                                  final lastUser = messages
                                      .where((m) => m.isUser)
                                      .lastOrNull;
                                  if (lastUser != null) _send(lastUser.text);
                                }
                              : null,
                        );
                      },
                    ),
                  ),
                ),

                // Composer bar
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  decoration: const BoxDecoration(
                    color: CareBeaconColors.surface,
                    border: Border(
                      top: BorderSide(color: CareBeaconColors.border),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const ValueKey('ai_chat_input'),
                          controller: _inputCtrl,
                          autocorrect: true,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _send(),
                          decoration: const InputDecoration(
                            hintText: 'Ask about your 30-day health trends...',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      CareBeaconIconButton(
                        key: const ValueKey('ai_send_btn'),
                        icon: Icons.send_rounded,
                        tooltip: 'Send message',
                        backgroundColor: CareBeaconColors.pine,
                        color: Colors.white,
                        onPressed: () => _send(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
