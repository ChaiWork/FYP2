# Fix: Tapping the active bottom navigation tab does not scroll the screen back to the top

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/bottom-nav-reselect
- **Needs new dependency**: none

## Why

When a user scrolls down to read disclaimers on Home, baseline history on Trends, or caregiver pairing on Alerts and taps the active tab icon again, native muscle memory expects the page to smoothly scroll back to the top.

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

## The fix

1. Create `mobile/lib/core/routing/tab_scroll_registry.dart` holding one `ScrollController` per primary tab (`home`, `trends`, `alerts`) plus `scrollTabToTop(int index)` animating smoothly to `0` (`300ms`, `Curves.easeOutCubic`).
2. Attach each controller to both `PrimaryScrollController`, `Scrollbar`, and `SingleChildScrollView` in `dashboard_screen.dart`, `health_trends_screen.dart`, and `alerts_and_caregiver_screen.dart` (preserving status-bar scroll-to-top per `/flutter-ui-essentials`).
3. In `CareBeaconBottomNavigationShell._onSelect(int index)` inside `carebeacon_router.dart`:

```dart
// target
  void _onSelect(int index) {
    if (index == navigationShell.currentIndex) {
      TabScrollRegistry.scrollTabToTop(index);
      return;
    }
    navigationShell.goBranch(index, initialLocation: false);
  }
```

## Steps

1. Create `mobile/lib/core/routing/tab_scroll_registry.dart` with `homeController`, `trendsController`, `alertsController`, and `scrollTabToTop(int index)`.
2. Wire the controllers (wrapped with `PrimaryScrollController` + passed to `Scrollbar` and `SingleChildScrollView`) on `dashboard_screen.dart`, `health_trends_screen.dart`, and `alerts_and_caregiver_screen.dart`.
3. Update `_onSelect` in `mobile/lib/core/routing/carebeacon_router.dart` to call `TabScrollRegistry.scrollTabToTop(index)` when `index == navigationShell.currentIndex`.

## Check it

`dart analyze` and `flutter test` exit clean in `mobile/`.
Verify `TabScrollRegistry` appears in `carebeacon_router.dart`, `dashboard_screen.dart`, `health_trends_screen.dart`, and `alerts_and_caregiver_screen.dart`.

## Don't touch

- Leave `AiCaregiverScreen`'s own chat `ScrollController` untouched (reselecting chat should not jump users away from the latest message).
- No new dependencies.

## STOP if

- `_onSelect` in `carebeacon_router.dart` no longer matches the quoted excerpt.

## When you're done

Tell the developer that tapping the active Home, Trends, or Alerts tab now smoothly scrolls the screen back to the top, and point them to scrolling down on Home and tapping the Home tab icon to test it.
