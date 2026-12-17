# CareBeacon Impeccable 40-Point Evaluation Standard

**Source Audit:** `carebeacon_impeccable_critique_report.md` (`v11 (Final)` — Mobile `40 / 40`, Web `40 / 40` on Figma file `szHSJ6sX8xE5ifVZly0AsO`)  
**Rule:** Never claim `40 / 40` from visual polish alone. Every `4 / 4` requires verifiable screen, component, interaction, or automated-test evidence, and runtime-only gates (`TalkBack`, `200%` text scaling, live keyboard focus traversal, `@media print`, live Health Connect OAuth, live RBAC) must be marked **Unverified** if only static mockups or headless tests ran.

---

## Scoring Scale (Per Heuristic, `0`–`4`)

- `0 / 4`: Missing, broken, or clinically/privacy harmful.
- `1 / 4`: Major usability or clinical clarity blocker.
- `2 / 4`: Partially functional; significant P1/P2 gaps remain.
- `3 / 4`: Strong implementation with minor identifiable weaknesses (P3).
- `4 / 4`: Complete, consistent across breakpoints/states, clinically safe, and verified with concrete evidence.

---

## The 10 Nielsen Heuristics — CareBeacon 4/4 Criteria & Evidence

### H1 — Visibility of System Status (`4 / 4`)
- **What 4/4 Looks Like:** Every surface immediately shows sync freshness, connection/offline state, battery/stale condition, countdown timers, calibration progress (`Day X/30`), AI response streaming ETA (`<= 3.5s` per NFR 1.2), and alert dispatch attribution.
- **Pre-Implementation Checks:** Are timestamps present on vitals and cuff BP? Is offline cache progress shown (`X of 7 Days Cached Locally`)? Are stale-data notices (`> 6h` / `< 10%` battery) visually distinct from clinical alerts? Is `View-Only Access` visible on Caregiver Web and `Zero-PHI Mode` on Admin Console?
- **Common Mistakes:** Showing stale/missing readings without timestamps; hiding `15-minute` pairing countdown; omitting loading/streaming progress on AI chat; rendering Caregiver `Revoked` and `Offline` states inside the same ambiguous banner.
- **CareBeacon Evidence (`v11`):** Exact sync math (`Synced 12m ago · 78%`), Day `12/30` calibration bar (`M3c`), `target <= 3.5s` streaming skeleton (`M5c`), offline `3 days saved` + `Unsent` (`M5d`), `14m 20s` code countdown (`M6`), `✓ Mei Lin Alerted` (`M5b`), Web `View-Only` pill across all 4 breakpoints, and Admin `Zero-PHI Mode` + capacity warning (`W4`).
- **How to Verify:** Inspect all state branches (Connected, Denied, Missing Data, Offline 7d, Stale `> 6h`, Loading, Revoked) in Figma/Flutter golden PNGs or live widget state toggles.

### H2 — Match Between System and Real World (`4 / 4`)
- **What 4/4 Looks Like:** Plain-language Malaysian clinical phrasing, human-readable units and relative dates (`Today`, `Yesterday`, `mmHg`, `bpm`), honest intraday pacing, and authentic clinical/regulatory disclaimers.
- **Pre-Implementation Checks:** Are medical/jargon terms avoided (`top number` / `bottom number` for cuff BP)? Are morning step counts evaluated calmly against pace rather than flagged as heart-like emergencies? Are Malaysia `999`, `+60`, `MDA (KKM/SIRIM)`, and Asian `< 135/85 mmHg` home BP targets preserved?
- **Common Mistakes:** Flagging `2,140 steps` at `9:45 AM` as abnormal; claiming smartwatch sensors are medical-grade or measure cuff BP; displaying raw ISO `DateTime` strings (`2026-12-15T09:30:00Z`).
- **CareBeacon Evidence (`v11` + Flutter):** `DateTimeX.formattedDayOrDate` (`Today`, `Yesterday`, `14 Dec 2026`), `NumX.humanizedCount()` (`2,140 steps`), intraday `On pace` pine badge (`M3`/`M3d`), `Non-MDA (KKM/SIRIM)` disclaimer, `Not 12-Lead` optional ECG label (`M2b`, `W3`).
- **How to Verify:** Audit all visible strings for raw `null`, raw `DateTime`, unformatted numbers, or unapproved medical claims.

