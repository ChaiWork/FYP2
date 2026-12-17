# CareBeacon — Complete Project Design Verification & Figma User Flow Report

**Project:** CareBeacon — Prototype (Mobile · Web · Health Connect)  
**Authoritative Spec:** `D:\codingProject\FYP2\PROJECT_DESIGN_303808.pdf` (39 pages, STZK3993 Academic Project 1)  
**Figma File:** `szHSJ6sX8xE5ifVZly0AsO` — *CareBeacon — Prototype (Mobile · Web · Health Connect)*  
**Historical UI/UX Baseline:** `D:\codingProject\FYP2\carebeacon_impeccable_critique_report.md`

---

## Executive Summary

1. **Full 39-Page PDF Audit Completed:** Verified all 24 Use Cases (`CB_01_01`–`CB_05_04`, Tables 1, 3, 4), all 9 Non-Functional Requirements (`NFR 1.1`–`NFR 5.1`, Table 2), Figures 1–11 (Use Case, Sequence, and Class Diagrams), and Table 5 (11 Core System Classes).
2. **Existing Figma File Preserved & Corrected:** All 6 existing pages (`00`–`05`) were preserved intact. Three verified spec discrepancies discovered during the audit were fixed directly in the existing screens:
   - `W4_System_Admin_Console` (`63:249`): Fixed AI First Token SLA label from `Target < 1.5 s` to `Target < 3.5 s` to match **NFR 1.2**.
   - `M2_Health_Profile` (`71:115`, `78:12`, `78:16`, `78:19`): Aligned chronic condition selector labels to the exact approved clinical dropdown values (`None`, `Diabetes Mellitus`, `Hypertension`, `Dyslipidemia`) per **CB_01_02**.
   - `M2b_Wearable_Sync` (`71:213`): Separated mandatory Stress Score from optional hardware-dependent ECG (`Not 12-Lead`) per **CB_02_04** (Priority O).
3. **PDF Document Inconsistency Recorded (Part 11):** Section 3.0 (Page 6) states *"An initial interface prototype is also included at the end of this section."* Inspection of all 39 pages confirms Pages 36–39 contain only Table 5 (Core System Classes Summary) and Student/Supervisor/Lecturer approval forms — **no screen-level UI prototype is present in the PDF**.
4. **8-Page Figma Flow Architecture & Interactive Clickable Prototype Built:**
   - Added **Pages 01–07** (Requirements & Traceability, Android Primary User Flow, Web Caregiver Flow, Web Administrator Flow, Android Health Connect Integration Flow, End-to-End 6-Layer System Flow with 9 Decision Gates, and Error/Empty/Exception States).
   - Built **Page 08 — Final Clickable Prototype** containing **27 top-level interactive frames**, **80 wired `ON_CLICK → NAVIGATE` prototype reactions**, **4 Figma Prototype Flow Starting Points**, **27/27 reachable screens**, and **0 dead-end screens** (verified deterministically via BFS graph audit).

---

## A. Requirements Verification Report

### A.1 Functional Requirements — All 24 Use Cases (`CB_01_01` – `CB_05_04`)

