import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/carebeacon_tokens.dart';
import '../../../../core/utils/ui_essentials_extensions.dart';
import '../../../../core/widgets/bottom_padding.dart';
import '../../../../core/widgets/carebeacon_ai_and_system_widgets.dart';
import '../../../../core/widgets/carebeacon_core_widgets.dart';
import '../../../shared/carebeacon_app_view_model.dart';

/// Optional Daily Mood & Symptoms Check-In screen (`M3b_Daily_CheckIn` / `A9`, `CB_03_07`).
///
/// Check-ins are strictly optional (Skip is always available). Red-flag symptom taps
/// or free-text red flags immediately branch to the Urgent 999 Takeover (`CB_04_03`).
class DailyCheckInScreen extends StatefulWidget {
  const DailyCheckInScreen({super.key, required this.viewModel});
  final CareBeaconAppViewModel viewModel;

  @override
  State<DailyCheckInScreen> createState() => _DailyCheckInScreenState();
}

class _DailyCheckInScreenState extends State<DailyCheckInScreen> {
  final _notesCtrl = TextEditingController();
  String _selectedMood = 'Calm & Well';

  static const List<({String tag, String sub, IconData icon})> _moodOptions = [
    (tag: 'Calm & Well', sub: 'Usual energy', icon: Icons.sentiment_satisfied_alt_rounded),
    (tag: 'Tired', sub: 'Low rest', icon: Icons.bedtime_outlined),
    (tag: 'Stressed', sub: 'Tense or worried', icon: Icons.psychology_outlined),
    (tag: 'Mildly Dizzy', sub: 'Lightheaded', icon: Icons.motion_photos_paused_rounded),
  ];

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  void _save() {
    FocusManager.instance.primaryFocus?.unfocus();
    final saved = widget.viewModel.submitDailyCheckIn(
      moodTag: _selectedMood,
      notes: _notesCtrl.text,
    );
    _notesCtrl.clear();

    if (saved.hasRedFlag) {
      context.push('/emergency');
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Optional check-in saved (${saved.moodTag}).'),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final lang = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: CareBeaconAppBar(
        title: 'Daily Check-In',
        trailing: TextButton(
          key: const ValueKey('checkin_skip_btn'),
          onPressed: () => context.pop(),
          child: const Text(
            'Skip',
            style: TextStyle(
              fontSize: 15,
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How are you feeling today?',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Completely optional—skipping days is always fine. Sharing brief feelings helps CareBeacon interpret your watch trends.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: _moodOptions.map((opt) {
                          final selected = _selectedMood == opt.tag;
                          return GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => setState(() => _selectedMood = opt.tag),
                            child: Container(
                              constraints: const BoxConstraints(
                                minHeight: CareBeaconSpacing.minTouchTarget,
                                minWidth: 160,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? CareBeaconColors.pineSoft
                                    : CareBeaconColors.surface,
                                borderRadius: CareBeaconRadii.cardBorder,
                                border: Border.all(
                                  color: selected
                                      ? CareBeaconColors.pine
                                      : CareBeaconColors.border,
                                  width: selected ? 2 : 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    opt.icon,
                                    color: selected
                                        ? CareBeaconColors.pine
                                        : CareBeaconColors.inkMuted,
                                  ),
                                  const SizedBox(width: 10),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        opt.tag,
                                        style: TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: selected
                                              ? CareBeaconColors.pine
                                              : CareBeaconColors.inkPrimary,
                                        ),
                                      ),
                                      Text(
                                        opt.sub,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),
                      CareBeaconTextField(
                        key: const ValueKey('checkin_notes_field'),
                        label: 'Optional Feelings or Symptom Notes',
                        controller: _notesCtrl,
                        hintText:
                            'e.g., Slept late, feeling slightly fatigued...',
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),
                      CareBeaconButton(
                        key: const ValueKey('checkin_save_btn'),
                        label: 'Save Optional Check-In',
                        onPressed: _save,
                      ),
                      const SizedBox(height: 18),
                      EmergencyGuidanceCard(
                        title: 'Experiencing Urgent Symptoms?',
                        body:
                            'If you feel chest pain, chest tightness, severe shortness of breath, or fainting, stop routine tracking and seek urgent help immediately.',
                        actionLabel: 'Report Urgent Symptom / Call 999',
                        onCall999: () => context.push('/emergency'),
                      ),
                      const SizedBox(height: 22),
                      const CareBeaconSectionHeader(
                        title: 'Recent Check-In Timeline',
                      ),
                      const SizedBox(height: 10),
                      if (widget.viewModel.checkIns.isEmpty)
                        const EmptyState(
                          icon: Icons.event_note_outlined,
                          title: 'No check-ins yet',
                          message:
                              'Optional mood and symptom notes you save will appear here.',
                        )
                      else
                        for (final c in widget.viewModel.checkIns) ...[
                          CareBeaconCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      c.moodTag,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium,
                                    ),
                                    Text(
                                      '${c.recordedAt.formattedDayOrDate(lang)}, ${c.recordedAt.formattedTime}',
                                      style:
                                          Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                                if (c.notes.isUsable) ...[
                                  const SizedBox(height: 6),
                                  Text(
                                    c.notes!,
                                    style:
                                        Theme.of(context).textTheme.bodyMedium,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(height: 10),
                        ],
                    ],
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