### H3 — User Control and Freedom (`4 / 4`)
- **What 4/4 Looks Like:** Predictable back navigation (`48dp` `← Back`), direct returning-user Sign In bypassing onboarding (`M1`), `Skip` on optional Daily Check-In (`M3b`), `Stop` on AI generation (`M5c`), confirmation dialogs before irreversible/safety actions, `15-Second Undo Snackbar` on `Ignore`/BP save, and persistent `Sign Out` + `Clear Filters` + `Esc` on Web.
- **Pre-Implementation Checks:** Do modals have explicit cancel (`Keep Alert Active`, `Keep 999 Screen Open`, `Keep Linked`)? Can filtered empty alert/audit tables be cleared in one click? Does bottom nav stay hidden on pushed forms (`ManualBpScreen`, `Emergency999Screen`, `ClinicReportScreen`)?
- **Common Mistakes:** Forcing returning users through onboarding; omitting Undo after `Ignore`; putting bottom nav bar inside the Emergency 999 takeover; omitting `Clear Filters` on `W2`/`W4`.
- **CareBeacon Evidence (`v11` + Flutter):** `CareBeaconRouter` keeps forms/emergency outside `StatefulShellRoute`; `showCareBeaconConfirmDialog` wraps `Ignore`, `Revoke`, `Sign Out`, and `Cancel Emergency 999`; `ScaffoldMessenger` provides 15s `Undo` on `Ignore` and BP save; `W2b` & `W4` include `Clear All Filters`.
- **How to Verify:** Walk every pushed route back stack and test cancel/undo paths in widget/integration tests.

### H4 — Consistency and Standards (`4 / 4`)
- **What 4/4 Looks Like:** Unified tokens across Mobile & Web, identical 6 metrics & 3 risk tier names (`Low · Fit`, `Moderate · Unfit`, `High · Emergency`), geometric icon+label badges on every status, uniform vector icons, reconciled figures across screens and PDFs, and zero sub-`48dp` (mobile) / `< 44px` (web) controls.
- **Pre-Implementation Checks:** Do all vital cards use `VitalMetricCard` and risk banners use `RiskStatusBanner`? Are any buttons `< 48dp` or text `< 14px`? Do sample metrics/alert counts match between Mobile, Caregiver Web, and Clinic Summary PDF?
- **Common Mistakes:** Inventing per-screen card styles or dot-only indicators; mixing `"High BP"` with `"Hypertension"` in `CB_01_02` dropdown; hiding `mmHg` or `SpO2 %` labels on compact tablet/mobile-web cards.
- **CareBeacon Evidence (`v11`):** Deterministic Figma check passed `sub14: 0`, `smallBtns: []`, `clipped: []`; exact `68–80 bpm` band & `5 physiological + 1 watch-offline = 6 alerts` across `W1`–`W3`; consistent `48dp` `CareBeaconButton`/`CareBeaconIconButton` across `mobile/`.
- **How to Verify:** Run `dart analyze`, inspect `CareBeaconTheme` & tokens, and run `flutter test` layout checks at `412×915`, `390×844`, and `360×800`.

### H5 — Error Prevention (`4 / 4`)
- **What 4/4 Looks Like:** Prevents accidental clinical dismissal, dangerous inputs, and privacy leaks before they happen: unchecked dual-disclaimer consent gate, doctor-locked `SpO2 < 95%` baseline override, inverted-BP validation (`sys <= dia`), Caregiver pre-auth Zero-PHI lock, Admin verified-ticket lock + exclusion of PHI shortcuts, and confirmation modals before destructive/safety actions.
- **Pre-Implementation Checks:** Is `BP Systolic <= Diastolic` rejected with clear swap/correction guidance? Are `None / Diabetes Mellitus / Hypertension / Dyslipidemia` enforced as a strict dropdown (`CB_01_02`)? Are Admin shortcuts/UI blocked from accessing patient charts or Clinic PDF?
- **Common Mistakes:** Letting Caregivers edit patient profile/BP; letting Admins view patient vitals; counting `Stale · Watch Offline` toward the `3-Ignore` clinical escalation counter; single-tap dismissing a `999` emergency alert without confirmation.
- **CareBeacon Evidence (`v11` + Flutter):** `ManualBpScreen` rejects `sys <= dia` and out-of-range cuffs; `HealthProfileScreen` uses `DropdownButtonFormField<ChronicCondition>` with doctor-only lock notice; `AlertsAndCaregiverScreen` excludes `isStaleDataNotice` from `consecutiveClinicalIgnores`; `W0` locks pairing behind auth and `W4b` blocks unlock on unverified ticket.
- **How to Verify:** Unit/widget-test invalid form submissions (`88/144` BP), 3-ignore counter excluding stale notices, and unacknowledged disclaimer gating.

