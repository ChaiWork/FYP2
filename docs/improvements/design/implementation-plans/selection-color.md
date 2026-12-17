# Fix: Text selection and cursors use generic Material colors instead of CareBeacon Botanical Pine

> Follow the steps in order. Run every check. If anything in "STOP if"
> happens, stop and report instead of improvising.

- **Link**: https://flutterpro.design/details/md/selection-color
- **Needs new dependency**: none

## Why

`MaterialApp` applies default tinted colors for text selection in inputs such as Sign In, Register, Health Profile, Manual BP, and AI Virtual Caregiver chat. Matching cursor, selection highlight, and selection handles to CareBeacon's Botanical Pine (`#0B4F4A`) keeps form interaction visually cohesive with the Quiet Clinical Confidence design system.

## Where

```dart
// mobile/lib/core/theme/carebeacon_theme.dart:175 — current
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CareBeaconColors.canvas,
      textTheme: textTheme,
```

## The fix

Add `textSelectionTheme` to `CareBeaconTheme.light()` using `CareBeaconColors.pine` (`#0B4F4A`) at `0.25` alpha for readable highlight contrast and full `#0B4F4A` for the cursor and selection handles:

```dart
// target
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: CareBeaconColors.canvas,
      textTheme: textTheme,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: CareBeaconColors.pine,
        selectionHandleColor: CareBeaconColors.pine,
        selectionColor: CareBeaconColors.pine.withValues(alpha: 0.25),
      ),
```

## Steps

1. Open `mobile/lib/core/theme/carebeacon_theme.dart` and add the `textSelectionTheme` block directly below `textTheme: textTheme,` inside `CareBeaconTheme.light()`.

## Check it

`dart analyze` exits clean in `mobile/`.
Verify `textSelectionTheme` appears once in `mobile/lib/core/theme/carebeacon_theme.dart`.

## Don't touch

- Do not alter `CareBeaconColors` token hex values.
- No new dependencies.
- No refactors, renames, or cleanups beyond the fix.

## STOP if

- `CareBeaconTheme.light()` no longer matches the quoted `ThemeData(` excerpt.
- `dart analyze` fails twice.

## When you're done

Tell the developer that text cursors, selection highlights, and drag handles across all CareBeacon forms now use Botanical Pine (`#0B4F4A`), and point them to the Manual BP or Sign In screen to see it.
