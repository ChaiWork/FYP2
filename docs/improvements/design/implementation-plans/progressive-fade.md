# Fix: Scrolling content on bar-less tab screens collides visually with the Android status bar

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/progressive-fade
- **Needs new dependency**: none

## Why

CareBeacon's four main tab screens (`DashboardScreen`, `HealthTrendsScreen`, `AlertsAndCaregiverScreen`) intentionally omit a heavy `AppBar` to match the Figma design. Wrapping their scrollable body in an alpha-only `ProgressiveFade` `ShaderMask` gently dissolves scrolled content as it passes beneath the system clock and battery icons.

## Where

```dart
// mobile/lib/ui/features/dashboard/views/dashboard_screen.dart:78 — current
        return Scaffold(
          body: Scrollbar(
            child: SingleChildScrollView(
```

```dart
// mobile/lib/ui/features/health_trends/views/health_trends_screen.dart:33 — current
        return Scaffold(
          body: Scrollbar(
            child: SingleChildScrollView(
```

```dart
// mobile/lib/ui/features/alerts/views/alerts_and_caregiver_screen.dart:95 — current
        return Scaffold(
          body: Scrollbar(
            child: SingleChildScrollView(
```

## The fix

Create `mobile/lib/core/widgets/progressive_fade.dart`:

```dart
import 'package:flutter/material.dart';

class ProgressiveFade extends StatelessWidget {
  const ProgressiveFade({
    super.key,
    required this.child,
    this.height = 72,
  });

  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final double end = (height / (screenHeight > 0 ? screenHeight : 800)).clamp(0.02, 0.25);

    return ShaderMask(
      shaderCallback: (Rect bounds) {
        return LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: const [
            Color(0x00FFFFFF),
            Color(0x26FFFFFF),
            Color(0x66FFFFFF),
            Color(0xB3FFFFFF),
            Color(0xFFFFFFFF),
          ],
          stops: [0.0, end * 0.25, end * 0.5, end * 0.75, end],
        ).createShader(bounds);
      },
      blendMode: BlendMode.dstIn,
      child: child,
    );
  }
}
```

Wrap the `Scrollbar(...)` body in `ProgressiveFade(child: Scrollbar(...))` in `dashboard_screen.dart`, `health_trends_screen.dart`, and `alerts_and_caregiver_screen.dart`.

## Steps

1. Create `mobile/lib/core/widgets/progressive_fade.dart`.
2. Wrap `Scrollbar` in `ProgressiveFade` on `dashboard_screen.dart`, `health_trends_screen.dart`, and `alerts_and_caregiver_screen.dart`.

## Check it

`dart analyze` and `flutter test` exit clean in `mobile/`.
Verify `ProgressiveFade` appears in `dashboard_screen.dart`, `health_trends_screen.dart`, and `alerts_and_caregiver_screen.dart`.

## Don't touch

- Do not wrap screens that already have a `CareBeaconAppBar` or `Emergency999Screen`'s solid crimson header band.
- No new dependencies.

## STOP if

- Any of the 3 quoted `Scaffold(body: Scrollbar(` lines no longer match.
- Any golden/widget test fails twice.

## When you're done

Tell the developer that scrolled cards on Home, Trends, and Alerts now dissolve softly beneath the Android status bar, and point them to scrolling down on the Home Dashboard to see it.
