---
name: carebeacon-frontend-standard
description: Enforces the approved CareBeacon frontend design system, Figma-to-Flutter implementation patterns, Impeccable 40-point usability criteria, healthcare UX consistency, accessibility, responsive layouts, and UI verification. Use whenever creating, modifying, reviewing or extending CareBeacon mobile or web frontend interfaces.
---

# CareBeacon Approved Frontend Engineering Standard

Preserve and enforce CareBeacon's *Quiet Clinical Confidence* aesthetic, Figma prototype (`szHSJ6sX8xE5ifVZly0AsO`, v11 `40/40` static spec), and approved requirements (`PROJECT_DESIGN_303808.pdf`: `CB_01_01`–`CB_05_04`) across all Mobile (Flutter), Smartwatch, and Web (Next.js) UI work.

---

## Reference Library (Load As Needed)

- **Tokens, Colours, Typography, Spacing, Radii:** [references/design-system.md](./references/design-system.md)
- **Reusable Widgets & Component Specs:** [references/component-patterns.md](./references/component-patterns.md)
- **Impeccable 40/40 Heuristic Standard & Runtime Gates:** [references/impeccable-40-checklist.md](./references/impeccable-40-checklist.md)
- **Flutter Engineering & `/flutter-ui-essentials` Rules:** [references/flutter-ui-guidelines.md](./references/flutter-ui-guidelines.md)
- **Verified CareBeacon UI Code Examples:** [examples/approved-ui-patterns.md](./examples/approved-ui-patterns.md)

---

## Mandatory 8-Stage Execution Workflow

### Stage 1 — Understand Before Designing
1. Identify whether the change touches Mobile (`mobile/`), Web Caregiver (`VIEW_ONLY`), or Web Admin (`Zero-PHI`).
2. Inspect the corresponding frame in Figma `szHSJ6sX8xE5ifVZly0AsO` (`01 · Tokens & Components`, `02 · Mobile`, `03 · Web`, `04 · Smartwatch Link`) and map screens via `docs/figma/flutter-screen-mapping.md`.
3. Inspect existing reusable components (`mobile/lib/core/widgets/`) before writing new UI.
4. List every required state for the workflow: normal, elevated, high-risk/999, missing/unavailable (`—` ≠ `0`), stale `> 6h`, permission denied, offline 7-day SQLite queue, loading, empty, and error recovery.

### Stage 2 — Follow the Approved Design
1. Use only tokens from `CareBeaconColors`, `CareBeaconSpacing`, `CareBeaconRadii`, `CareBeaconTheme` ([references/design-system.md](./references/design-system.md)) — never introduce arbitrary hex codes, gradients, glassmorphism, or "boxitis".
2. Reuse approved components ([references/component-patterns.md](./references/component-patterns.md)): `VitalMetricCard`, `RiskStatusBanner`, `HealthStatusBadge`, `PersonalBaselineCard`, `HealthTrendChart`, `HealthConnectStatusCard`, `CareBeaconButton`, `CareBeaconTextField`, `CaregiverChatBubble`, `AIDisclaimerBanner`, `SafetyWarningCard`, `EmergencyGuidanceCard`, and standardized state cards.
3. Preserve clinical & privacy boundaries:
   - Exact 6 daily metrics (Manual Arm-Cuff BP strictly distinct from watch telemetry; optional ECG `CB_02_04` always non-mandatory & `Not 12-Lead`).
   - Exact 3 risk tiers (`Low · Fit`, `Moderate · Unfit`, `High · Emergency` on `SpO2 < 95%`), never communicated by colour alone.
   - `None`, `Diabetes Mellitus`, `Hypertension`, `Dyslipidemia` chronic condition dropdown (`CB_01_02`).
   - Mandatory Non-MDA (KKM/SIRIM) & Non-Diagnostic AI disclaimers.
   - Caregiver strictly `VIEW_ONLY` (only `Seeking Help`, `Ignore`, Clinic PDF); Admin strictly `Zero-PHI`; **no separate doctor portal**.
4. When a new requirement legitimately conflicts with an existing rule, stop and explain what changes, which rule is affected, and how the rest of the system stays consistent before editing.

### Stage 3 — Apply Flutter UI Essentials
For all Flutter UI tasks (`mobile/`), read and apply `/flutter-ui-essentials` (`C:\Users\Panda\.agents\skills\flutter-ui-essentials\SKILL.md`) alongside [references/flutter-ui-guidelines.md](./references/flutter-ui-guidelines.md):
- `BottomPadding` & `Scrollbar` (never wrap scrollable lists in `SafeArea`).
- Outer scroll views free of horizontal padding when hosting edge-to-edge horizontal chip lists.
- `StringX.orPlaceholder()`, `DateTimeX`, `NumX` + `FontFeature.tabularFigures()` on vitals/timers.
- `BetterNetworkImage` with pre-allocated dimensions.
- Proper `keyboardType`, `autofillHints`, `AutofillGroup` + `TextInput.finishAutofillContext()`, `textInputAction`, `keyboardDismissBehavior.onDrag` (not on chat), `FocusManager.instance.primaryFocus?.unfocus()` before sheets/dialogs, and `HitTestBehavior.opaque` with `>= 48dp` targets.

### Stage 4 — Implement
1. Compose cleanly from existing components (`examples/approved-ui-patterns.md`); keep business/clinical logic in ViewModels/Repositories (`Never` inside `build()`).
2. Avoid `IntrinsicHeight` around semantic rails — use `Stack` + `Positioned` with `Clip.antiAlias`.
3. Enforce touch target floors (`>= 48dp` mobile/watch, `>= 44px` web) and `>= 14px` primary typography floor.

### Stage 5 — Critique
Run `/impeccable critique` using [references/impeccable-40-checklist.md](./references/impeccable-40-checklist.md):
- Score each of the 10 Nielsen heuristics (`H1`–`H10`, `0`–`4`, total `/40`) independently with concrete evidence.
- Classify any defects into `P0` (critical clinical/privacy/usability blocker), `P1`, `P2`, and `P3`.

### Stage 6 — Improve
Fix all identified issues:
- If invoking `/flutter-improve-design` for a fresh UI audit, obey its strict **audit-only** rule (write only to `docs/improvements/design/`, then execute self-contained plans in a dedicated implementation step).
- Use Impeccable refinement guidance (`clarify`, `harden`, `adapt`, `polish`, `layout`, `typeset`) only for verified issues, keeping existing design identity intact.

### Stage 7 — Validate
Run objective checks before concluding:
1. **Static analysis:** `dart analyze lib test integration_test` (`0 issues` in `mobile/`).
2. **Automated tests & responsiveness:** `flutter test` verifying behaviour, validation, and zero overflow across `412×915`, `390×844`, and `360×800` (mobile) or `1440×900`, `1366×768`, `768×900`, and `390×844` (web).
3. **Visual comparison:** Inspect rendered goldens (`mobile/test/goldens/*.png`) or screenshots directly against Figma `szHSJ6sX8xE5ifVZly0AsO`.
4. **Honesty gate:** Never claim runtime `40/40` without verifying runtime-only gates (`TalkBack/VoiceOver`, `200%` OS text scaling, live Dark Mode, live Health Connect OAuth, live keyboard focus & `@media print` A4 pagination). Explicitly list unverified runtime items.

### Stage 8 — Report
Conclude with a concise factual report covering:
- Files changed and Figma frame alignment.
- Existing components reused and any new components added.
- Flutter UI Essentials / Accessibility rules verified.
- Test, analysis, and screenshot verification results.
- Honest Impeccable heuristic assessment and any remaining unverified runtime items.
