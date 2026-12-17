# CareBeacon Approved Design System ("Quiet Clinical Confidence")

**Figma Source:** `CareBeacon — Prototype (Mobile · Web · Health Connect)` (`fileKey: szHSJ6sX8xE5ifVZly0AsO`, Page `01 · Tokens & Components`, Node `2:2`, Frame `48:107`)  
**Flutter Token Files:** `mobile/lib/core/theme/carebeacon_tokens.dart` & `mobile/lib/core/theme/carebeacon_theme.dart`  
**Design Aesthetic:** *Quiet Clinical Confidence* — calm, geriatric-legible, high-contrast clinical clarity without "boxitis", gradients, glassmorphism, or alarm-fatigue background floods.

---

## 1. Colour Palette (Figma Variables & Flutter `CareBeaconColors`)

All colours come from Figma collections `Primitives` (`2:7`) and `Color` (`2:8`, `Light` mode `2:1` / `Dark` mode `2:2`). Never invent hex codes outside these tokens.

### 1.1 Neutrals, Surfaces & Brand

| Semantic Token | Figma Variable | Light HEX | Dark HEX | Flutter Token (`CareBeaconColors`) | Purpose |
|---|---|---:|---:|---|---|
| Canvas | `color/bg/canvas` (`neutral/50`) | `#F6F8F7` | `#0B1211` | `CareBeaconColors.canvas` | App / page background |
| Surface | `color/bg/surface` (`neutral/0`) | `#FFFFFF` | `#121C1B` | `CareBeaconColors.surface` | Cards, inputs, navigation bar, PDF sheet |
| Subtle Well | `color/bg/subtle` (`neutral/100`) | `#EEF3F1` | `#192624` | `CareBeaconColors.subtleWell` | Quiet disclaimer wells, sidebar rail, skeletons, disabled fill |
| Border Default | `color/border/default` | `#D6E0DD` *(Flutter)* / `#DCE5E2` *(Figma `neutral/200`)* | `#243633` | `CareBeaconColors.border` | `1px` card hairlines & dividers |
| Border Strong | — | `#B8C7C3` | — | `CareBeaconColors.borderStrong` | Enabled input borders, drag handles |
| Brand Primary | `color/brand/primary` (`teal/600`) | `#0B4F4A` | `#5EC4BA` *(Figma v5+ spec)* | `CareBeaconColors.pine` | Primary CTA, active tab/chip, brand mark |
| Brand Pressed | `teal/700` | `#083A36` | — | `CareBeaconColors.pinePressed` | Pressed primary CTA state |
| Brand Accent | `teal/300` | `#1A6E5C` | — | `CareBeaconColors.pineAccent` | Secondary accents, 30d baseline curve |
| Brand Tint | `color/bg/brand-tint` (`teal/50`) | `#E6F2F0` | `#112F2C` | `CareBeaconColors.pineSoft` | Selected nav pill, AI loading card, profile button bg |
| Primary Ink | `color/text/primary` (`neutral/900`) | `#111C1B` (`16.4:1`) | `#F2F6F5` | `CareBeaconColors.inkPrimary` | Headings, vital numerals, body text |
| Muted Ink | `color/text/secondary` (`neutral/600`) | `#4A5D5A` (`6.8:1`) | `#A9BCB9` | `CareBeaconColors.inkMuted` | Timestamps, units, secondary copy |
| Subtle Ink | — | `#5D706D` | — | `CareBeaconColors.inkSubtle` | Input hints, disabled foregrounds |

### 1.2 Semantic Clinical Risk, Stale & Info Colours

**Strict Rule:** Never communicate clinical risk by colour alone. Always pair colour with an explicit geometric icon (`✓`, `▲`, `ⓘ`, `⏱`, or Material icon) and a clear text label (`Low · Fit`, `Moderate · Unfit`, `High · Emergency`, `Stale · Watch Offline`).