### H6 — Recognition Rather Than Recall (`4 / 4`)
- **What 4/4 Looks Like:** Live readings always appear alongside personal 30-day baselines (`+18 vs 76 bpm avg`), `Emergency999Screen` pre-populates the full `Read to 999 Operator` script (name, age, sex, chronic condition, HR/SpO2/Cuff BP, home address), AI chat surfaces prompt chips + `30d + Asian Norms` tag, and alerts show exact actor/timestamp (`Seeking Help by Mdm. Aminah (Phone)`).
- **Pre-Implementation Checks:** Can a stressed older adult call `999` without remembering their address or last BP? Does every chart have clear Y-axis ticks, baseline corridor band, and unit labels (`bpm`, `%`, `mmHg`)?
- **Common Mistakes:** Showing bare numbers without personal baseline comparison; omitting units on compact mobile-web cards; hiding password visibility toggle.
- **CareBeacon Evidence (`v11` + Flutter):** `VitalMetricCard` pairs value + unit + `baselineComparison` + source pill; `Emergency999Screen` pre-fills `Read to 999 Operator`; `SignInScreen` provides `48dp` password visibility toggle; `W3` uses monochrome `[HIGH]` / `[ELEVATED]` / `[NORMAL]` print brackets.
- **How to Verify:** Inspect `Emergency999Screen`, `DashboardScreen`, and `HealthTrendsScreen` goldens for units, baseline labels, and pre-populated operator details.

### H7 — Flexibility and Efficiency (`4 / 4`)
- **What 4/4 Looks Like:** Returning users sign in without repeating onboarding; 1-tap `Log Cuff BP` and `Daily Check-In` from Home; suggested prompt chips in AI chat; 1-tap `Copy Code` & `New Code`; `7 / 14 / 30 Days` Clinic PDF window switcher; multi-facet table filters + role-scoped keyboard shortcuts on Web (`W2c` Caregiver vs `W4c` Admin).
- **Pre-Implementation Checks:** Are common daily workflows reachable in 1–2 taps from Home? Do numeric fields use `TextInputType.number` and auth forms use `AutofillGroup` + `textInputAction`? Does tablet (`768×900`) retain metric & timeframe switching (`Metric: Heart Rate ▾`, `1D | 7D | 30D`)?
- **Common Mistakes:** Burying Manual BP 3 levels deep; stripping timeframe/metric filters on laptop/tablet viewports; blocking keyboard shortcuts inside inputs (runtime check).
- **CareBeacon Evidence (`v11` + Flutter):** `DashboardScreen` exposes `Log Cuff BP` and `Daily Check-In` in 1 tap; `SignInScreen` implements `AutofillGroup` + `TextInput.finishAutofillContext()`; `AiCaregiverScreen` offers 3 quick chips; Web `W0c`/`W1b`/`W2c`/`W4c` preserve full filtering and shortcuts.
- **How to Verify:** Walk end-to-end tasks (`integration_test/app_test.dart`) and verify `keyboardType` / `autofillHints` / `textInputAction` on all forms.

### H8 — Aesthetic and Minimalist Design (`4 / 4`)
- **What 4/4 Looks Like:** Disciplined *Quiet Clinical Confidence* aesthetic (`#F6F8F7` porcelain canvas, crisp `#FFFFFF` cards, `#0B4F4A` botanical pine, `4px–4.5px` left semantic rails instead of full-card warning fills, generous chart spacing, zero clutter, zero clipping across viewports).
- **Pre-Implementation Checks:** Is there visual hierarchy between the primary triage banner and secondary footnotes? Are charts readable with clear padding and uncluttered legends? Did you avoid generic SaaS gradients, excessive drop shadows, and identical border radii everywhere?
- **Common Mistakes:** Turning every box into a bordered square ("boxitis"); flooding full vital cards with pink/yellow backgrounds; leaving dead empty voids on bottom of mobile screens.
- **CareBeacon Evidence (`v11` + Flutter):** Zero clipped frames across `412×915`, `390×844`, `360×800`, and all 4 Web breakpoints; `VitalMetricCard` & `RiskStatusBanner` keep dark `#111C1B` ink on `#FFFFFF` surface with `4px–4.5px` left semantic rails.
- **How to Verify:** Visual comparison of `mobile/test/goldens/*.png` against Figma `02 · Mobile` frames and screenshot inspection of Web breakpoints.

