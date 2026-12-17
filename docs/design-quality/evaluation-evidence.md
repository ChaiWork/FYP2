# CareBeacon Evaluation Evidence (`40 / 40` Static Figma Certification & Phase B Status)

**Primary Audit Report:** [carebeacon_impeccable_critique_report.md](file:///D:/codingProject/FYP2/documents/carebeacon_impeccable_critique_report.md) (`v11 (Final)`)  
**Flutter Verification Reports:** [mobile-test-report.md](file:///D:/codingProject/FYP2/docs/testing/mobile-test-report.md), [flutter-visual-validation.md](file:///D:/codingProject/FYP2/docs/figma/flutter-visual-validation.md)

---

## 1. Honest Scope Statement

- **What achieved `40 / 40`:** The **static Figma UI/UX Design Spec** (`fileKey: szHSJ6sX8xE5ifVZly0AsO`, version **`v11`**) achieved **`40 / 40` on Mobile** and **`40 / 40` on Web** across all 10 Nielsen Usability Heuristics (`v5` `19/21` → `v6` `29/30` → `v7` `30/30` → `v8` `36/37` → `v9` `33/36` → `v10` `37/38.5` → `v11` `40/40`), with deterministic Figma audits showing `sub14: 0`, `smallBtns: []`, `clipped: []`, and `0 P0 · 0 P1 · 0 P2 · 0 P3`.
- **What is verified in Flutter Mobile Phase B:** All 16 mapped Android screens (`D:\codingProject\FYP2\mobile`) compiled into `app-debug.apk`, passed `dart analyze` (`0` issues), passed `11 / 11` widget/validation/responsive/PDF tests (`412×915`, `390×844`, `360×800`), and passed `7 / 7` `412×915` visual golden captures (`mobile/test/goldens/*.png`).
- **What remains Unverified Runtime Work:** Neither a **runtime** `40/40` certification for Android Flutter nor any **Next.js Web** codebase implementation has been executed yet. Runtime gates listed in Section 4 must pass on live Android hardware/emulator and live Next.js before claiming runtime `40 / 40`.

---

## 2. Mobile & Smartwatch `40 / 40` Evidence Summary (Figma `v11` + Flutter Alignment)

| Heuristic | Score | Verified Figma (`v11`) & Code Evidence |
|---|---:|---|
| **H1. Visibility of System Status** | **4/4** | Sync age & battery (`HealthConnectStatusCard`), Day `X/30` calibration bar (`PersonalBaselineCard`), AI streaming progress (`<= 3.5s` `AIResponseLoading`), `X of 7 Days Cached Locally` (`OfflineState`), per-sensor `Allowed`/`Paused`, `15m` pairing countdown, `Alerted` emergency badges (`Emergency999Screen`). |
| **H2. Match Between System & Real World** | **4/4** | Plain English (`top number`/`bottom number`), Malaysian localization (`999`, `+60`, `KKM/SIRIM`, Asian `< 135/85 mmHg`), calm intraday `On pace` steps (`DashboardScreen`), `DateTimeX` (`Today`/`Yesterday`), `NumX.humanizedCount()`, `Not 12-Lead` ECG label. |
| **H3. User Control & Freedom** | **4/4** | `48dp` `← Back` stack (`CareBeaconAppBar`), separate returning Sign In (`SignInScreen`) vs. onboarding, optional `Skip` (`DailyCheckInScreen`), `Stop` AI streaming, `showCareBeaconConfirmDialog` on Ignore/Revoke/Sign Out/Cancel 999, `15-Second Undo` Snackbars, shell exclusion for forms/999. |
| **H4. Consistency & Standards** | **4/4** | `sub14: 0`, `smallBtns (< 48dp): []`, `clipped: []` in Figma `v11`; centralized `CareBeaconColors`/`Theme`/`Radii`; icon+label `HealthStatusBadge` on every risk state; consistent `Alerts` unread badge across tabs. |
| **H5. Error Prevention** | **4/4** | Unchecked dual-consent onboarding gate (`DisclaimersScreen`), doctor-only `SpO2 < 95%` lock (`HealthProfileScreen`), inverted/out-of-range cuff BP block (`ManualBpScreen`), `5-try` lockout (`M1c`), expiring `View-Only` pairing (`M6`), non-clinical stale alerts excluded from `3-Ignore` count, tremor-safe `48dp` / `10dp`-gap watch layout. |
| **H6. Recognition Rather Than Recall** | **4/4** | Value + unit + 30d delta on every `VitalMetricCard`; pre-populated `Read to 999 Operator` script (`Emergency999Screen`); quick prompt chips & `30d + Asian Norms` context (`AiCaregiverScreen`); `48dp` password reveal toggle (`SignInScreen`). |
| **H7. Flexibility & Efficiency** | **4/4** | Direct returning Sign In, 1-tap `Log Cuff BP` & `Daily Check-In` from Home, `AutofillGroup` + proper `textInputAction`, quick chip prompts, 1-tap `Copy Code` & `New Code`, `7/14/30 Days` PDF selector, responsive 2-col/3-col `LayoutBuilder` grid. |
| **H8. Aesthetic & Minimalist Design** | **4/4** | *Quiet Clinical Confidence* palette, `Stack` + `Positioned` `4px–4.5px` left semantic rails avoiding color floods & `IntrinsicHeight` crashes, `190px` chart breathing room, zero overflow at `412×915`, `390×844`, `360×800`. |
| **H9. Error Recognition & Recovery** | **4/4** | Dedicated `ErrorState`, `OfflineState` (`7d` SQLite queue + `Retry Sync Now`), `PermissionDeniedState` (`Restore Access`), `MissingDataCard` (`"not health deterioration"`), `HealthTrendChart` line-break gaps (`null ≠ 0`), failed AI message `Retry Message` + `Call 999`. |
| **H10. Help & Documentation** | **4/4** | Contextual `showCareBeaconHelpSheet` (`M4b`: BP protocol, lung floor unlock, View-Only sharing & non-MDA limits), `48dp` `?` triggers across Dashboard/Trends/BP/Alerts/Profile, persistent `AIDisclaimerBanner` & `SafetyWarningCard`. |

---

## 3. Web Portal `40 / 40` Evidence Summary (Figma `v11`)

- **Scope Verified in Figma:** Caregiver views across 4 viewports (`W0`/`W1`/`W2`/`W3` at `1440×900`, `W1b` at `1366×768`, `W0c` at `768×900`, `W0b` at `390×844`), error/recovery cards (`W0d` Revoked Zero-PHI vs. `W0e` Offline, `W2b` Zero-Match `Clear All Filters`), `W3` single-page Clinic PDF, and Zero-PHI Admin Console (`W4`, `W4b` Verification Failed, `W4c` Zero-PHI shortcuts excluding `G + P` Clinic PDF).
- **Deterministic Figma Audit (`v11`):** `sub14: 0`, `smallBtns (< 44px): []`, `clipped: []`, exact cross-screen numerical parity (`68–80 bpm` band, `5 physiological + 1 watch-offline = 6 alerts`), monochrome B&W print brackets (`[HIGH]`, `[ELEVATED]`, `[SHORT]`, `[NORMAL]`) on `W3`, and `690px` aligned `W4` audit table.

---

## 4. Remaining Unverified Runtime Gates (Must Test Before Claiming Runtime `40/40`)

1. **Flutter Android Runtime:** TalkBack semantics & modal focus trapping; `200%` OS `textScaler` check; full `ThemeData.dark()` screen coverage; live Health Connect permission OAuth & reconnect `<= 30s` sync test on `Pixel_9_Pro_XL` or physical phone; Wear OS haptics & FCM 2-step fallback; live `tel:999` launcher; plus 7 optional `/flutter-improve-design` UX polish plans in `docs/improvements/design/implementation-plans/`.
2. **Next.js Web Portal (Not Built Yet):** Entire React/Next.js Caregiver Dashboard, `@media print` monochrome single-page A4 `W3` printout, live `Tab` / `3px` `:focus-visible` / `Esc` / shortcut suppression in inputs, ARIA `aria-live`, backend RBAC blocking PHI on Admin routes, and `200%` browser zoom reflow from `390px` to `1440px`.