| Req / UC ID | Prio | PDF Ref | Expected Behaviour | Existing Figma Page / Frame | Initial Audit → Final Status | Evidence & Applied Corrections |
|---|---|---|---|---|---|---|
| **CB_01_01** | M | Table 1 (1.1), Table 4 p.20 | Register & authenticate Primary User, Caregiver, Admin (bcrypt + JWT) | `02·Mobile` (`M1`, `M1b`, `M1c`), `03·Web` (`W0`) | `PARTIAL` → **PASS** | Existing `M1`/`W0` lacked dedicated Register, Splash, and Admin Login screens. Added `A1`, `A2`, `AD1` on Page 08 and wired full auth flows. |
| **CB_01_02** | M | Table 1 (1.2), Table 4 p.20 | Structured health profile dropdown (`None`, `Diabetes Mellitus`, `Hypertension`, `Dyslipidemia`), age, sex, emergency contact | `02·Mobile` (`M2_Health_Profile`) | `CONTRADICTS SPEC` → **PASS** | `M2` previously used informal labels (`High BP`, `High Cholesterol`, `Diabetes`). Updated `M2` (`71:87`) & `A5` to exact approved dropdown terms. |
| **CB_01_03** | M | Table 1 (1.3), Table 4 p.21 | Invite, link (expiring pairing code), and revoke strictly `VIEW_ONLY` caregiver access | `02·Mobile` (`M6`), `03·Web` (`W0`, `W0d`) | **PASS** | 6-digit expiring code (`849 210`, 15m TTL), View-Only badges, instant Zero-PHI cache purge on revoke (`W0d`/`C6`). Added `C2` dedicated pairing & expired-code state. |
| **CB_01_04** | D | Table 1 (7.3), Table 4 p.21 | Admin monitors uptime, Postgres/pgvector, account support, audit logs with Zero PHI | `03·Web` (`W4`, `W4b`) | **PASS** | Verified Zero-PHI Ops Console, masked UUID recovery, unverified ticket block (`W4b`/`AD3`). Added dedicated Admin Login (`AD1`) & Page 04 flow. |
| **CB_02_01** | M | Table 1 (2.1), Table 4 p.22 | Sync 5 smartwatch metrics via Android Health Connect + manual home-cuff BP entry | `02·Mobile` (`M2b`, `M4`, `M1c`) | **PASS** | Verified Health Connect 5 metrics + manual cuff BP (`mmHg`) + bounds validation (`M1c`). Added dedicated `A8` Manual BP Entry & History screen + Page 05 HC flow. |
| **CB_02_02** | M | Table 1 (2.2), Table 4 p.22 | Filter motion/low-battery artifacts across brands; alert both user & caregiver on stale data | `02·Mobile` (`M2b`, `M2c`), `03·Web` (`W1`, `W2`) | **PASS** | Non-clinical Watch-Offline (`> 6h` / `< 10%` battery) separated from clinical alerts. Added explicit `HC4` Missing Data screen (*"not health deterioration"*). |
| **CB_02_03** | M | Table 1 (2.3), Table 4 p.23 | Rolling 30-day adaptive personal baseline + post-illness recalibration | `02·Mobile` (`M3c`, `M4`), `03·Web` (`W1`, `W2c`) | **PASS** | Day 12 of 30 calibration (`M3c`), 30d baseline bands (`M4`/`W1`), and post-illness recalibration (`22 Nov`) documented across Pages 02, 03, 06. |
| **CB_02_04** | O | Table 1 (2.4), Table 4 p.23 | Optional hardware-dependent smartwatch ECG rhythm ingestion (not 12-lead) | `02·Mobile` (`M2b`), `03·Web` (`W3`) | `PARTIAL` → **OPTIONAL / FUTURE** | Updated `M2b` (`71:213`) to explicitly label Optional ECG as `Not 12-Lead` and isolated it as a non-mandatory hardware-dependent branch on Page 05. |
| **CB_03_01** | M | Table 1 (3.1), Table 4 p.24 | Display 6 daily metrics (HR, SpO₂, Manual BP, Steps, Stress, Sleep) + risk tier + dual disclaimers | `02·Mobile` (`M3`, `M3d`) | **PASS** | All 6 metrics, units, timestamps, risk badge, rationale, sync status, and both disclaimers verified on `M3`/`A7` & compact `390×844` (`M3d`). |
| **CB_03_02** | M | Table 1 (3.2), Table 4 p.24 | Daily, weekly, and monthly trend charts vs. 30-day personal baseline | `02·Mobile` (`M4`), `03·Web` (`W1`, `W1b`) | **PASS** | Daily/Weekly/30-Day toggles + 6 metric chips + 30d baseline band (`68–80 bpm`, avg `76`, peak `94 bpm`) consistent across Mobile and Web. |
| **CB_03_03** | M | Table 1 (3.3), Table 4 p.25 | Mandatory Non-MDA (KKM/SIRIM) smartwatch hardware & skew limitation disclaimer | `02·Mobile` (`M1b`, `M2b`, `M3`), `03·Web` (`W0`, `W3`) | **PASS** | Explicit Malaysia MDA (KKM/SIRIM) non-certified watch warning + skew factors present and wired as mandatory onboarding gate (`A4`). |
| **CB_03_04** | M | Table 1 (4.1), Table 4 p.26 | Multi-indicator anomaly detection using baseline, clinical ranges, duration & daily alert frequency | `02·Mobile` (`M3`, `M6`), `03·Web` (`W1`, `W2`) | **PASS** | Duration (`14h`/`36h`), daily alert count (`2nd Alert Today`), and clinical ranges (`HR 60–90`, `SpO₂ 95–100%`, `Sleep 6–9h`) surfaced clearly + mapped in Page 06. |
| **CB_03_05** | M | Table 1 (4.2), Table 4 p.26 | Classify into `Low (Fit)`, `Moderate (Unfit)`, `High (Emergency)`; immediate High Risk on `SpO₂ < 95%` | `02·Mobile` (`M3`, `M3c`, `M5b`), `03·Web` (`W1`, `W2`) | **PASS** | Exact 3 risk tiers with non-color-only icon+label pills; `SpO₂ < 95%` immediate High Risk floor enforced (locked doctor-only lung baseline override on `M2`). |
| **CB_03_06** | M | Table 1 (4.3), Table 4 p.27 | Plain-language explanation of triggered risk level (metrics, duration, delta vs. normal) | `02·Mobile` (`M3`, `M6`), `03·Web` (`W1`, `W2`) | **PASS** | Jargon-free English explanation citing exact metrics, baseline delta, and sleep/duration context consistent across Android & Web. |
| **CB_03_07** | D | Table 1 (7.1), Table 4 p.27 | Optional daily mood & symptoms check-in (skip allowed; red-flag screening) | `02·Mobile` (`M3b`) | **PASS** | Optional mood tags, free-text input, `Skip` wired to `A7`, and full `48dp` urgent red-flag 999 branch wired to `A12`. |
| **CB_03_08** | O | Table 1 (7.2), Table 4 p.27 | Export concise clinic-ready PDF summary (7/14/30d) for doctors (no doctor portal) | `02·Mobile` (`M4`), `03·Web` (`W3`) | `PARTIAL` → **PASS** | `W3` had full A4 preview; added explicit `7 / 14 / 30 Days` selector & mobile export screen (`A14`) wired from `A10`. |
| **CB_03_09** | M | Table 1 (3.4), Table 4 p.25 | Persistent ChatGPT-style non-diagnostic AI usage disclaimer | `02·Mobile` (`M1b`, `M3`, `M5a`), `03·Web` (`W0`, `W1`) | **PASS** | Persistent awareness-only disclaimer present on onboarding (`A4`), dashboard (`A7`), AI chat (`A11`), and web portal (`C1`/`C3`). |
| **CB_04_01** | M | Table 1 (5.1), Table 4 p.28 | English AI Virtual Caregiver grounded in 30d pgvector history & Asian body-build norms | `02·Mobile` (`M5a`, `M5c`, `M5d`) | **PASS** | `30d + Asian Norms` context badge, streaming loading (`M5c`), offline retry (`M5d`), and wellness guidance verified. |
| **CB_04_02** | M | Table 1 (5.2), Table 4 p.28 | Strict clinical safety guardrails (no diagnosis, prescriptions, or dosage adjustments) | `02·Mobile` (`M5a`), Page 02, Page 06 | **PASS** | Guardrail boundaries enforced in UI copy and explicitly architected in Page 02 & Page 06 pipeline. |
| **CB_04_03** | M | Table 1 (5.3), Table 4 p.29 | Red-flag emergency escalation (chest pain, SOB, dizziness, `SpO₂ < 95%`) -> 999 / Clinic + Caregiver alert | `02·Mobile` (`M3b`, `M5a`, `M5b`, `M6b`) | **PASS** | Pauses normal AI chat; `48dp` Call 999 + Call Mei Lin + Read-to-Operator card + Safe Cancel guard (`M6b`). |
| **CB_05_01** | M | Table 1 (6.1), Table 4 p.29 | Real-time FCM push alerts to Primary User & linked Caregivers (mobile & web) | `02·Mobile` (`M6`), `03·Web` (`W1`, `W2`), `04·Watch` | **PASS** | End-to-end FCM dispatch represented across Mobile, Watch Mirror (`48dp` buttons), Caregiver Web, and Page 06. |
| **CB_05_02** | D | Table 1 (6.2), Table 4 p.30 | Prioritize by risk tier, anomaly duration, daily alert frequency & cooldown to prevent fatigue | `02·Mobile` (`M6`), `03·Web` (`W2`), Page 06 | **PASS** | 4-hour repeat-alert cooldown & sustained-anomaly escalation represented in UI copy and Page 06 decision logic. |
| **CB_05_03** | M | Table 1 (6.3), Table 4 p.30 | Strictly view-only Caregiver Web Dashboard across Desktop, Laptop, Tablet & Mobile Web | `03·Web` (`W1`, `W1b`, `W0c`, `W0b`) | **PASS** | Zero edit controls on primary user vitals or settings; all 6 metrics & escalation visible across `1440`, `1366`, `768`, and `390`. |
| **CB_05_04** | D | Table 1 (6.4), Table 4 p.30 | Two-option alert response (`Seeking Help` / `Ignore`) + repeated-ignore clinic intervention warning | `02·Mobile` (`M6`, `M6b`), `03·Web` (`W1`, `W2`, `W2c`) | **PASS** | Actor/timestamp attribution, confirm-ignore modal with `15s` undo, and 3-Ignore clinic escalation banner verified on Mobile & Web. |

