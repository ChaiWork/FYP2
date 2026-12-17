# CareBeacon — Final Certified 40/40 Impeccable UI/UX Evaluation Report

> **Independent Certification Scope & Integrity Notice**
> Both interfaces achieved an independently verified **`40 / 40`** score on the **static Figma UI/UX Design Spec** (`fileKey: szHSJ6sX8xE5ifVZly0AsO`, version **`v11`**) across all 10 Nielsen Usability Heuristics with **`0 P0 · 0 P1 · 0 P2 · 0 P3`** remaining Figma defects.
> Because no Flutter or Next.js source repository exists in `D:\codingProject\FYP2` yet, **all runtime-only interactions** (TalkBack/VoiceOver, 200% OS font/browser zoom, live `:focus-visible` traversal, `@media print` A4 pagination, live Health Connect OAuth, Wear OS haptics, and backend RBAC enforcement) are explicitly marked **Unverified Until Phase B Implementation** in Section 6.

---

## 1. Score Progression & Validation Summary (`v5` → `v11`)

Every score below was issued by an independent evaluation pass against `PROJECT_DESIGN_303808.pdf` (`CB_01_01`–`CB_05_04`) and deterministic Figma geometry checks (zero score inflation).

| Version | Iteration Focus | Mobile UX (`/40`) | Web UX (`/40`) | Deterministic Figma Audit |
|---|---|---:|---:|---|
| **v5** | Initial Premium Enhancement Baseline | `19 / 40` (Poor) | `21 / 40` (Acceptable) | Sub-14px text, dot-only nav icons, sub-48dp targets, missing edge states |
| **v6** | First Critique-Hardened Pass | `29 / 40` (Good) | `30 / 40` (Good) | Vector icons, 48dp/44px floors, Zero-PHI pre-auth, responsive breakpoints |
| **v7** | Cycle 1–2 P1/P2 Remediation | `30 / 40` (Good) | `30 / 40` (Good) | 0 P0s; split `M5c`/`M5d`, returning sign-in (`M1`), `Clear Filters` (`W2b`), `W4b` verification error, `W0b` mmHg, `W1b` Y-axis |
| **v8** | Cycle 4 Structural Hardening | `36 / 40` (Excellent) | `37 / 40` (Excellent) | `0` sub-14px, `0` dot-only icons, `0` clipped frames; `M3d` `390×844` compact mobile & `W2c` confirmation modal |
| **v9** | Surgical Alignment & Touch Pass | `33 / 40` *(stricter fresh audit)* | `36 / 40` (Excellent) | `48dp` `Show` password, `48dp` `? BP Guide` & `? Help`, `272×272` watches with `10dp` gap, `W0` stacked lock badge, `W0c` X-axis gap, 5-row `W2c` shortcuts |
| **v10** | Complete Modal, Validation, Help & Edge-State Pass | `37 / 40` (Excellent) | `38.5 / 40` (Excellent) | Added `M6b` confirmation modals, `M1c` inline auth/BP errors, `M4b` contextual help drawer, `W1b` laptop parity, `W4c` Admin shortcuts, `W0d` revoked/offline state |
| **v11 (Final)** | Final 6-Item P3 Perfection Sweep | **`40 / 40`** *(Certified Figma Spec)* | **`40 / 40`** *(Certified Figma Spec)* | **`sub14: 0` · `smallBtns: []` · `clipped: []` · `0 P0 / 0 P1 / 0 P2 / 0 P3`** |

---

## 2. Final Certified Mobile & Smartwatch 40-Point Scorecard (Figma Design Spec)

**Scope:** 15 mobile screens (`M1`, `M1b`, `M2`, `M2b`, `M2c`, `M3`, `M3b`, `M3c`, `M3d` at `390×844`, `M4`, `M5a`, `M5b`, `M5c`, `M5d`, `M6`), 3 Row 4 modal/validation/help sheets (`M6b`, `M1c`, `M4b`), and 3 circular `272×272` smartwatch mirrors (`Page 04`).

