# CareBeacon Approved Component Patterns

Every UI component below is grounded in `01 · Tokens & Components` (`2:2`), `02 · Mobile` (`2:3`), `03 · Web` (`2:4`), and implemented in `mobile/lib/core/widgets/`. Reuse these components before creating new visual primitives.

---

## 1. Core Chrome & Action Components (`carebeacon_core_widgets.dart`)

### `CareBeaconAppBar`
1. **Purpose:** Calm header bar for pushed secondary screens (`Sign In`, `Register`, `Disclaimers`, `Health Profile`, `Health Connect`, `Log Home-Cuff BP`, `Daily Check-In`, `Clinic Summary PDF`).
2. **Appearance & Layout:** `60px` height (`preferredSize`), `canvas` (`#F6F8F7`) background, `0` elevation, optional `48×48dp` back icon button (`Icons.arrow_back_rounded`), `titleLarge` (`18px w700`) title with ellipsis, optional trailing action widget (e.g., `Skip`, `Step X of 4` pill, `? Help`).
3. **Accessibility & Reuse:** Reuse on every pushed route outside the 4-tab `StatefulShellRoute` bottom bar. Never override back button target to `< 48dp`.

### `CareBeaconButton` & `CareBeaconIconButton`
1. **Purpose:** Primary, secondary, danger, ghost CTAs and circular icon actions.
2. **Appearance & Variants:**
   - `primary`: `#0B4F4A` fill, white bold text, `12px` radius.
   - `secondary`: `#FFFFFF` fill, `#0B4F4A` `1.5px` border & text.
   - `danger`: `#B91C1C` fill, white text (Emergency 999 / Urgent Guidance).
   - `ghost`: transparent fill, `#D6E0DD` border, `#111C1B` text (`Revoke`, `Sign Out`, `I Am Safe | Cancel Alert`).
3. **Typography & Sizing:** `15px w700`, `13px/16px` padding, enforced `minHeight: 48` (`CareBeaconSpacing.minTouchTarget`), optional `isLoading` spinner. `CareBeaconIconButton` enforces `48×48dp` `InkWell` wrapped in `Tooltip` + `Semantics(button: true, label: tooltip)`.
4. **Responsive:** `fullWidth: true` by default; `fullWidth: false` inside horizontal rows or compact list items.

### `CareBeaconTextField`
1. **Purpose:** Accessible form input wrapping `TextFormField` + external bold label (`labelMedium` `14px w600`/`w700`).
2. **Appearance & Spacing:** `10px` radius (`CareBeaconRadii.inputBorder`), `#FFFFFF` fill, `14px` horizontal/vertical padding, `#B8C7C3` idle border, `2px` `#0B4F4A` focused border, `#B91C1C` error border. `6px` gap between label and input; `counterText: ''` suppresses `0/50` noise.
3. **Interaction & Accessibility:** Strictly applies `/flutter-ui-essentials`: leaves `keyboardType` & `textInputAction` `null` when `maxLines > 1`; maps `autofillHints`, `autocorrect`, and `inputFormatters` appropriately.

### `CareBeaconCard` & `CareBeaconSectionHeader`
1. **Purpose:** Base surface container (`14px` radius, `1px` `#D6E0DD` border, `0` elevation, `16px` default padding) and two-line section header with optional trailing action (`Trends →`).
2. **Interaction:** Supports optional `onTap` via `Material` + `InkWell` with matching `cardBorder`.

### `showCareBeaconBottomSheet` & `showCareBeaconConfirmDialog`
1. **Purpose:** Contextual guides (`M4b` Help Sheet) and high-stakes confirmation modals (`M6b`: Ignore alert, Revoke Caregiver, Sign Out, Cancel Emergency 999).
2. **Interaction:** Both call `FocusManager.instance.primaryFocus?.unfocus()` before opening so soft keyboards do not snap back on dismissal. Modals stack full-width `48dp` buttons (`cancelLabel` Secondary above `confirmLabel` Primary/Danger) with `18px` modal corner radius.

### `CareBeaconBottomNavigationShell` (`carebeacon_router.dart`)
1. **Purpose:** Persistent 4-tab Android primary navigation (`Home`, `Trends`, `AI Carer`, `Alerts`).
2. **Appearance:** `70px` height `NavigationBar`, `#FFFFFF` surface, `#E6F2F0` soft pine selection pill, `24px` Material vector icons, dynamic pending alert `Badge` on `Alerts`, `14px` label text.
3. **Reuse Rule:** Pushed detail/form/emergency screens MUST route outside `StatefulShellRoute` so bottom nav never obscures forms or the 999 emergency screen. Web Caregiver/Admin use a `248px`–`260px` persistent desktop sidebar (`W1`/`W4`), tablet compact tabs (`768px`), and mobile-web header navigation (`390px`).

---

## 2. Clinical & Health Metric Components (`carebeacon_health_widgets.dart`)

### `VitalMetricCard`
1. **Purpose:** Displays one of the 6 approved daily metrics (`Heart Rate`, `SpO2`, `Blood Pressure`, `Daily Steps`, `Stress Score`, `Sleep Duration`).
2. **Appearance & Layout:** Crisp `#FFFFFF` card (`14px` radius) with a **`4px` left semantic accent rail** (`Stack` + `Positioned(left: 0, top: 0, bottom: 0, width: 4)` — never `IntrinsicHeight`), metric label + status icon (`✓` normal / `⚠` elevated / `?` unavailable), large tabular numeral (`25px` standard, `21px` BP), unit (`bpm`, `%`, `mmHg`, `steps`, `/100`, `hrs`), baseline comparison line (`13px w600`), and bottom source pill (`Manual Cuff` in sky-blue `infoBg`, or watch source in `subtleWell`).
3. **States (4 Variants from Figma `01` `48:275`):** Normal (Pine rail), Elevated (Amber rail), Unavailable/Missing (`—` or `Unavailable` + calm `stale` rail + `unavailableReason`, **never plotted as `0`**), and Manual Home Cuff (`infoBg` source badge).
4. **Interaction:** Tapping BP routes to `/blood-pressure`; tapping watch metrics selects that metric and navigates to `/trends`.