---

### A.2 Non-Functional Requirements Audit (`NFR 1.1` – `NFR 5.1`)

| NFR ID | Prio | PDF Spec (Table 2, pp.10–11) | Audit Status | Evidence & Phase B Technical Verification Required |
|---|---|---|---|---|
| **NFR 1.1** | M | Standard metric/baseline/dashboard API `<= 2.0s` | **NOT VERIFIABLE IN FIGMA** | Displayed on `W4` (`410 ms vs < 2.0 s`); requires Phase B FastAPI/Postgres load benchmark. |
| **NFR 1.2** | M | RAG AI response begins streaming `<= 3.5s` | **FIXED → NOT VERIFIABLE IN FIGMA** | Fixed `W4` (`63:249`) mismatch from `< 1.5 s` to `< 3.5 s`; live streaming TTFT requires Phase B test. |
| **NFR 2.1** | M | TLS 1.3 in transit, AES-256 at rest, bcrypt password hashing | **NOT VERIFIABLE IN FIGMA** | Documented in architecture flows (Page 06); requires Phase B TLS/DB/auth security audit. |
| **NFR 2.2** | M | RBAC, view-only caregiver, no-PHI admin, JWT, Malaysia PDPA | **NOT VERIFIABLE IN FIGMA** | Visual separation enforced in `W0`/`W0d`/`W1`/`W4`; requires Phase B API RBAC & penetration tests. |
| **NFR 3.1** | M | `>= 99.5%` backend/PostgreSQL availability & 30d retention | **NOT VERIFIABLE IN FIGMA** | Monitored on `W4` (`99.82%`); requires production uptime & DB retention verification. |
| **NFR 3.2** | M | `>= 7 days` mobile SQLite offline cache; auto-sync `<= 30s` online | **NOT VERIFIABLE IN FIGMA** | UX states built (`M2b`, `M5d`, `HC5`); requires physical Android airplane-mode & reconnect timing test. |
| **NFR 4.1** | M | WCAG 2.1 AA contrast, legible typography, large touch targets | **PASS (Figma Spec)** | Deterministic Figma audit confirmed `0` sub-14px text, `0` buttons `< 48dp` mobile / `< 44px` web, and non-color-only risk indicators. Runtime screen-reader & 200% zoom testing remain for Phase B. |
| **NFR 4.2** | M | Plain-language copy + multi-brand Health Connect normalization | **PASS (Figma Spec)** | Plain-language explanations & multi-brand HC bridge represented across Mobile, Web, Watch, and Page 05/06; runtime parser verified in Phase B. |
| **NFR 5.1** | D | Concurrent monitoring for `>= 500` active primary users (`pgvector`) | **NOT VERIFIABLE IN FIGMA** | Capacity warning (`482/500`) shown on `W4`; requires Phase B 500-VU concurrency & HNSW index test. |