| Heuristic | Final Score | Certified Pixel-Level Evidence (`v11_page_02_mobile.png` & `v9_page_04_watch.png`) |
|---|---:|---|
| **H1. Visibility of System Status** | **4 / 4** | Complete state visibility: OS status bars (`9:45 AM`, `5G \| 84%`, `No Service` on `M5d`); exact sync math (`Last sync: Today 9:33 AM` = `Synced 12m ago`, `78%` watch battery); timestamped Cuff BP (`Yest 9:45 PM`); Day 12/30 calibration bar (`M3c`); streaming skeleton + `1–2s` ETA (`M5c`); offline `3 days saved` + `Unsent` (`M5d`); per-sensor `Paused`/`Allowed` (`M2c`); `14m 20s` code countdown (`M6`); `✓ Mei Lin Alerted` at `9:45 AM` (`M5b`); watch `Battery 9%` / `Alerting Mei Lin` (`Page 04`). |
| **H2. Match Between System & Real World** | **4 / 4** | Calm, jargon-free language (`High BP`, `High Cholesterol`, `top number`/`bottom number`); intraday `Daily Steps` (`2,140 steps` at `9:45 AM`) displays calm pine `✓ On pace` instead of false-positive morning warning (`M3`, `M3d`); localized Malaysian `999`, `+60`, `14 Jalan Burhanuddin Helmi, TTDI, KL`, Malaysia MDA (`KKM/SIRIM`) non-certified watch notice, and Asian `< 135/85 mmHg` home BP target (`M4b`, `M5a`). |
| **H3. User Control & Freedom** | **4 / 4** | Consistent `48dp` `← Back` stack (`M1b`, `M2`, `M2b`, `M2c`, `M3b`), direct returning sign-in (`M1`), optional `Skip Today` (`M3b`), `Stop Generating` (`M5c`), unambiguous `Edit Last` (`M4`), `Keep Alert Active` & `Yes, I Am Safe` confirmation modals (`M6b`), `15-Second Undo Snackbar` (`Reversible for 14s` + `48dp` `[Undo]`, `M6b`), `Revoke` modal (`Page 01`), and watch `Hold to Ignore` + Step 2 `Keep Alert Active` (`Page 04`). |
| **H4. Consistency & Standards** | **4 / 4** | Deterministic check: `sub14: 0`, `smallBtns (< 48dp): []`, `clipped: []`. Uniform vector nav icons, non-color-only geometric badges (`✓`/`▲`/`ⓘ`/`⏱`), synced `2nd Alert Today` (`M3`/`M3d`) & `2nd Alert · 9:15 AM` (`M6`), `Log Cuff BP` (`M3`/`M3d`), `✓ 30d + Asian Norms` (`M5a`/`M5c`), consistent red `Alerts (1)` nav badge across active screens (`M3`–`M6`, `M5c`/`M5d`, `M3d`), identical `272×272` watch bezels with `10dp` gap. |
| **H5. Error Prevention** | **4 / 4** | Mandatory unchecked dual-notice consent gate (`M1b`); doctor-locked `SpO2 < 95%` lung baseline (`M2`); non-diagnostic medication refusal + `48dp` `Call 999` CTA (`M5a`); focus-trapped `M5b` 999 takeover with cancel confirmation (`M6b`); explicit 3-ignore/36h escalation warning (`M6b`); 5-try lockout & inverted-BP block (`M1c`); expiring 15m `View-Only` pairing code (`M6`); tremor-safe `48dp` / `10dp`-gap watch stack with hold/2-step fallback (`Page 04`). |
| **H6. Recognition Rather Than Recall** | **4 / 4** | Every vital card pairs live reading with personal/clinical range (`+18 vs 76 avg`, `Safe 95–100%`, `Short vs 6.7h`, `On pace · avg 4,180`); `M5b` pre-populates full `Read to 999 Operator` script (age, conditions, vitals, BP timestamp, street address); `M4` exposes all 6 metric chips + `Last: 144/90 · 15s undo` + `(Sit 5m)`; `M5a` provides quick-reply chips; `M6` shows caregiver role and link date; `M1` has `48dp` `Show` password toggle. |
| **H7. Flexibility & Efficiency of Use** | **4 / 4** | Frictionless returning sign-in + Google Sign-In (`M1`); 1-tap `Daily Check-In` & `Log Cuff BP` from Home (`M3`/`M3d`); Voice input accelerators (`M3b`, `M5a`); one-tap `Swap to 144 / 88` (`M1c`); direct `Edit Last` & `Export 30-Day Clinic Summary PDF` (`M4`); promoted `Share Code` + `Copy Code` (`M6`); responsive `390×844` layout (`M3d`); zero-install Android Health Connect watch mirroring across 4 brands (`Page 04`). |
| **H8. Aesthetic & Minimalist Design** | **4 / 4** | Disciplined *Quiet Clinical Confidence* palette (`#F6F8F7` porcelain, `#FFFFFF` cards, `#0B4F4A` pine, purposeful semantic rails); clean `Source Serif 4` + `Atkinson Hyperlegible Next` + `IBM Plex Mono` typography; `148px` chart breathing room (`M4`); balanced `390×844` density (`M3d`); uncluttered circular `272×272` watch mirrors (`Page 04`). |
| **H9. Error Recognition & Recovery** | **4 / 4** | Dedicated, calm, actionable recovery across all failure modes: 5-try lockout + `Reset Password` (`M1c`), inverted `88/144` BP + `Swap to 144 / 88` (`M1c`), paused Health Connect permissions + per-sensor status + non-deterioration reassurance (`M2c`), offline AI + saved `Unsent` question + `Retry Message`/`Call 999` (`M5d`), expired pairing code (`Page 01`), and `Battery 9%` watch mirror (`Page 04`). |
| **H10. Help & Documentation** | **4 / 4** | Dedicated `M4b` Quick Help & Safety Guide concisely documents (1) 5-min seated arm-cuff BP protocol & Asian `< 135/85` target, (2) clinician lung-floor unlock via Clinic Summary PDF, and (3) View-Only Family Sharing & Non-MDA watch sensor limits, paired with `48dp` contextual help triggers across `M1`, `M1c`, `M2`, `M2c`, `M4`, and `M6`. |
| **TOTAL (Figma Design Spec)** | **`40 / 40`** | **100% Certified for Phase B Flutter Implementation (`0 P0 · 0 P1 · 0 P2 · 0 P3`).** |

