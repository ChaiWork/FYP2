# CareBeacon Flutter UI Guidelines

Applies to all Flutter screens and widgets in `D:\codingProject\FYP2\mobile`. Pairs `CareBeaconTheme` (`lib/core/theme/`) with the installed `/flutter-ui-essentials`, `/flutter-improve-design`, and official Flutter Agent Skills.

---

## 1. Architecture & File Placement

- **Pattern:** MVVM + Repository (`flutter-apply-architecture-best-practices`). Keep UI purely declarative in `lib/ui/features/<feature>/views/`, state & actions in `CareBeaconAppViewModel` (or feature ViewModels), data coordination in `CareBeaconRepository`, and external integrations in `lib/data/services/` (`HealthConnectService`, `LocalTelemetryCacheService`, `CareBeaconApiService`, `ClinicPdfService`).
- **Rule:** Never make HTTP/Health Connect/SQLite calls or run clinical risk logic inside widget `build()` methods. Never fabricate wearable or RAG AI responses in production; keep Demo Mode strictly labeled (`isDemoMode`).

---

## 2. Theme, ColorScheme & Typography Rules

- **Central Tokens Only:** Always import `CareBeaconColors`, `CareBeaconSpacing`, `CareBeaconRadii`, and `CareBeaconTheme` (`mobile/lib/core/theme/`). Do not hardcode ad-hoc hex colours or arbitrary radii in screen files.
- **Font Loading Guard:** When writing helper `TextStyle` factories (`CareBeaconTheme.displayTitle`, `screenTitle`, `vitalNumber`, `monoCode`), guard `GoogleFonts.*()` with `GoogleFonts.config.allowRuntimeFetching` so headless widget tests (`useSystemFontsForTest: true`) never fail on offline font fetches.
- **Typography Floor:** Use `Theme.of(context).textTheme` (`bodySmall` = `14px`, `bodyMedium` = `15px`, `bodyLarge` = `16px`). Keep tabular digits (`FontFeature.tabularFigures()`) on vitals, pairing codes, and timers.

---

## 3. Mandatory `/flutter-ui-essentials` Rules Applied in CareBeacon

Before creating or modifying any Flutter screen, widget, form, or list, verify every applicable rule from `flutter-ui-essentials`:

1. **Lists & Scrolling (`BottomPadding`, `Scrollbar`, Edge-to-Edge):**
   - Never wrap a scrollable page in `SafeArea`; it clips scroll content above the gesture bar. Instead pass `BottomPadding.of(context, minimum: 24)` in scroll padding or append `const BottomPadding()`.
   - When a screen contains a horizontal `ListView` (e.g., metric chips on `HealthTrendsScreen`, prompt chips on `AiCaregiverScreen`), keep horizontal padding **off** the outer vertical `SingleChildScrollView` and apply `EdgeInsets.symmetric(horizontal: 16)` directly to individual sections and inside the horizontal `ListView.separated` so chips scroll cleanly edge-to-edge.
   - Wrap vertical scroll views with `Scrollbar(...)`. When passing a custom `ScrollController` (like `AiCaregiverScreen`), pass the same controller to `PrimaryScrollController`, `Scrollbar`, and `ListView`.
2. **Missing Values, Dates & Numbers (`ui_essentials_extensions.dart`):**
   - Never render raw `null` or empty strings. Use `value.orPlaceholder()` or `value.isUsable` (`StringX`). For missing smartwatch readings, render `"Unavailable"` with an explanatory reason (`MissingDataCard`), never `"0"`.
   - Never render raw `DateTime.toString()`. Format with `DateTimeX` (`formattedDayOrDate`, `formattedDate`, `formattedDateTime`, `formattedTime`).
   - Format counts (`steps`, totals) with `NumX.humanizedCount()` (e.g., `4,120`).
3. **Images (`BetterNetworkImage`):**
   - Never use `Image.network` directly. Always use `BetterNetworkImage` (`extended_image` + `image_fade`) inside an explicit `width`/`height`, `AspectRatio`, or fixed-height `Expanded` so layout never jumps.