---

## B. Figma Flow Deliverables & Final Organization

All 6 original pages (`00`–`05`) remain intact, and 8 new dedicated flow & interactive prototype pages were added:

- **`Page 01 — Requirements & Traceability`** (`97:2`)
- **`Page 02 — Android Primary User Flow`** (`97:3`)
- **`Page 03 — Web Caregiver Flow`** (`97:4`)
- **`Page 04 — Web Administrator Flow`** (`97:5`)
- **`Page 05 — Android Health Connect Integration Flow`** (`97:6`)
- **`Page 06 — End-to-End System Flow`** (`97:7`)
- **`Page 07 — Error, Empty and Exception States`** (`97:8`)
- **`Page 08 — Final Clickable Prototype`** (`97:9`) — **27 top-level frames**, **80 wired `ON_CLICK → NAVIGATE` reactions**, **4 Prototype Starting Points** (`Android Primary User`, `Web Caregiver`, `Web Administrator`, `Health Connect Integration Demo`).

---

## C. Screen Coverage Matrix

| Platform | Required Screen Flows | Existing (`02`–`04`) | Added on `Page 08` (New / Dedicated) | Total Interactive Frames on `Page 08` | Remaining |
|---|---|---:|---:|---:|---:|
| **Android Primary User** | Splash, Register, Sign In, Disclaimers, Profile, HC Setup, Home (6 Metrics), Manual BP, Check-In, Trends/Baseline, AI Carer, Red-Flag 999, Alerts/Pairing, Clinic PDF | 15 frames | +4 new (`A1`, `A2`, `A8`, `A14`) + 10 cloned | **14** | 0 |
| **Health Connect Integration** | Setup/Sync, Permission Denied/Stale, Missing Data (Not Decline), Offline 7d SQLite Cache | 2 frames (`M2b`, `M2c`) | +2 new (`HC4`, `HC5`) + 2 cloned | **4** | 0 |
| **Web Caregiver** | Sign In (Zero-PHI), Pairing Code (+ Expired), Live Overview, Alert History/Response, Clinic PDF, Access Revoked (+ 4 responsive views on `03·Web`) | 10 frames | +2 new (`C2`, `C6`) + 4 cloned | **6** | 0 |
| **Web Administrator** | Admin Sign In (Zero-PHI), Ops Overview (Uptime/PG/pgvector/Audit/Support), Unverified Ticket Block | 2 frames (`W4`, `W4b`) | +2 new (`AD1`, `AD3`) + 1 cloned | **3** | 0 |
| **TOTAL** | **All 5 End-to-End Journeys (A–E)** | **29** | **10 new + 17 cloned** | **27** | **0** |

