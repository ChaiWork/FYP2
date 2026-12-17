# Fix: Horizontal metric chip strips do not hint that more chips sit off-screen

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/shader-mask
- **Needs new dependency**: none

## Why

The horizontal metric selector strip on `HealthTrendsScreen` and the suggested-question strip on `AiCaregiverScreen` can appear to end cleanly right at the screen boundary on certain phone widths. Adding a subtle trailing-edge fade with `ShaderMask` immediately signals that additional metrics and prompts can be scrolled horizontally.

## Where

```dart
// mobile/lib/ui/features/health_trends/views/health_trends_screen.dart:77 — current
                  // Edge-to-edge horizontal metric selector chips (`>= 48dp` height)
                  SizedBox(
                    height: 50,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
```

```dart
// mobile/lib/ui/features/ai_caregiver/views/ai_caregiver_screen.dart:124 — current
                // Suggested question chips (edge-to-edge horizontal strip)
                SizedBox(
                  height: 44,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
```

## The fix

Create `mobile/lib/core/widgets/edge_fade.dart` using an alpha-only horizontal `ShaderMask` fading the trailing edge (`fadeStart: false, fadeEnd: true`), and wrap both horizontal `ListView.separated` widgets inside `EdgeFade(axis: Axis.horizontal, fadeStart: false, fadeEnd: true, child: ...)`.

```dart
import 'package:flutter/material.dart';

class EdgeFade extends StatelessWidget {
  const EdgeFade({
    super.key,
    required this.child,
    this.axis = Axis.horizontal,
    this.fadeStart = false,
    this.fadeEnd = true,
  });

  final Widget child;
  final Axis axis;
  final bool fadeStart;
  final bool fadeEnd;

  @override
  Widget build(BuildContext context) {
    final bool isVertical = axis == Axis.vertical;
    return ShaderMask(
      shaderCallback: (Rect bounds) {
        return LinearGradient(
          begin: isVertical ? Alignment.topCenter : Alignment.centerLeft,
          end: isVertical ? Alignment.bottomCenter : Alignment.centerRight,
          colors: <Color>[
            fadeStart ? const Color(0x00FFFFFF) : const Color(0xFFFFFFFF),
            const Color(0xFFFFFFFF),
            const Color(0xFFFFFFFF),
            fadeEnd ? const Color(0x00FFFFFF) : const Color(0xFFFFFFFF),
          ],
          stops: const <double>[0.0, 0.08, 0.88, 1.0],
        ).createShader(bounds);
      },
      blendMode: BlendMode.dstIn,
      child: child,
    );
  }
}
```

## Steps

1. Create `mobile/lib/core/widgets/edge_fade.dart`.
2. Wrap the horizontal `ListView.separated` inside `SizedBox(height: 50, ...)` in `mobile/lib/ui/features/health_trends/views/health_trends_screen.dart` with `EdgeFade`.
3. Wrap the horizontal `ListView.separated` inside `SizedBox(height: 44, ...)` in `mobile/lib/ui/features/ai_caregiver/views/ai_caregiver_screen.dart` with `EdgeFade`.

## Check it

`dart analyze` and `flutter test` exit clean in `mobile/`.
Verify `EdgeFade` appears in both `health_trends_screen.dart` and `ai_caregiver_screen.dart`.

## Don't touch

- Keep the horizontal `ListView.separated` edge-to-edge padding (`EdgeInsets.symmetric(horizontal: 16)`) intact.
- No new dependencies.

## STOP if

- Either quoted `ListView.separated(scrollDirection: Axis.horizontal` no longer matches.

## When you're done

Tell the developer that horizontal metric chips on Trends and suggested prompts on AI Carer now fade gently at the right edge to signal horizontal scrollability.
