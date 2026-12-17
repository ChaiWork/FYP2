# CareBeacon Approved Design Baseline

**Status:** Approved Reference Standard (`v11` Static Figma Spec + Flutter Mobile Phase B Build)  
**Authoritative Functional Spec:** [PROJECT_DESIGN_303808.pdf](file:///D:/codingProject/FYP2/documents/PROJECT_DESIGN_303808.pdf) (24 Use Cases: `CB_01_01` – `CB_05_04`)  
**Visual Source of Truth:** Figma `CareBeacon — Prototype (Mobile · Web · Health Connect)` (`fileKey: szHSJ6sX8xE5ifVZly0AsO`)  
**Impeccable Benchmark Report:** [carebeacon_impeccable_critique_report.md](file:///D:/codingProject/FYP2/documents/carebeacon_impeccable_critique_report.md)

---

## 1. Visual Philosophy — "Quiet Clinical Confidence"

CareBeacon is a calm, clinical-grade monitoring companion for Malaysian primary users (including older adults), view-only family caregivers, and zero-PHI system administrators:
- **Porcelain & Pine Palette:** `#F6F8F7` mineral canvas, `#FFFFFF` flat hairline cards (`#D6E0DD`), `#EEF3F1` subtle wells, `#0B4F4A` Botanical Pine primary brand, `#111C1B` high-contrast primary ink (`16.4:1`), `#4A5D5A` muted ink (`6.8:1`).
- **Left Semantic Rails Over Color Floods:** Risk tiers (`Low · Fit` `#0F6E56`, `Moderate · Unfit` `#9A4D09`/`#D97706`, `High · Emergency` `#B91C1C`, `Stale · Watch Offline` `#3F5162`) sit on `4px`–`4.5px` left card rails and explicit `icon + label` pills rather than flooding whole cards with warning fills.
- **Typography:** `Source Serif 4` display/screen headings, `Atkinson Hyperlegible` accessible body and `tabularFigures` vital readings (`>= 14px` UI copy floor), and `IBM Plex Mono` for pairing codes (`849 210`), clinic IDs, and masked admin UUIDs.
- **Intentional Hierarchy:** Varied border radii (`6px` badges -> `10–12px` buttons/inputs -> `14px` cards -> `18px` modals/sheets -> `999px` pills), zero drop-shadow clutter, `>= 48dp` mobile/watch touch targets (`10dp` gap on `272×272` watches), and `>= 44px` web targets.

---

## 2. Certified Figma Frames Used as Baseline (`szHSJ6sX8xE5ifVZly0AsO`)

| Figma Page | Key Baseline Frames | Purpose |
|---|---|---|
| `01 · Tokens & Components` (`2:2`) | `48:107` (`48:115` Color, `48:213` Controls/Nav, `48:275` 4-State Vital Cards, `48:340` Disclaimers/Dialog/Dark Mode, `48:376` System States) | Design variables (`Primitives`, `Color Light/Dark`, `Spacing`, `Radius`) & master component patterns |
| `02 · Mobile (Flutter Primary User)` (`2:3`) | `71:9` (`M1` Sign-In), `71:50` (`M1b` Onboarding), `71:85` (`M2` Profile), `71:161` (`M2b` HC Sync), `71:224` (`M3` Home), `73:2` (`M3b` Check-In), `73:61` (`M4` Trends), `73:167` (`M5a` AI Chat), `73:240` (`M5b` 999), `73:288` (`M6` Alerts/Pairing), `74:2` (`M3c` Day 12 Calibration), `74:99` (`M2c` Denied), `74:157` (`M5c` AI Loading), `74:212` (`M5d` AI Offline), `74:271` (`M3d` `390×844`), `87:3` (`M6b` Modals), `87:24` (`M1c` Auth/BP Validation), `87:50` (`M4b` Help Sheet) | Complete Android Primary User UI (`412×915` & `390×844`) |
| `03 · Web (Caregiver · Clinic PDF · Admin)` (`2:4`) | `62:10` (`W0` `1440×900` Auth/Pairing), `64:2` (`W0c` `768×900` Tablet), `64:123` (`W0b` `390×844` Mobile Web), `62:79` (`W1` Caregiver Overview), `62:317` (`W2` Alerts), `63:2` (`W3` Clinic PDF), `63:187` (`W4` Admin Console), `64:235` (`W1b` `1366×768` Laptop), `75:13` (`W2b`, `W4b`, `W0d`, `W0e`), `80:42` (`W2c`, `W4c`, `Esc` Popovers) | Responsive Caregiver (`VIEW_ONLY`), Clinic Summary PDF (no Doctor Portal), Zero-PHI Admin |
| `04 · Smartwatch Link` (`2:5`) | `53:140` (`53:148` 4-Brand Health Connect bridge & `272×272` Watch Emergency/Stale mirrors) | `48dp` targets, `10dp` gap, `Hold to Ignore` + Step 2 fallback |
| `Page 01`–`Page 09` | Architecture flows (`01–07`), Interactive Clickable Prototype (`08`: 27 frames, 80 links), Low-Fidelity Grayscale Wireframes (`09`: 36 screens + 17 exceptions + 24 UC traceability) | Full requirements traceability & interactive flows |

---

## 3. Approved Mobile Flutter Implementation (`D:\codingProject\FYP2\mobile`)

- **Architecture:** MVVM (`CareBeaconAppViewModel`) + Repository (`CareBeaconRepository`) + Platform Services (`HealthConnectService`, `LocalTelemetryCacheService`, `CareBeaconApiService`, `ClinicPdfService`) + declarative `go_router` (`StatefulShellRoute.indexedStack`).
- **Screen Coverage:** All `16` mapped mobile screens implemented and mapped in [flutter-screen-mapping.md](file:///D:/codingProject/FYP2/docs/figma/flutter-screen-mapping.md).
- **Verified Visual Parity:** `7 / 7` headless `412×915` golden renders (`mobile/test/goldens/*.png`) + `11 / 11` widget/validation/PDF/responsive tests (`412×915`, `390×844`, `360×800`) + `0` `dart analyze` issues.

---

## 4. Protected Clinical & Access-Control Boundaries

Any future UI change must protect these invariants unless explicitly updated in `PROJECT_DESIGN_303808.pdf`:
1. **Six Daily Metrics Only:** Resting HR, SpO2, Manual Arm-Cuff BP, Sleep Duration, Daily Steps, Daily Stress Score. Optional Watch ECG (`CB_02_04`) stays strictly optional and labeled `Not 12-Lead`.
2. **Three Risk Classifications:** `Low (Fit)`, `Moderate (Unfit)`, `High (Emergency)` (`SpO2 < 95%` immediate High Risk unless doctor-authorized lung override); non-clinical `Stale · Watch Offline` (`> 6h` / `< 10%` battery) never counts toward `3-Ignore` escalation.
3. **Structured Health Profile:** Chronic condition dropdown restricted to `None`, `Diabetes Mellitus`, `Hypertension`, `Dyslipidemia`.
4. **Dual Disclaimers:** Malaysia Non-MDA (`KKM/SIRIM`) wearable limitation & Non-Diagnostic AI (`999` emergency escalation) always accessible.
5. **Role Separation:** Primary User owns data & pairing revocation (`15m` 6-digit code); Caregiver is strictly `VIEW_ONLY` (`Seeking Help` / `Ignore` + PDF export); Admin is strictly `Zero-PHI`; **no Doctor Portal** (doctors review the exported Clinic Summary PDF).