| State / Category | Foreground HEX | Background HEX | Border / Accent HEX | Flutter Tokens | Usage Rule |
|---|---|---|---|---|---|
| **Low Risk (`Fit`)** | `#0F6E56` | `#EBF7F2` | `#A7DFC9` | `lowRisk` / `lowRiskBg` / `lowRiskBorder` | Within 30d normal; allowed HC permissions; normal vitals |
| **Moderate (`Unfit`)** | `#9A4D09` | `#FFF7E6` | `#FCD34D` / Accent `#D97706` | `moderateRisk` / `moderateRiskBg` / `moderateRiskBorder` / `moderateRiskAccent` | Elevated HR / Cuff BP / short sleep / Non-MDA watch warning / HC denied |
| **High (`Emergency`)** | `#B91C1C` | `#FEF2F2` | `#FCA5A5` | `highRisk` / `highRiskBg` / `highRiskBorder` | `SpO2 < 95%`, Red-Flag 999 header band (`#B91C1C`), 3-Ignore escalation, inline error cards |
| **Stale / Watch Offline** | `#3F5162` | `#EFF3F7` | `#CBD5E1` | `stale` / `staleBg` / `staleBorder` | Watch gap `> 6h`, battery `< 10%`, missing/unavailable metric, offline 7-day SQLite queue. **Never triggers clinical 3-Ignore escalation.** |
| **Info / Manual Cuff BP** | `#075985` | `#F0F9FF` | `#7DD3FC` | `info` / `infoBg` / `infoBorder` | Manual arm-cuff BP callouts, "Missing Data Is Not Health Deterioration" notice |

**Signature Surface Pattern (Left Semantic Rail):** On `RiskStatusBanner` and `VitalMetricCard`, keep the card background crisp white (`#FFFFFF`) for maximum legibility and place a `4px`–`4.5px` vertical coloured accent rail on the left edge (`Stack` + `Positioned` in Flutter, never `IntrinsicHeight`) rather than flooding entire vital cards with amber/pink fills.

---

## 2. Typography System

### 2.1 Approved Runtime Fonts (Flutter `CareBeaconTheme` & Figma `v5`–`v11`)

- **Display & Screen Headings:** `Source Serif 4` (SemiBold / `w600`)
- **UI Body & Geriatric Legibility:** `Atkinson Hyperlegible` (`Atkinson Hyperlegible Next` in Figma) with `FontFeature.tabularFigures()` on all vital numbers and countdown timers so digits do not jitter.
- **Clinical IDs & Pairing Codes:** `IBM Plex Mono` (`w600`, `letterSpacing: 1.5`, tabular figures) for 6-digit pairing codes (`849 210`), Clinic Ref IDs, and masked Admin UUIDs (`usr_****92a1`).

*(Historical note: Early Figma text style objects in `getLocalTextStylesAsync` also contain legacy `Public Sans` / `JetBrains Mono` references, whereas the certified v11 design spec and Flutter `CareBeaconTheme` use `Source Serif 4` + `Atkinson Hyperlegible` + `IBM Plex Mono`. Keep new UI aligned to `CareBeaconTheme`.)*

### 2.2 Type Scale & Typography Floor

- **Mobile Typography Floor:** `>= 14px` for all user-facing readable body, caption, and nav labels (`sub14: 0` in v11 Figma audit; only tiny `Manual Cuff` pill tag `11px` or chart axis tick `11px–13px` exceptions exist inside compact widgets, and all primary UI copy uses `14px+`).
- **Display Large (`headlineLarge`):** `28px`, height `1.22`, `w600` (`Source Serif 4`).
- **Screen Title (`headlineMedium`):** `22px`, height `1.28`, `w600` (`Source Serif 4`).
- **Card / Section Title (`titleLarge` / `titleMedium`):** `18px` / `16px`, `w700`.
- **Body (`bodyLarge` / `bodyMedium` / `bodySmall`):** `16px` / `15px` (height `1.45`) / `14px` (height `1.4`).
- **Vital Numerals:** `25px` (standard card), `21px` (BP systolic/diastolic), `30px` (hero/web), `w700` + `tabularFigures`.