---

## D. Final Compliance Summary (Non-Inflated Calculations)

| Evaluation | Result | Calculation & Evidence |
|---|---|---|
| **Functional requirements coverage (Figma)** | **100% (24 / 24)** | All 24 approved Use Cases (`CB_01_01`–`CB_05_04`) mapped and verified (`CB_02_04` properly isolated as `OPTIONAL / FUTURE`). |
| **Non-functional requirements audit** | **100% audited (9 / 9)** | 2/9 (`NFR 4.1`, `4.2`) `PASS` at Figma level; 7/9 explicitly marked `NOT VERIFIABLE IN FIGMA` for Phase B runtime testing. |
| **Use case coverage** | **24 / 24** | Traced on `Page 01`, illustrated across `Pages 02–07`, interactive on `Page 08`. |
| **Android flow completeness** | **100% (14 / 14)** | All 14 primary Android interactive screens (`A1`–`A14`) wired on `Page 08`. |
| **Caregiver web flow completeness** | **100% (6 / 6 + 4 breakpoints)** | All 6 Caregiver interactive screens (`C1`–`C6`) wired on `Page 08` + 4 responsive views (`1440`/`1366`/`768`/`390`) on `03·Web`. |
| **Admin flow completeness** | **100% (3 / 3)** | All 3 Zero-PHI Admin interactive screens (`AD1`–`AD3`) wired on `Page 08`. |
| **Health Connect flow completeness** | **100% (4 / 4)** | All 4 Health Connect integration & exception states (`HC1`, `HC3`, `HC4`, `HC5`) wired on `Page 08`. |
| **Clickable prototype coverage** | **100% (27 / 27 reachable, 0 dead ends)** | Deterministic Figma graph BFS verification: `80` wired `ON_CLICK → NAVIGATE` reactions from `4` flow starting points (`unreachable: []`, `deadEnds: []`). |