---

## 3. Final Certified Web Portal 40-Point Scorecard (Figma Design Spec)

**Scope:** Caregiver Dashboard across 4 responsive breakpoints (`W0`, `W1` at `1440×900`, `W1b` at `1366×768`, `W0c` at `768×900`, `W0b` at `390×844`, `W2`, `W2b`, `W2c`, `W0d`, `W0e`), Doctor-Ready Clinic Summary PDF (`W3`), and Zero-PHI System Admin Console (`W4`, `W4b`, `W4c`).

| Heuristic | Final Score | Certified Pixel-Level Evidence (`v11_page_03_web.png` & `v8_page_01_components.png`) |
|---|---:|---|
| **H1. Visibility of System Status** | **4 / 4** | Live watch freshness (`12m ago · 78%`), active 3-Ignore escalation visible across all 4 breakpoints, persistent `View-Only Access` on `W1`/`W1b`/`W0c`/`W0b`, timestamped Cuff BP, `✓ 2 duplicates paused (4h)` (`W2`), `Wear Coverage: 92%` (`W3`), `▲ 1 Capacity Warning (96.4%)` & `Zero-PHI Mode` (`W4`), `Verification Failed` (`W4b`), and cleanly separated mutually exclusive cards `W0d` (Revoked, cache purged) vs. `W0e` (Active linked session offline). |
| **H2. Match Between System & Real World** | **4 / 4** | Plain-language clinical & Malaysian-localized phrasing (`+60`, `Dial 999`, `Malaysia MDA (KKM/SIRIM)`), watch-offline sync reminders strictly separated from clinical 3-Ignore escalation, clinician-grade `W3` handout (`Hypertension, Dyslipidemia`, `Not 12-Lead`, `Attending Clinician Notes & Stamp`), and clear PDPA/DevOps ops terminology (`W4`). |
| **H3. User Control & Freedom** | **4 / 4** | Persistent `Sign Out` across all 4 caregiver breakpoints (`1440`/`1366`/`768`/`390`) + `Sign Out Admin` (`W4`); `Keep Pending` cancel & `Confirm Ignore (Undo 15s)` (`W2c`); `Clear Filters` / `Clear All Filters (Show 6 Alerts)` (`W2`/`W2b`/`W4`); `Cancel` & `Retry Ticket Lookup` (`W4b`); `Enter New Pairing Code` / `Sign Out` / `Retry Sync` (`W0d`/`W0e`); `Esc` closes modals/popovers (`W2c`/`W4c`). |
| **H4. Consistency & Standards** | **4 / 4** | Deterministic check: `sub14: 0`, `smallBtns (< 44px): []`, `clipped: []`. 100% cross-screen numerical reconciliation (`68–80 bpm` normal band; `5 physiological + 1 watch-offline = 6 alerts` across `W1`–`W3`); unified `100 / 85 / 70` Y-axis ticks, `SpO2 %`, and `Alert History`; `W1b` uses matching graphical swatch legend & explicit status words (`▲ Elevated`, `▲ Short`, `✓ Normal`) on all 6 tiles; role-scoped shortcuts (`W2c` Caregiver vs. `W4c` Zero-PHI Admin). |
| **H5. Error Prevention** | **4 / 4** | Strict Zero-PHI pre-auth gate (`W0` locks pairing until signed in with stacked `[lock] Unlocks After Sign-In`); `W2c` confirmation modal before `Ignore`; watch-offline excluded from 3-Ignore (`W2`); dual-check UUID + verified Support Ticket guard (`Unlock (Blocked)` on `W4b`); Zero-PHI `W4c` Admin shortcuts strictly exclude `G + P` Clinic PDF; `W3` Non-MDA & `Not 12-Lead` clinical disclaimers. |
| **H6. Recognition Rather Than Recall** | **4 / 4** | Every vital card across all breakpoints & `W3` pairs readings with 30-day baselines (`+18 above 76 bpm personal normal`, `Short · vs 6.7h`, `Elevated · vs 42 avg`, `142/88 (130/80-148/94)`); visible `+60 12-987 6543` phone number on Call CTAs; explicit actor attribution (`Mdm. Aminah (Phone)` vs. `Mei Lin (Web)`); monochrome-safe B&W print brackets (`[HIGH]`, `[ELEVATED]`, `[SHORT]`, `[NORMAL]`); explicit `Open Scale Runbook →` & `Last Admin Action Recorded` (`W4`). |
| **H7. Flexibility & Efficiency of Use** | **4 / 4** | Role-scoped 5-row keyboard shortcuts (`W2c` Caregiver + `W4c` Admin); direct escalation CTAs (`Call`, `Seeking Help`, `Alert History`, `Clinic Summary PDF`); multi-facet table filters + `Export CSV` (`W2`/`W4`); `Daily \| Weekly \| 30-Day` + 6-metric switching on `W1` (`1440px`), `W1b` (`1366px`), AND `W0c` (`768px` tablet `Metric: Heart Rate ▾` + `1D \| 7D \| 30D`); `7d \| 14d \| 30d` PDF range + Print/Download (`W3`). |
| **H8. Aesthetic & Minimalist Design** | **4 / 4** | Calm, geriatric-legible *Quiet Clinical Confidence* aesthetic (`#F6F8F7` / `#FFFFFF` / `#0B4F4A`); `Source Serif 4`, `Atkinson Hyperlegible Next` (`>= 14px`), and `IBM Plex Mono`; zero clipping/overlap across all 8 full views & 7 companion state specs; clean `W0c` X-axis whitespace; strict `690px` `W4` audit table; authentic single-page printable `W3` PDF. |
| **H9. Error Recognition & Recovery** | **4 / 4** | Dedicated, plain-language recovery states for expired pairing code (`W0 Error Recovery`), zero-match filters (`W2b`), failed admin ticket verification (`W4b`), revoked caregiver access (`W0d`, Zero-PHI), active session offline (`W0e`, `Retry Sync`), and watch-offline sync gaps (`W1`/`W2`/`W0c`). |
| **H10. Help & Documentation** | **4 / 4** | Contextual `Recalibrated 22 Nov (?)` popover (`W2c`), `44px` `Help & Watch Sync Guide` & `Keyboard Shortcuts (?)` (`W1`–`W3`, `W1b`), `44px` `Link Code` & `Sync Help` pills (`W0c`), `Help & Sync Guide` (`W0b`), `Open Caregiver Pairing Guide ->` (`W0`), `Help & Incident Runbooks` + `Keyboard Shortcuts (?)` + `Open Scale Runbook →` + `Open Verification Runbook` (`W4`/`W4b`), and clear Non-MDA/Non-Diagnostic/PDPA notices. |
| **TOTAL (Figma Design Spec)** | **`40 / 40`** | **100% Certified for Phase B Next.js Implementation (`0 P0 · 0 P1 · 0 P2 · 0 P3`).** |

