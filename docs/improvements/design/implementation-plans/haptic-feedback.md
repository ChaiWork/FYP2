# Fix: Key clinical interactions and tab switches happen without tactile haptic feedback

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/haptic-feedback
- **Needs new dependency**: `haptic_feedback: ^0.5.1+1` (provides semantic success/warning/error/light/heavy haptics across Android & iOS per article)

## Why

The app feels flat when bottom-navigation switches, manual blood pressure saves, validation errors, and safety confirmations happen in silence. Subtle, purposeful haptics make key actions feel reassuringly responsive in the hand.

## Where

```dart
// mobile/lib/core/routing/carebeacon_router.dart:121 — current
  void _onSelect(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
```

```dart
// mobile/lib/ui/features/blood_pressure/views/manual_bp_screen.dart:49 — current
      final saved = await widget.viewModel.addManualBloodPressure(
```

```dart
// mobile/lib/ui/features/alerts/views/alerts_and_caregiver_screen.dart:32 — current
    final prev = viewModel.respondToAlert(alert.id, AlertResponseStatus.ignore);
```

## The fix

1. Create `mobile/lib/core/utils/haptics_helper.dart` using `package:haptic_feedback/haptic_feedback.dart`:

```dart
import 'package:haptic_feedback/haptic_feedback.dart';

class HapticsHelper {
  HapticsHelper._();

  static bool? _canVibrate;

  static Future<void> _vibrate(HapticsType type) async {
    try {
      _canVibrate ??= await Haptics.canVibrate();
      if (_canVibrate ?? false) {
        await Haptics.vibrate(type);
      }
    } catch (_) {
      // Safe no-op in widget tests or devices without vibrator
    }
  }

  static Future<void> success() => _vibrate(HapticsType.success);
  static Future<void> warning() => _vibrate(HapticsType.warning);
  static Future<void> error() => _vibrate(HapticsType.error);
  static Future<void> light() => _vibrate(HapticsType.light);
  static Future<void> heavy() => _vibrate(HapticsType.heavy);
  static Future<void> selection() => _vibrate(HapticsType.selection);
}
```

2. Trigger `HapticsHelper.light()` on bottom-nav tab switches in `carebeacon_router.dart`.
3. Trigger `HapticsHelper.success()` when manual BP saves and `HapticsHelper.error()` on BP validation failure in `manual_bp_screen.dart`.
4. Trigger `HapticsHelper.warning()` on confirmed alert Ignore and `HapticsHelper.heavy()` on caregiver Revoke in `alerts_and_caregiver_screen.dart`.

## Steps

1. Add `haptic_feedback: ^0.5.1+1` to `mobile/pubspec.yaml` and run `flutter pub get`.
2. Create `mobile/lib/core/utils/haptics_helper.dart` with the code above.
3. Wire `HapticsHelper.light()` into `_onSelect` in `mobile/lib/core/routing/carebeacon_router.dart`.
4. Wire `HapticsHelper.success()` / `HapticsHelper.error()` into `_save` in `mobile/lib/ui/features/blood_pressure/views/manual_bp_screen.dart`.
5. Wire `HapticsHelper.warning()` / `HapticsHelper.heavy()` into `_respondIgnore` and `_revokeCaregiver` in `mobile/lib/ui/features/alerts/views/alerts_and_caregiver_screen.dart`.

## Check it

`dart analyze` and `flutter test` exit clean in `mobile/`.
Verify `HapticsHelper.` appears in `carebeacon_router.dart`, `manual_bp_screen.dart`, and `alerts_and_caregiver_screen.dart`.

## Don't touch

- Do not add vibration loops or intrusive haptics to passive dashboard viewing.
- No unrelated UI refactors.

## STOP if

- `haptic_feedback` conflicts with the installed Flutter/Dart SDK constraints.
- Any existing test fails twice.

## When you're done

Tell the developer that tab switches, BP saves/errors, alert ignores, and caregiver revocations now give crisp tactile feedback, and point them to switching tabs or saving a BP reading to feel it.
