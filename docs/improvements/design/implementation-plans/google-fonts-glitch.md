# Fix: Google Fonts flash system fallback typography on fresh install

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/google-fonts-glitch
- **Needs new dependency**: none (`google_fonts` is already in `mobile/pubspec.yaml`)

## Why

The `google_fonts` package downloads `Source Serif 4`, `Atkinson Hyperlegible`, and `IBM Plex Mono` lazily on first paint, causing a brief font swap on fresh installs. Preloading the primary font weights via `GoogleFonts.pendingFonts` during startup ensures CareBeacon renders in its intended clinical typography from frame one.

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

Add a `preloadCareBeaconFonts()` helper called in `main()` (guarded by `GoogleFonts.config.allowRuntimeFetching`) that awaits critical weights (`Source Serif 4` w600, `Atkinson Hyperlegible` w400/w700) and warms secondary weights (`IBM Plex Mono` w600) in the background:

```dart
// target in mobile/lib/main.dart
import 'package:google_fonts/google_fonts.dart';

Future<void> _preloadCareBeaconFonts() async {
  if (!GoogleFonts.config.allowRuntimeFetching) return;
  await GoogleFonts.pendingFonts([
    GoogleFonts.sourceSerif4(fontWeight: FontWeight.w600),
    GoogleFonts.atkinsonHyperlegible(fontWeight: FontWeight.w400),
    GoogleFonts.atkinsonHyperlegible(fontWeight: FontWeight.w700),
  ]);
  // Secondary mono weight warmed in background
  unawaited(
    GoogleFonts.pendingFonts([
      GoogleFonts.ibmPlexMono(fontWeight: FontWeight.w600),
    ]),
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();
  try {
    await _preloadCareBeaconFonts().timeout(const Duration(seconds: 2));
  } catch (_) {
    // Offline startup gracefully falls back without blocking launch
  }
  runApp(CareBeaconApp());
}
```

## Steps

1. Open `mobile/lib/main.dart`, import `dart:async` (for `unawaited`) and `package:google_fonts/google_fonts.dart`.
2. Add `_preloadCareBeaconFonts()` and call it in `main()` with a 2-second timeout fallback so offline launch is never blocked.

## Check it

`dart analyze` exits clean in `mobile/`.
Verify `pendingFonts` appears in `mobile/lib/main.dart`.

## Don't touch

- Do not disable `GoogleFonts.config.allowRuntimeFetching = false` inside tests.
- No new dependencies.
- No refactors outside `mobile/lib/main.dart`.

## STOP if

- `mobile/lib/main.dart` no longer matches the quoted excerpt.
- `flutter test` fails after the edit.

## When you're done

Tell the developer that CareBeacon now preloads `Source Serif 4` and `Atkinson Hyperlegible` before the first frame with an offline-safe timeout, and point them to a fresh app launch on the Splash screen to see it.