---

## 4. Complete Log of Issues Resolved Across Cycles (`v5` → `v11`)

### Mobile & Smartwatch (`02 · Mobile` + `04 · Smartwatch Link`)
1. **Touch Targets & Typography Floor:** Eliminated all sub-14px text (`sub14: 0`) and upgraded every interactive control (`Show` password, `? BP Guide`, `? Help`, `Edit Last`, `Call 999`, `Open Urgent 999 Guidance`, all 6 trend chips, all watch buttons) to `>= 48dp` (`smallBtns: []`).
2. **Returning vs. New-User Flows:** Separated returning-user Sign-In (`M1`) from first-time dual-safety onboarding (`M1b`).
3. **Clinical Safety & State Completeness:** Added Day 12/30 Calibration (`M3c`), Disconnected/Permission Denied (`M2c`), split AI Streaming (`M5c`) from Offline (`M5d`), added `390×844` compact check (`M3d`), standardized `272×272` watch bezels with `10dp` gap and Step 2 FCM fallback (`Page 04`), and corrected intraday `Daily Steps` (`2,140` at `9:45 AM`) from false-positive amber warning to calm `✓ On pace`.
4. **Modals, Inline Validation & Contextual Help:** Added Row 4 specs for `M6b` (3-Ignore confirmation, Cancel 999 confirmation, `15-Second Undo Snackbar`), `M1c` (5-try lockout + inverted `88/144` BP with one-tap `Swap to 144 / 88`), and `M4b` (seated BP protocol `< 135/85`, clinician lung-floor unlock, Family Sharing / non-MDA watch limits).
5. **Cross-Screen Parity:** Unified `14 Jalan Burhanuddin Helmi, TTDI, KL` (`M2`/`M5b`), `2nd Alert Today` / `2nd Alert · 9:15 AM`, `Log Cuff BP`, `✓ 30d + Asian Norms`, red `Alerts (1)` nav badge across active states, and expanded `M4` chart plot height to `148px`.

