# Fix: Widget build failures show an empty grey box in release builds

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/friendly-error-view
- **Needs new dependency**: none

## Why

When a widget fails to build in a release APK, Flutter replaces it with an unstyled grey box (and a jarring red screen in debug). Installing a calm `FriendlyErrorView` via `ErrorWidget.builder` displays a reassuring message in CareBeacon's palette while allowing developers to long-press to copy diagnostics.

## Where

```dart
// mobile/lib/main.dart:10 — current
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Required once in main() per /flutter-ui-essentials DateTimeX formatting rule.
  await initializeDateFormatting();
  runApp(CareBeaconApp());
}
```

## The fix

1. Create `mobile/lib/core/widgets/friendly_error_view.dart` implementing `FriendlyErrorView` (adapts to full/compact bounds, hides stack traces in release builds, long-press copies exception + stack trace to clipboard using CareBeacon theme `colorScheme.primaryContainer` and `colorScheme.primary`).
2. Register `ErrorWidget.builder = (details) => FriendlyErrorView(details: details);` in `mobile/lib/main.dart` right before `runApp(CareBeaconApp());`.

```dart
// target in mobile/lib/main.dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  ErrorWidget.builder = (details) => FriendlyErrorView(details: details);
  runApp(CareBeaconApp());
}
```

## Steps

1. Create `mobile/lib/core/widgets/friendly_error_view.dart` using the full `FriendlyErrorView` implementation from `https://flutterpro.design/details/md/friendly-error-view` (replacing shorthand `.min`/`.center` with `MainAxisSize.min`/`MainAxisAlignment.center` if targeting strict lint compatibility).
2. Import `core/widgets/friendly_error_view.dart` in `mobile/lib/main.dart` and assign `ErrorWidget.builder` before `runApp`.

## Check it

`dart analyze` exits clean in `mobile/`.
Verify `ErrorWidget.builder` appears once in `mobile/lib/main.dart`.

## Don't touch

- Do not alter CareBeacon's clinical `ErrorState` widget used for network/auth errors.
- No new dependencies.

## STOP if

- `mobile/lib/main.dart` does not match the quoted excerpt.
- `dart analyze` fails twice.

## When you're done

Tell the developer that unexpected widget build errors now render a calm CareBeacon-themed recovery view with hidden long-press diagnostic copy instead of a grey box.