4. **Forms, Keyboards & Autofill (`CareBeaconTextField`):**
   - Set `keyboardType`, `autofillHints`, and `textInputAction` (`next` -> `done`) on single-line inputs; leave `keyboardType` and `textInputAction` unset on multiline inputs (`DailyCheckInScreen` notes).
   - Set `autocorrect: false` (never `enableSuggestions: false`) on names, emails, and numeric/code fields; keep `autocorrect: true` on sentence notes & chat.
   - Wrap login/register fields in `AutofillGroup(onDisposeAction: AutofillContextAction.cancel)` and call `TextInput.finishAutofillContext()` **only** when authentication succeeds.
   - Set `keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag` on form scroll views, **never** on `AiCaregiverScreen` chat list.
   - Call `FocusManager.instance.primaryFocus?.unfocus()` before opening any modal sheet, dialog, or dropdown action (never `FocusScope.of(context).unfocus()`).
   - Protect name fields with digits/leading-space/double-space input formatters (`maxLength: 50`, `counterText: ''`, `TextCapitalization.words`) instead of ASCII-only `[a-z]`.
5. **Taps:**
   - Every custom `GestureDetector` with `onTap` must include `behavior: HitTestBehavior.opaque` and enforce `>= 48dp` touch area.

---

## 4. Layout, Responsiveness & Safety Rules

- **Avoid `IntrinsicHeight` in Cards:** `RiskStatusBanner` and `VitalMetricCard` previously triggered `RenderFlex` overflows on narrow phones when wrapped in `IntrinsicHeight`. Always build left semantic rails using `Stack` + `Positioned(left: 0, top: 0, bottom: 0, width: 4.5)` with `Clip.antiAlias`.
- **Prevent Row Overflow:** Wrap long header rows cleanly (`Expanded` on title + `Flexible` on trailing `HealthStatusBadge`, or `Wrap(spacing: 8, runSpacing: 6)`).
- **Responsive Viewports (`flutter-build-responsive-layout`):** Wrap main columns in `Center` -> `ConstrainedBox(maxWidth: 600)` and adapt multi-column grids (`DashboardScreen` 6-metric grid: `2` columns `< 520px`, `3` columns `>= 520px`) using `LayoutBuilder`. Always verify zero overflow at **`412×915`**, **`390×844`**, and **`360×800`**.
- **Navigation (`flutter-setup-declarative-routing`):** Keep `StatefulShellRoute.indexedStack` strictly for the 4 primary tabs (`Home`, `Trends`, `AI Carer`, `Alerts`). Push onboarding, profile, Health Connect, Manual BP, Daily Check-In, Clinic PDF, and Emergency 999 outside the shell.

---

## 5. Audit-Only Discipline (`/flutter-improve-design`) & Known Open Polish Plans

When running `/flutter-improve-design`, **never modify source code directly** — write findings/plans only under `docs/improvements/design/`. Seven self-contained implementation plans from the prior audit already exist in `D:\codingProject\FYP2\docs\improvements\design\implementation-plans/` and can be executed cleanly in dedicated passes when requested:
1. `selection-color.md` — Brand text selection & cursor colours (`CareBeaconTheme`).
2. `google-fonts-glitch.md` — Preload Google Fonts on startup/splash.
3. `haptic-feedback.md` — Tactile haptic feedback on tab switches, submissions, and alerts.
4. `friendly-error-view.md` — Branded `ErrorWidget.builder` fallback.
5. `progressive-fade.md` — Progressive fade under status bar on barless scroll screens.
6. `shader-mask.md` — Trailing fade hint on horizontal metric/prompt chip strips.
7. `bottom-nav-reselect.md` — Tap active bottom nav tab to scroll to top.

---

## 6. Verification Commands (`D:\codingProject\FYP2\mobile`)

Always run after Flutter UI changes:
1. `dart analyze lib test integration_test` (`0 issues`)
2. `flutter test` (widget tests, validation, responsive `412×915`/`390×844`/`360×800` checks, golden comparison if layout changed)
3. Inspect rendered golden PNGs (`mobile/test/goldens/*.png`) or device screenshots side-by-side against Figma `02 · Mobile`.