---

## 3. Spacing, Layout Grid & Touch Targets

From Figma `Spacing` (`2:9`) and `CareBeaconSpacing`:

- **Spacing Scale:** `xs = 4`, `sm = 8`, `md = 12`, `lg = 16`, `xl = 24`, `xxl = 32`.
- **Touch Target Floor:**
  - **Mobile & Smartwatch:** Minimum **`48dp × 48dp`** (`CareBeaconSpacing.minTouchTarget = 48`), including icon buttons (`Show` password, `? Help`, `← Back`), trend chips, alert action buttons, and watch buttons (`10dp` vertical gap on `272×272` circular watch frames).
  - **Web:** Minimum **`44px`** target height across buttons, header pills (`Link Code`, `Sync Help`), and filter/shortcut triggers.
- **Content Width & Viewports:**
  - Mobile max readable column width: `600px` (`CareBeaconSpacing.maxContentWidth`) centered on wider screens/tablets.
  - Approved Mobile viewports: `412 × 915` (primary) and `390 × 844` (compact; plus overflow-safe at `360 × 800`).
  - Approved Web viewports: `1440 × 900` (Desktop), `1366 × 768` (Laptop), `768 × 900` (Tablet), `390 × 844` (Mobile Web).
  - Smartwatch mirror frame: `272 × 272` circular viewport.

---

## 4. Radii, Borders & Elevation Hierarchy

From Figma `Radius` (`2:10`) and `CareBeaconRadii` (varied intentionally by hierarchy — never make every container look identical):

| Tier | Radius | Border / Elevation |
|---|---:|---|
| Small badge / chart bar | `6px` (`radius/sm`) | `1px` semantic border |
| Buttons & Form Inputs | `10px`–`12px` (`radius/md` = `10`, `CareBeaconButton` = `12`) | `1px` `#B8C7C3` enabled, `2px` `#0B4F4A` focused (`3px` outer focus ring on Web) |
| Metric & Content Cards | `14px` (`radius/lg`) | Flat `0` elevation + `1px` `#D6E0DD` hairline (`0 1px 2px rgba(11,28,27,0.04)` on Web) |
| Modals, Bottom Sheets & Hero PDF Sheet | `18px` (`radius/xl`) | Soft elevation on hero/modals (`0 8px 24px rgba(11,28,27,0.07)` on Web) |
| Status Pills & Chips | `999px` (`radius/full`) | `1px` tinted border + `Icons` + text label |

---

## 5. Iconography & Layout Rules

- **Vector Icons Only:** Use crisp rounded Material vector icons (`Icons.*_rounded` / `*_outlined` in Flutter; Lucide/vector strokes in Web/Figma) — never dot-only status indicators.
- **No "Boxitis":** Use whitespace (`14px`–`18px` vertical rhythm) and tonal `subtleWell` (`#EEF3F1`) rather than nesting heavy outlines inside outlines.
- **Healthcare Voice:** Calm, active, plain-language English (`Log Cuff BP`, `Seeking Help`, `Ignore`, `Check Watch Sync & Permissions`), localized for Malaysia (`999`, `+60`, Malaysia MDA / KKM / SIRIM disclaimer, Asian `< 135/85 mmHg` home cuff reference).
- **Dark Mode Parity Note:** Figma `Color` collection (`2:8`) defines complete `Dark` mode (`2:2`) tokens (`#0B1211` canvas, `#121C1B` surface, `#192624` well, `#5EC4BA` pine, `#4ADEB5` fit, `#FBBF54` unfit, `#F87171` high, `#9BB2C7` stale). Flutter currently implements `CareBeaconTheme.light()` — when adding `CareBeaconTheme.dark()`, map directly from these verified Dark HEX values.