### H9 — Error Recognition and Recovery (`4 / 4`)
- **What 4/4 Looks Like:** Plain-language, calm, actionable error/edge-case recovery states covering every failure mode: 5-try auth lockout (`ErrorState`), inverted BP validation (`ManualBpScreen` + swap/correction), Health Connect unavailable/denied (`PermissionDeniedState`), missing watch records (`MissingDataCard` reassuring "not health deterioration"), offline 7-day cache (`OfflineState` with `Retry Sync Now`), AI offline/failure (`CaregiverChatBubble` `Retry Message` + prominent `48dp` `Call 999` CTA), Web zero-match filter (`Clear All Filters`), Caregiver `Revoked` (`W0d`) vs `Offline` (`W0e`), and Admin unverified ticket (`W4b`).
- **Pre-Implementation Checks:** Does every error state tell the user (1) what happened, (2) what they see/why, (3) a concrete next button, and (4) preserve their unsaved/offline data?
- **Common Mistakes:** Displaying `CircularProgressIndicator` forever or silent blank screens; merging AI loading and AI network failure into one confusing screen; omitting `Retry` buttons; plotting `null` sensor readings as `0`.
- **CareBeacon Evidence (`v11` + Flutter):** `CareBeaconAIAndSystemWidgets` provides dedicated `LoadingSkeleton`, `EmptyState`, `ErrorState`, `OfflineState`, `PermissionDeniedState`, `AIResponseLoading`, and `MissingDataCard`; `HealthTrendChart` breaks lines on `null` points instead of dropping to `0`.
- **How to Verify:** Toggle every Demo state on `HealthConnectScreen` & `AiCaregiverScreen` and test invalid BP / zero-match / revoked states.

### H10 — Help and Documentation (`4 / 4`)
- **What 4/4 Looks Like:** Contextual help right at the point of clinical or technical need: `M4b` Quick Help & Safety Guide (`help_guide_sheet.dart`) covering (1) 5-minute seated home-cuff BP protocol & `< 135/85` Asian target, (2) `SpO2 < 95%` lung-floor clinician unlock via Clinic PDF, and (3) View-Only Family Sharing & Non-MDA watch limits; plus `48dp` `?` triggers on Dashboard, Trends, Alerts, BP, and Profile, and `44px` Help/Runbook/Keyboard Shortcut triggers on Caregiver & Admin Web.
- **Pre-Implementation Checks:** Are both mandatory disclaimers (`CB_03_03` Non-MDA Watch & `CB_03_09` Non-Diagnostic AI) permanently accessible without cluttering? Do forms explain *why* data is requested (e.g., home address for 999 operator)?
- **Common Mistakes:** Hiding disclaimers only in legal fine print during signup; omitting cuff measurement guidance on BP entry; omitting runbooks/shortcuts help on Admin/Caregiver Web.
- **CareBeacon Evidence (`v11` + Flutter):** `showCareBeaconHelpSheet(context)` reachable via `CareBeaconIconButton` (`48×48dp`) on Home, Trends, BP, Alerts, and Profile; `AIDisclaimerBanner` & `SafetyWarningCard` displayed cleanly on Home, Sign-In, AI, HC, and Clinic PDF screens.
- **How to Verify:** Verify `?` help triggers are `>= 48dp` mobile / `>= 44px` web and open readable documentation sheets without keyboard focus bugs (`FocusManager.instance.primaryFocus?.unfocus()`).

---

## Mandatory Runtime Verification Gates (Required Beyond Static Figma / Headless Goldens)

Before claiming **runtime** `40 / 40`:
1. **Mobile Runtime:** TalkBack/VoiceOver semantics & focus trapping (`Emergency999Screen`, `showCareBeaconConfirmDialog`), `200%` `MediaQuery.textScaler` reflow on `390×844`, complete `ThemeData.dark()` WCAG AA parity, live Android Health Connect OAuth permission loop, 7-day SQLite offline sync `<= 30s`, Wear OS `Hold to Ignore` haptics / 2-step fallback, and `tel:999` / caregiver dialer intents.
2. **Web Runtime:** Live `Tab`/`Shift+Tab` order, `3px` `:focus-visible` pine focus ring, modal focus trap & `Esc` restoration, `G + O/A/P/S` shortcut suppression in inputs, `role="alert"` / `aria-live`, `@media print` single-page A4 monochrome PDF (`W3`), backend RBAC blocking PHI routes for Admin, guaranteed Zero-PHI browser cache purge on `CB_01_03` revoke, and fluid reflow at `200%` browser zoom (`390px`–`1440px`).