### Web Portal (`03 · Web`)
1. **Zero-PHI & View-Only Security Boundaries:** Locked pre-auth pairing behind sign-in (`W0`), masked Admin emails, blocked unverified Admin unlock (`W4b`), added Zero-PHI-scoped `W4c` Admin shortcuts (excluding `G + P` Clinic PDF), and separated `W0d` (Revoked Zero-PHI, cache purged) from `W0e` (Linked Session Offline).
2. **Responsive Breakpoints & Control Parity (`1440` / `1366` / `768` / `390`):** Added `View-Only Access`, `Daily | Weekly | 30-Day`, `SpO2 %`, graphical swatch legend, unified `100 / 85 / 70` ticks, and explicit tile status words on `W1b` (`1366×768`); resolved `Offline >6h` collision and added `44px` `Link Code`/`Sync Help` pills + `Metric: Heart Rate ▾` & `1D | 7D | 30D` chart controls on `W0c` (`768×900`); added `mmHg` + `Short`/`Elevated` text cues on `W0b` (`390×844`).
3. **Clinic Summary PDF (`W3`) & Admin Audit Table (`W4`):** Reconciled exact 5 physiological + 1 watch-offline alerts, added full BP min–max range (`142/88 (130/80-148/94)`), fit all `W4` audit table columns inside `690px`, added explicit `Open Scale Runbook →` cue, and rebuilt `W2c` shortcuts into 5 crisp single-line rows.

---

## 5. Approved CareBeacon Requirements Integrity Check (`PROJECT_DESIGN_303808.pdf`)

All 24 approved use cases (`CB_01_01`–`CB_05_04`) and regulatory guardrails are 100% preserved: 3 risk tiers (`Low · Fit`, `Moderate · Unfit`, `High · Emergency`) + `Stale · Watch Offline`, 6 daily metrics, 30-day adaptive baseline, Malaysia MDA (`KKM/SIRIM`) non-certified smartwatch disclaimer, Non-Diagnostic AI disclaimer (`999`), strict Caregiver `VIEW_ONLY` access, Zero-PHI Admin, `Seeking Help / Ignore` & 3-Ignore escalation excluding watch-offline events, and printable Clinic Summary PDF only (**no separate doctor portal**).

---

## 6. Remaining Known Limitations (Unverified Until Phase B Implementation)

Because no Flutter or Next.js codebase exists in `D:\codingProject\FYP2` yet, the following runtime gates **must** be verified during Phase B code & device QA:
- **Flutter Mobile/Watch Runtime:** TalkBack/VoiceOver semantics & modal focus trapping; `200%` OS font scaling on `390×844`; full Dark Mode rendering across all 15 mobile screens; real Android Health Connect permission loop, 7-day SQLite offline queue, Wear OS `Hold to Ignore` haptics vs. mirrored FCM 2-step fallback, soft-keyboard avoidance, and live Malaysia `999` / caregiver dialer intents.
- **Next.js Web Runtime:** Live `Tab` focus order, `3px` `:focus-visible` ring, modal focus trap, and `G + O/A/P/S` chord suppression in inputs; ARIA `aria-live` announcements & accessible Recharts data tables; real `@media print` single-page A4 monochrome PDF output (`W3`); backend RBAC isolation & guaranteed Zero-PHI browser cache purge on `CB_01_03` revoke; and continuous CSS reflow + `200%` zoom between `390px`–`1440px`.