### `RiskStatusBanner` & `HealthStatusBadge`
1. **Purpose:** Hero clinical triage summary (`CB_03_05`, `CB_03_06`) and non-color-only risk pill.
2. **Appearance & Layout:** `#FFFFFF` card with **`4.5px` left semantic rail**, `HealthStatusBadge.fromRisk(level)` (`Low · Fit`, `Moderate · Unfit`, `High · Emergency`), optional `Alert #N Today` counter, plain-English `explanation`, `30d normal` + duration summary, 3-segment baseline horizon bar, `MeasurementTimestamp`, and conditional actions (`Open Urgent 999 Guidance` for High Emergency, or `Seeking Help` / `Ignore` row for pending Moderate alerts).
3. **Accessibility:** Never communicates risk by hue alone (`icon + label + rail + border`). Uses `Wrap` for badge rows to stay overflow-safe down to `360px` and high OS text scaling.

### `PersonalBaselineCard`
1. **Purpose:** Shows either Day `< 30` calibration progress (`LinearProgressIndicator` + protective clinically validated adult range explanation: `HR 60–90 bpm, SpO2 >= 95%, Sleep 6–9h`) OR active 30-day personal normal summary + post-illness recalibration date (`CB_02_03`).

### `HealthTrendChart`
1. **Purpose:** Interactive Daily / Weekly / 30-Day comparison chart (`CustomPainter` in Flutter, Recharts + accessible data table in Web).
2. **Appearance:** `190px` plot height (or `148px+` breathing room in Figma `M4`), Y-axis grid ticks, shaded `#E6F2F0` 30-day personal normal corridor band, `#0B4F4A` `2.5px` series line, `#D97706` amber highlight dots on abnormal peaks, and **explicit line breaks on `null` gaps** labeled `Gap = Missing data (not 0)` in the legend.

### `HealthConnectStatusCard`, `MissingDataCard` & `ManualBloodPressureCard`
- **`HealthConnectStatusCard`:** Displays connected watch name, connection label, optional battery %, and `MeasurementTimestamp`; shifts cleanly between `#FFFFFF` (connected), `#FFF7E6` (permission denied), and `#EFF3F7` (`staleOffline` `> 6h` / `< 10%` battery).
- **`MissingDataCard`:** Sky-blue `#F0F9FF` info card (`Missing Data Is Not Health Deterioration`) explaining partial/missing Health Connect records honestly without inventing values.
- **`ManualBloodPressureCard`:** Shows `${systolic}/${diastolic} mmHg` in `vitalNumber(22)` with timestamp, cuff note, and optional `48dp` `Log BP` CTA.

---

## 3. AI, Safety & System State Components (`carebeacon_ai_and_system_widgets.dart`)

### AI Chat & Emergency Components
- **`CaregiverChatBubble`:** User bubbles aligned right (`#0B4F4A` fill, white text); AI bubbles aligned left (`#FFFFFF` fill, `#D6E0DD` border, `sourceTag` badge such as `30d + Asian Norms`, formatted timestamp). Failed offline messages turn soft crimson (`#FEF2F2`) with a `48dp` `Retry Message` secondary button.
- **`AIResponseLoading`:** Soft pine banner (`#E6F2F0`) showing spinner, `"CareBeacon AI is reviewing your 30-day normal..."`, `"Target first token <= 3.5 seconds (NFR 1.2)"`, and an optional `Stop` action.
- **`AIDisclaimerBanner`:** Persistent non-diagnostic notice (`compact: true` for chat/sign-in, full banner for dashboard/onboarding) stating AI is awareness-only and never diagnoses or adjusts medication.
- **`SafetyWarningCard`:** Soft amber (`#FFF7E6`) Malaysia MDA (`KKM/SIRIM`) non-certified consumer smartwatch disclaimer explaining motion, perfusion, SpO2, and `< 10%` battery skew limits.
- **`EmergencyGuidanceCard`:** Soft crimson (`#FEF2F2`) escalation card with full-width `48dp` `danger` button (`Call 999` / `Report Urgent Symptom`). On dedicated `Emergency999Screen` (`M5b`), pair with Figma's solid `#B91C1C` top header band, `Read to 999 Operator` rose card, numbered `1 / 2 / 3` safety instructions, `Call 999`, `Call Caregiver`, and `I Am Safe | Cancel Alert` confirmation modal.

### Standardized System States (`01` Node `48:376`)
- **`LoadingSkeleton`:** `88px` `#EEF3F1` rounded placeholder (`14px` radius).
- **`EmptyState`:** Centered icon + `titleMedium` heading + `bodySmall` message + optional secondary recovery CTA (`Clear All Filters`, `Log Check-In`).
- **`ErrorState`:** High-contrast `#FEF2F2` card with error icon, clear title/message, and optional `Try Again` CTA (`Sign-In Attention Needed`, BP validation error, Admin ticket verification error).
- **`OfflineState`:** Stale-slate `#EFF3F7` card displaying `"Offline · X of 7 Days Cached Locally"`, explanation of 30s auto-sync on reconnect (NFR 3.2), and `Retry Sync Now` CTA.
- **`PermissionDeniedState`:** Soft amber `#FFF7E6` card with lock icon and `Restore Health Connect Access` primary CTA.
