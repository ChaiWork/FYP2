# CareBeacon — Master System Architecture Documentation

**Project:** CareBeacon — AI-Based Wearable Health Monitoring System for Risk Interpretation and Caregiver Support  
**Academic Context:** STZK3993 Final Year Project (`303808`)  
**Repository Root:** `D:\codingProject\FYP2`  
**Authoritative Functional Spec:** [PROJECT_DESIGN_303808.pdf](file:///D:/codingProject/FYP2/documents/PROJECT_DESIGN_303808.pdf) (39 pages; 24 Use Cases `CB_01_01`–`CB_05_04`, 9 NFRs, 11 Core Domain Classes)  
**Visual Source of Truth:** Figma file `CareBeacon — Prototype (Mobile · Web · Health Connect)` (`fileKey: szHSJ6sX8xE5ifVZly0AsO`, 15 pages)  
**Last Verified Against Repo & Figma:** `2026-12-17`

---

## 1. Document Purpose and How Agents Should Use It

This document is the **primary long-term architectural reference** for developers and AI coding agents working on **CareBeacon**. Every new session should read this document first (as mandated by [AGENTS.md](file:///D:/codingProject/FYP2/AGENTS.md)) to understand CareBeacon's scope, architecture, data flows, security/privacy boundaries, approved use cases, UI structure, and real implementation status without requiring repeated explanations.

**Agent operating rules for this document:**
1. Always check the **evidence status tag** (`APPROVED REQUIREMENT`, `FIGMA DESIGN`, `IMPLEMENTED`, `PLANNED / UNVERIFIED`) before assuming a service, table, or endpoint exists.
2. Inspect the actual source files under `mobile/` (and future `web/` / `backend/` folders) before editing code.
3. Never invent user roles, clinical thresholds, API endpoints, database columns, or unapproved features.
4. Update Section 23, Section 24, and Section 26 whenever an approved architectural or implementation milestone lands.

---

## 2. Project Overview

CareBeacon is an **AI-based wearable health monitoring platform** that bridges the interpretability gap of raw consumer smartwatch readings. While modern consumer wearables collect heart rate, blood oxygen saturation (SpO₂), steps, stress, and sleep (complemented by manual home arm-cuff blood pressure entries), everyday users and family caregivers often struggle to interpret raw numbers or recognize multi-indicator trends that precede health deterioration.

CareBeacon addresses this through an integrated end-to-end architecture:
1. **Primary User Mobile App (Flutter / Android 9.0+):** Syncs wearable metrics via Android Health Connect, logs manual home-cuff BP, caches telemetry offline in SQLite, displays 6 daily metrics and multi-horizon trends against a rolling 30-day personal baseline, hosts an English RAG-powered AI Virtual Caregiver with safety guardrails, handles alerts (`Seeking Help` / `Ignore`), manages expiring view-only caregiver pairing codes, and exports Clinic Summary PDFs.
2. **Designated Caregiver Web Dashboard (React):** Strictly **view-only** remote monitoring interface showing linked patient vitals, 30-day baselines, trends, stale-data notices, alert history, approved alert responses (`Seeking Help` / `Ignore` with repeated-ignore clinic escalation warnings), and Clinic Summary PDF export.
3. **System Administrator Web Console (Restricted Technical Interface):** Monitors backend uptime, PostgreSQL/`pgvector` health, account-access support, and security audit logs under a strict **Zero-PHI** privacy boundary.
4. **Backend, Data, Risk & AI Platform (Python FastAPI + PostgreSQL 16 + `pgvector` + FCM):** Cleans cross-brand sensor artifacts, computes adaptive 30-day baselines with post-illness recalibration, runs multi-indicator risk classification (`Low · Fit`, `Moderate · Unfit`, `High · Emergency`), orchestrates RAG wellness explanations adjusted for Asian users and body builds, and dispatches cooldown-filtered push notifications via Firebase Cloud Messaging (FCM).

---

## 3. Project Scope and Non-Goals

### Target Audience Clarification (Scope Alignment)
- **`PROJECT_DESIGN_303808.pdf` wording (`APPROVED REQUIREMENT`):** Contains older-adult-focused framing (*"particularly for older adults living independently"*, *"aging parents living alone"*, *"suitable for older adults"*).
- **Current Operational Scope:** CareBeacon is designed for **general adult users** (not exclusively elderly users). All approved functional requirements, clinical safety logic, and WCAG 2.1 Level AA high-legibility/large-touch-target accessibility standards are preserved because they benefit every user.

### Strict Non-Goals & Architectural Boundaries (`APPROVED REQUIREMENT`)
- **No mandatory proprietary medical IoT hardware** and **no mandatory Bluetooth blood pressure hardware** — standard blood pressure is manually entered from a home arm-cuff monitor.
- **No mandatory ECG** — smartwatch ECG ingestion (`CB_02_04`) is strictly **optional and hardware-dependent** (`Not 12-Lead`), never required for onboarding or core risk monitoring.
- **No medical-device claims** — consumer smartwatches are NOT certified by Malaysia's Medical Device Authority (**MDA / KKM via SIRIM**).
- **No clinical diagnosis, medication prescriptions, or dosage adjustments** — neither the risk engine nor the AI Virtual Caregiver replaces a licensed healthcare practitioner.
- **No automated emergency hospital dispatch** without human action (users/caregivers manually dial Malaysia `999` or contact a clinic).
- **No caregiver edit rights** — caregivers cannot edit primary user profiles, health readings, or device settings (`VIEW_ONLY` except approved `Seeking Help` / `Ignore` responses and Clinic PDF export).
- **No Administrator PHI access** — System Administrators must never view individual patient health measurements, profiles, or AI clinical chat transcripts.
- **No separate Doctor Portal or Doctor Account** — doctors review exported **Clinic Summary PDFs (`CB_03_08`)** during consultations unless project scope is formally changed.
- **No unnecessary microservices or distributed infrastructure** — keep backend architecture cohesive and maintainable for a university FYP.

Both the **Non-MDA Hardware Limitation Disclaimer (`CB_03_03`)** and the **Non-Diagnostic AI Usage Disclaimer (`CB_03_09`)** are mandatory functional requirements, not decorative UI text.

---

## 4. Source-of-Truth and Evidence Status

### Hierarchy for Resolving Conflicts
1. **Approved Project Design PDF** ([PROJECT_DESIGN_303808.pdf](file:///D:/codingProject/FYP2/documents/PROJECT_DESIGN_303808.pdf)): Authoritative source for scope, 24 use cases, functional requirements (Table 1), non-functional requirements (Table 2), sequence/class models (Figures 1–11, Table 5), and clinical/privacy constraints.
2. **Existing Figma Prototype** (`szHSJ6sX8xE5ifVZly0AsO`): Authoritative visual reference for screens, flows, design tokens, responsive breakpoints, and edge states.
3. **Current Source Code** (`D:\codingProject\FYP2\mobile\`): Authoritative evidence of what is actually built and verified today.
4. **Supplementary Docs** (`docs/`, `documents/`, planning artifacts): Supporting guides that must be checked against sources 1–3.

### Status Labels Used Throughout This Document
- **`APPROVED REQUIREMENT`**: Explicitly specified in `PROJECT_DESIGN_303808.pdf`.
- **`FIGMA DESIGN`**: Visibly represented in Figma `szHSJ6sX8xE5ifVZly0AsO`.
- **`IMPLEMENTED`**: Verified in current workspace source code.
- **`PLANNED / UNVERIFIED`**: Not yet implemented in code or lacking runtime/technical verification.

---

## 5. Users and Role Permissions

Three system roles exist (`APPROVED REQUIREMENT`, Section 2.2). A Malaysian medical practitioner participated in Phase 1 only to validate clinical requirements and is **not** a system login role.

| Capability / Resource | Primary User (Flutter Android) | Designated Caregiver (React Web) | System Administrator (Web Ops) |
|---|---|---|---|
| Register / Sign In (`CB_01_01`) | Yes (`PRIMARY`) | Yes (`CAREGIVER`) | Yes (`ADMIN` RBAC) |
| Manage Health Profile & Condition Dropdown (`CB_01_02`) | Read & Write (own) | **Denied** | **Denied (Zero-PHI)** |
| Generate / Revoke Caregiver Pairing Code (`CB_01_03`) | Yes (owner) | Enter 6-digit code only | **Denied** |
| Sync Health Connect & Log Manual BP (`CB_02_01`) | Yes (own) | **Denied** | **Denied** |
| View 6 Metrics, 30d Baseline & Trends (`CB_03_01`, `02`) | Yes (own) | **VIEW-ONLY** (linked user only) | **Denied (Zero-PHI)** |
| Log Optional Mood/Symptoms & Consult AI (`CB_03_07`, `04_01`) | Yes (own) | **Denied** | **Denied (Zero-PHI)** |
| Receive Alerts & Record `Seeking Help` / `Ignore` (`CB_05_01`, `04`) | Yes (own) | Yes (linked user only) | **Denied** |
| Export Clinic Summary PDF (`CB_03_08`) | Yes (own) | Yes (linked user only) | **Denied (Zero-PHI)** |
| Monitor Uptime, DB/`pgvector`, Audit Logs & Support (`CB_01_04`) | **Denied** | **Denied** | Yes (**No PHI**) |

**Backend Enforcement Mandate:** Role permissions and `VIEW_ONLY` / `Zero-PHI` boundaries **must be enforced server-side** via JWT role claims, explicit resource-ownership checks (`CaregiverLink.is_active == true` and `permission == 'VIEW_ONLY'`), and separate admin endpoints that query only non-PHI operational/audit tables — never merely hidden in frontend UI.

---

## 6. Technology Stack

> **Important Stack Honesty Note:** The approved PDF specifies a cohesive Python FastAPI + PostgreSQL 16/`pgvector` + LangChain + React + Flutter stack. During earlier FYP planning (with lecturer permission to adapt stack choices while preserving 100% of functions), an alternative blueprint (`carebeacon_architecture_and_figma_plan.md`) proposed Supabase + Next.js + direct Gemini RAG (no LangChain) + a 3-endpoint FastAPI ML service. Because **only `mobile/` (Flutter) exists in the repository today**, the table below explicitly distinguishes **Approved PDF Spec**, **Repository-Confirmed Reality**, and **Proposed Alternatives**.

| Layer | Technology | Role & Problem Solved | Communicates With | Evidence Status |
|---|---|---|---|---|
| **Mobile App** | **Flutter 3.x / Dart** (SDK `^3.11.4`, built on Flutter `3.50.3` / Dart `3.14.3`) | Primary User Android application (`minSdk = 28`, `targetSdk = 35`, `compileSdk = 36`, Gradle `9.4.1`, AGP `9.1.1`, Kotlin `2.4.20`) | Health Connect, SQLite, FastAPI (REST), FCM | `APPROVED REQUIREMENT` · `IMPLEMENTED` (`mobile/pubspec.yaml`, `build.gradle.kts`) |
| **Mobile Packages (Verified)** | `go_router 17.5.0`, `health 13.3.2`, `sqflite 2.4.2+1`, `http 1.7.0`, `pdf 3.12.0`, `printing 5.14.3`, `google_fonts 6.3.3`, `intl 0.20.3`, `url_launcher 6.3.3`, `shared_preferences 2.5.6`, `image_fade 0.6.2`, `extended_image 10.1.0` (`image 4.5.4` override) | Declarative routing, Health Connect reads, local SQLite cache, HTTP client, client-side A4 PDF generation/sharing, typography, l10n, `tel:999` dialer | Internal Flutter layers & Android OS | `IMPLEMENTED` (`mobile/pubspec.lock`) |
| **Wearable Bridge** | **Android Health Connect** (`com.google.android.apps.healthdata`) | Permission-controlled read access to smartwatch metrics on Android 9.0+ (Wear OS, Samsung, Garmin, Huawei, Xiaomi via companion apps). **Not Google Fit; does not receive Apple Watch data.** | Vendor watch apps → Flutter `health` plugin | `APPROVED REQUIREMENT` · `IMPLEMENTED` (Android config & service; live watch sync `PLANNED / UNVERIFIED`) |
| **Offline Mobile DB** | **SQLite** (`sqflite`, `carebeacon_offline_cache.db`) | Local caching of manual BP & wearable telemetry for offline resilience (`>= 7 days`, `<= 30s` sync target) | Flutter `LocalTelemetryCacheService` ↔ FastAPI sync (planned) | `APPROVED REQUIREMENT` · `IMPLEMENTED` (schema + Manual BP CRUD; auto-flush queue `PLANNED / UNVERIFIED`) |
| **Web Application** | **React** + **Recharts** *(Proposed alt: Next.js 15 + TypeScript + Tailwind)* | Caregiver View-Only Dashboard, trend visualization, alert responses, Clinic PDF export, and Zero-PHI Admin Console | Backend REST API, FCM Web Push | `APPROVED REQUIREMENT` · `FIGMA DESIGN` · `PLANNED / UNVERIFIED` (no `web/` folder or `package.json` yet) |
| **Backend API** | **Python 3.12 / FastAPI** | Cohesive modular REST API: Auth/RBAC, profiles, telemetry ingestion, preprocessing, baseline, risk engine, RAG, alerts, PDF, audit logs | Flutter, React Web, PostgreSQL, LLM API, FCM | `APPROVED REQUIREMENT` · `PLANNED / UNVERIFIED` (no `backend/` or `requirements.txt` yet) |
| **Main & Vector DB** | **PostgreSQL 16 + `pgvector`** (`vector(1536)` per PDF Table 5) *(Proposed alt: Supabase Postgres + RLS)* | Persistent relational storage for all 11 entities + vector similarity search for RAG context | FastAPI backend | `APPROVED REQUIREMENT` · `PLANNED / UNVERIFIED` (no migrations or DB deployed yet) |
| **Data & ML** | **Pandas, NumPy, Scikit-learn** | Wearable artifact filtering, cross-brand normalization, rolling 30-day adaptive baseline, and multi-indicator risk scoring | Internal FastAPI processing & ML modules | `APPROVED REQUIREMENT` · `PLANNED / UNVERIFIED` |
| **AI / RAG Layer** | **LangChain** + active LLM/embedding endpoint *(Proposed alt: Direct Gemini `pgvector` RPC without LangChain)* | Context assembly, Asian body-build interpretation, safety guardrails, and streaming wellness replies (`<= 3.5s` TTFT) | FastAPI, `pgvector`, external LLM provider (`NOT YET DECIDED` in code) | `APPROVED REQUIREMENT` · `PLANNED / UNVERIFIED` |
| **Push Notifications** | **Firebase Cloud Messaging (FCM)** | Real-time risk, red-flag, and stale-data alerts to Android Mobile and Caregiver Web | Backend alert dispatcher → Flutter / Web | `APPROVED REQUIREMENT` · `PLANNED / UNVERIFIED` (`firebase_messaging` not yet in `pubspec.yaml`) |
| **Auth & Passwords** | **JWT + bcrypt** | Stateless API auth + RBAC claims + secure password hashing | Backend Auth module, Mobile & Web clients | `APPROVED REQUIREMENT` · `PLANNED / UNVERIFIED` (bearer header wired in `CareBeaconApiService`) |
| **Hosting / Deployment** | **NOT YET DECIDED** | No Dockerfile, CI/CD, Vercel, Render, Cloud Run, or Firebase Hosting config exists in workspace | All runtime tiers | `PLANNED / UNVERIFIED` (`NOT YET DECIDED`) |

---

## 7. High-Level Architecture

CareBeacon uses a **modular monolith backend** (single cohesive FastAPI application organized into internal domain modules) rather than distributed microservices — minimizing deployment overhead, latency, and operational complexity for an FYP while keeping clear module boundaries.

```mermaid
flowchart TD
    subgraph Wearables["Wearable & Device Layer"]
        Watch["Consumer Smartwatches (Wear OS / Samsung / Garmin / Huawei / Xiaomi)"]
        VendorApp["Vendor Companion App"]
        HC["Android Health Connect (API 28+)"]
        Cuff["Home Arm-Cuff BP Monitor (Manual Entry)"]
        Watch --> VendorApp --> HC
    end

    subgraph Mobile["Primary User Layer — Flutter Android App (IMPLEMENTED UI/Services)"]
        AppUI["Flutter UI (16 Screens · Quiet Clinical Confidence)"]
        HCService["HealthConnectService (Read-Only)"]
        SQLite["SQLite Offline Cache (>=7d Queue)"]
        PDFClient["ClinicPdfService (A4 PDF + Share)"]
        HC -->|"Authorized Read"| HCService
        Cuff -->|"Manual mmHg Input"| AppUI
        HCService --> AppUI
        AppUI <--> SQLite
        AppUI --> PDFClient
    end

    subgraph Backend["Backend Layer — Python FastAPI Modular Monolith (PLANNED)"]
        Auth["Auth & RBAC Module (JWT · bcrypt · Pairing)"]
        Ingest["Telemetry Ingestion & Preprocessing (Pandas/NumPy)"]
        Baseline["30-Day Adaptive Baseline Engine"]
        Risk["Multi-Indicator Risk Engine (Scikit-learn + Clinical Rules)"]
        RAG["AI Virtual Caregiver & Guardrails (LangChain / RAG)"]
        Alerts["Alert Prioritization, Cooldown & Response Module"]
        Reports["Clinic PDF Report Service"]
        AdminOps["Ops Monitoring & Non-PHI Audit Module"]
    end

    subgraph Data["Data Layer — PostgreSQL 16 + pgvector (PLANNED)"]
        PG[("PostgreSQL 16 Relational Tables (10 Entities)")]
        Vec[("pgvector HealthVectorDocument (1536-dim Embeddings)")]
    end

    subgraph External["External Services"]
        FCM["Firebase Cloud Messaging (FCM)"]
        LLM["LLM & Embedding API Provider (Not Yet Selected in Code)"]
    end

    subgraph Web["Web Layer — React Web Portal (FIGMA DESIGN / PLANNED)"]
        CaregiverWeb["Caregiver Dashboard (Strictly VIEW-ONLY + Recharts + PDF)"]
        AdminWeb["System Admin Console (Strict ZERO-PHI)"]
    end

    AppUI -->|"HTTPS / TLS 1.3 + JWT"| Auth
    AppUI -->|"Sync Batches & Manual BP"| Ingest
    AppUI -->|"English Questions & Check-Ins"| RAG
    AppUI -->|"Seeking Help / Ignore & Pairing"| Alerts

    Ingest --> PG
    Ingest --> Baseline
    Baseline --> PG
    Baseline --> Vec
    Baseline --> Risk
    Risk --> PG
    Risk --> Alerts
    Alerts --> PG
    Alerts -->|"Tiered & Stale Push"| FCM
    RAG <-->|"Semantic Retrieval"| Vec
    RAG <-->|"Latest Metrics & Profile"| PG
    RAG <-->|"Prompt & Grounded Reply"| LLM
    RAG -->|"Red-Flag 999 Intercept"| Alerts
    Reports <--> PG
    AdminOps <-->|"Non-PHI Audit & Health Only"| PG

    FCM -->|"Mobile Push"| AppUI
    FCM -->|"Web Push"| CaregiverWeb
    CaregiverWeb <-->|"TLS 1.3 + VIEW_ONLY JWT"| Auth
    CaregiverWeb -->|"Read Trends & Alerts / Respond / PDF"| Alerts
    CaregiverWeb -->|"Read-Only Metrics & Reports"| Reports
    AdminWeb <-->|"TLS 1.3 + ADMIN JWT (Zero-PHI)"| AdminOps
```

### Data Flow Summary Diagram

```mermaid
flowchart LR
    S1["1. Watch -> Health Connect & Manual Cuff BP"] --> S2["2. Flutter Validation & SQLite Offline Cache"]
    S2 -->|"TLS 1.3 Batch Upload"| S3["3. Artifact Filter & Cross-Brand Normalization (Pandas/NumPy)"]
    S3 --> S4["4. Persist HealthMeasurement (AES-256 Postgres)"]
    S4 --> S5["5. Update Rolling 30-Day PersonalBaseline"]
    S5 --> S6["6. Multi-Indicator Risk Engine (SpO2 <95% Hard Override + Scikit-learn)"]
    S5 --> S7["7. Daily Summary Embeddings -> pgvector (1536-dim)"]
    S6 --> S8["8. Cooldown & Fatigue Filter -> AlertLog + FCM Push"]
    S7 --> S9["9. RAG AI Virtual Caregiver (Asian Context + Safety Guardrails)"]
    S8 --> S10["10. Caregiver Web (VIEW-ONLY) & Seeking Help / Ignore Tracking"]
    S4 --> S11["11. Clinic Summary PDF Export (No Doctor Portal)"]
```

---

## 8. Frontend Architecture

### 8.1 Flutter Mobile Application (`mobile/` — `IMPLEMENTED`)
- **Architecture Pattern:** MVVM (`CareBeaconAppViewModel` extending `ChangeNotifier`) + Repository (`CareBeaconRepository`) + Platform Services (`HealthConnectService`, `LocalTelemetryCacheService`, `CareBeaconApiService`, `ClinicPdfService`).
- **Declarative Navigation (`mobile/lib/core/routing/carebeacon_router.dart`):** `GoRouter` with `StatefulShellRoute.indexedStack` hosting the 4 persistent primary tabs (`/home`, `/trends`, `/ai-caregiver`, `/alerts`). Auth, onboarding, profile, Health Connect, Manual BP, Daily Check-In, Clinic PDF, and `/emergency` (`999` takeover) route **outside** the shell so bottom navigation never obscures forms or emergency guidance.
- **Design System (`mobile/lib/core/theme/`):** *Quiet Clinical Confidence* — `#F6F8F7` canvas, `#FFFFFF` hairline cards, `#0B4F4A` Botanical Pine, `Source Serif 4` / `Atkinson Hyperlegible` / `IBM Plex Mono`, `>= 14px` body floor, `>= 48dp` touch targets, `4px–4.5px` left semantic rails (`Stack` + `Positioned`), and non-color-only `HealthStatusBadge`.
- **Reusable Widgets (`mobile/lib/core/widgets/`):** `CareBeaconAppBar`, `CareBeaconButton`, `CareBeaconIconButton`, `CareBeaconTextField`, `CareBeaconCard`, `VitalMetricCard`, `RiskStatusBanner`, `HealthStatusBadge`, `PersonalBaselineCard`, `HealthTrendChart`, `HealthConnectStatusCard`, `MissingDataCard`, `ManualBloodPressureCard`, `CaregiverChatBubble`, `AIResponseLoading`, `AIDisclaimerBanner`, `SafetyWarningCard`, `EmergencyGuidanceCard`, `LoadingSkeleton`, `EmptyState`, `ErrorState`, `OfflineState`, `PermissionDeniedState`, `BottomPadding`, `BetterNetworkImage`.
- **Demo vs. Live Separation (`app_config.dart`):** Controlled via `--dart-define=API_BASE_URL=...`. When unset, `CareBeaconRepository.isDemoMode == true` and UI explicitly banners demo datasets so mock data is never misrepresented as live backend telemetry.

### 8.2 React Web Portal (`FIGMA DESIGN` · `PLANNED / UNVERIFIED`)
- **Caregiver View (`VIEW_ONLY`):** Zero-PHI pre-auth login & 6-digit pairing code gate (`W0`), persistent sidebar (`248px` desktop) + responsive breakpoints (`1440×900`, `1366×768`, `768×900`, `390×844`), 6-metric grid, Recharts 30-day baseline corridor charts, alert history with `Seeking Help` / `Ignore` + 15s Undo + 3-Ignore escalation banner, and printable single-page Clinic Summary PDF (`W3`).
- **Administrator Console (`Zero-PHI`):** Dedicated RBAC login (`AD1`), aggregate uptime/FastAPI/PostgreSQL/`pgvector` KPIs (`W4`), filterable anonymized `Actor UUID` audit log table (`contains_phi = false`), and verified-ticket account support (`W4b`). Zero clinical routes or patient names.

---

## 9. Backend Architecture (`APPROVED REQUIREMENT` · `PLANNED / UNVERIFIED`)

The backend is designed as a **single Python 3.12 FastAPI service** organized into logical domain modules (not separate microservices):

| Logical Module | Core Responsibilities | Primary Use Cases |
|---|---|---|
| **Auth & RBAC** | Account registration, `bcrypt` password hashing, JWT issuance/validation, role guards (`PRIMARY`, `CAREGIVER`, `ADMIN`), disclaimer acknowledgement timestamps | `CB_01_01`, `CB_03_03`, `CB_03_09` |
| **Health Profile & Pairing** | AES-256 encrypted profile CRUD (`None`/`Diabetes Mellitus`/`Hypertension`/`Dyslipidemia` enum), 15-min cryptographic 6-digit pairing codes, instant `VIEW_ONLY` revocation | `CB_01_02`, `CB_01_03` |
| **Telemetry Ingestion & Preprocessing** | Batch ingestion from Flutter + Manual BP + optional ECG; Pandas/NumPy cross-brand normalization, motion & `<10%` low-battery artifact filtering, stale-data gap detection (`>6h`) | `CB_02_01`, `CB_02_02`, `CB_02_04` |
| **Adaptive Baseline Engine** | Rolling 30-day (`rollingWindowDays = 30`) personal averages across 5 watch metrics + `recalibratePostIllness()` | `CB_02_03` |
| **Risk Classification Engine** | Deterministic clinical safety overrides (`SpO2 < 95%` -> immediate `HIGH_EMERGENCY`) + Scikit-learn multi-indicator anomaly evaluation + duration/frequency + plain-language explanation | `CB_03_04`, `CB_03_05`, `CB_03_06` |
| **RAG Virtual Caregiver** | Deterministic red-flag pre-screen (`999`/Clinic) -> `pgvector` semantic retrieval (`1536`-dim) -> LangChain (or approved direct RAG) Asian-context grounding -> safety guardrail validation -> streaming response | `CB_03_07`, `CB_04_01`, `CB_04_02`, `CB_04_03` |
| **Alert & FCM Dispatcher** | Risk/stale/red-flag prioritization, 4-hour repeat-alert fatigue cooldown, FCM mobile/web dispatch, `Seeking Help` / `Ignore` tracking, `consecutiveIgnoreCount` (3-ignore escalation) | `CB_05_01`, `CB_05_02`, `CB_05_04` |
| **Reporting Service** | Multi-horizon (`7/14/30d`) clinic summary aggregation & PDF generation/metadata logging | `CB_03_08` |
| **Admin Ops & Audit Module** | Uptime/DB/`pgvector` health telemetry, verified-ticket account support, non-PHI `AuditLog` querying | `CB_01_04` |

*Current repo contract note:* Only two placeholder endpoints (`/api/v1/auth/login`, `/api/v1/ai/chat`) are referenced in `mobile/lib/data/services/carebeacon_api_service.dart`; the full REST OpenAPI contract will be finalized when `backend/` is initialized.

---

## 10. Wearable and Health Connect Integration

- **Platform Scope (`APPROVED REQUIREMENT`):** Android 9.0 (API Level 28+) with **Android Health Connect** (`com.google.android.apps.healthdata`). Google Fit is **not** used. **Apple Watch is NOT supported via Android Health Connect** (Apple Watch requires iOS/HealthKit).
- **Supported Sources:** Consumer smartwatches that sync to Android Health Connect through their vendor companion apps (e.g., Wear OS / Pixel Watch, Samsung Galaxy Watch, Garmin, Huawei, Xiaomi).
- **Approved Read-Only Permissions (`IMPLEMENTED` in `mobile/android/app/src/main/AndroidManifest.xml` & `health_connect_service.dart`):**
  - `READ_HEART_RATE` & `READ_RESTING_HEART_RATE`
  - `READ_OXYGEN_SATURATION` (SpO₂; normalized automatically from `0.97` fraction or `97.0` percentage)
  - `READ_STEPS` (daily interval total)
  - `READ_SLEEP` (`SLEEP_SESSION` summed duration)
  - `READ_HEART_RATE_VARIABILITY` & `ACTIVITY_RECOGNITION` (declared in manifest for stress/activity bridge readiness)
- **Metric Source Boundaries:**
  - **Heart Rate, SpO₂, Steps, Sleep:** Automated via Android Health Connect.
  - **Stress Score (`0–100`):** Not natively exposed as a standard record type by core Android Health Connect (`health_connect_service.dart` explicitly returns `null` / `Unavailable` unless provided by a vendor bridge — never fabricated).
  - **Blood Pressure (`mmHg`):** **Manual home arm-cuff entry** (`ManualBpScreen`), stored in SQLite (`manual_bp`) and clearly tagged `Manual Cuff` distinct from watch telemetry.
  - **Optional ECG (`CB_02_04`):** Hardware-dependent optional/future branch labeled `Not 12-Lead`.
- **Missing & Stale Data Honesty:** Unavailable metrics render as `Unavailable` / `—` (never `0`), charts break lines on `null` gaps, and stale sync gaps (`> 6h` or battery `< 10%`) trigger a **non-clinical** sync reminder to both Primary User and Caregiver that never counts toward the clinical `3-Ignore` escalation limit.

---

## 11. Data Processing and Adaptive Baseline (Subsystem 2)

- **Purpose:** Transform noisy, heterogeneous consumer wearable streams into reliable longitudinal indicators personalized to each user.
- **Inputs:** Time-stamped Health Connect records, manual arm-cuff BP entries, optional ECG flags, watch metadata (`watch_brand`, `battery_pct` where available).
- **Processing (`APPROVED REQUIREMENT` · `PLANNED / UNVERIFIED` in backend):**
  1. **Normalization & Artifact Filtering (`CB_02_02`):** Pandas/NumPy pipeline removes implausible spikes, motion-distorted intervals, and low-battery (`< 10%`) dropouts across watch brands.
  2. **Stale-Data Detection (`CB_02_02`):** Flags extended sync gaps (e.g., `> 6h`) and dispatches non-clinical sync alerts to both Primary User and Caregiver.
  3. **Rolling 30-Day Adaptive Baseline (`CB_02_03`):** Computes rolling 1-month (`rollingWindowDays = 30`) personal reference averages across the 5 watch metrics (Resting HR, SpO₂, Steps, Stress, Sleep). During Days `1–29` (`isCalibrating == true`), clinically validated adult ranges protect the user until Day 30 matures.
  4. **Post-Illness Recalibration (`recalibratePostIllness()`):** Prevents temporary illness (e.g., fever raising HR at onboarding) from permanently skewing the user's normal baseline once recovery stabilizes.
- **Outputs:** Cleaned `HealthMeasurement` rows, updated `PersonalBaseline` records, daily summary text/embeddings for `HealthVectorDocument`, and non-clinical `STALE_DATA` notices.

---

## 12. Risk Classification Engine (Subsystem 3)

- **Purpose:** Evaluate multi-indicator health patterns against both the user's rolling 30-day personal baseline and approved clinical reference ranges to classify risk and explain *why* in plain English.
- **Approved Reference Ranges (Project Design Requirements — Not Universal Medical Advice):**
  - Resting Heart Rate: **`60–90 bpm`**
  - Blood Oxygen (SpO₂): **`95–100%`**
  - Adult Sleep Duration: **`6–9 hours`**
  - Stress Score: **`0–100`**
- **Mandatory Hard Safety Override (`CB_03_05`):** Any valid $\text{SpO}_2 < 95\%$ **immediately triggers `High (Emergency)` risk**, subject only to a doctor-documented chronic respiratory condition exception (`doctorNotedRespiratoryBaseline`, locked by default in UI).
- **Three Approved Risk Tiers:**
  1. **`Low (Fit)`** (`LOW_FIT`) — Metrics within personal 30-day normal and safe clinical bounds.
  2. **`Moderate (Unfit)`** (`MODERATE_UNFIT`) — Sustained multi-indicator deviation from personal baseline/clinical range (factoring `anomalyDurationHrs` and `dailyAlertCount`).
  3. **`High (Emergency)`** (`HIGH_EMERGENCY`) — $\text{SpO}_2 < 95\%$ override, severe sustained multi-indicator deterioration, or red-flag symptom escalation.
- **Plain-Language Rationale (`CB_03_06`):** Every Moderate or High assessment outputs a jargon-free English explanation naming which metrics changed, their delta vs. personal normal, and duration/frequency — never a bare label alone.
- **Separation from AI Chat:** The deterministic clinical rules + Scikit-learn Risk Engine owns risk classification. The LLM **never** calculates or overrides deterministic safety classifications.

---

## 13. AI Virtual Caregiver and RAG Architecture (Subsystem 4)

- **Purpose:** Upgrade rigid rule-based virtual caregiving into an English conversational wellness assistant grounded in each user's longitudinal data and Asian adult context (`CB_04_01`–`CB_04_03`, `CB_03_07`, `CB_03_09`).
- **Pipeline (`APPROVED REQUIREMENT` · Backend `PLANNED / UNVERIFIED`; Mobile UI + Client Red-Flag Pre-Screen `IMPLEMENTED`):**
  1. **Deterministic Red-Flag Pre-Screening (`CB_04_03`):** Before calling any LLM, screen user questions and optional mood/symptom check-ins for urgent symptoms (`chest pain`, `chest tightness`, `shortness of breath`, `dizziness/fainting`) or active High-Risk vitals. On hit, immediately pause routine chat, display Malaysia **`999` / Urgent Clinic** guidance (`Emergency999Screen`), and alert linked caregivers.
  2. **Semantic Retrieval (`pgvector`):** Embed query and retrieve top-K personal daily baseline summaries and symptom notes from `HealthVectorDocument` (`1536`-dimensional vectors per PDF Table 5) alongside live metrics and `HealthProfile`.
  3. **Grounded Context Assembly (`LangChain` per PDF / or approved direct RAG):** Inject personal 30-day baseline context and **Asian user / body-build reference adjustments** (explicitly avoiding Western-only US/UK norm bias).
  4. **Strict Clinical Safety Guardrails (`CB_04_02`):** System prompt + output validation strictly block medical diagnoses, medication prescriptions, dosage changes, or contradicting a licensed doctor.
  5. **Streaming Delivery & Persistent Disclaimer (`NFR 1.2`, `CB_03_09`):** Begin streaming output within `3.5s`, always accompanied by the persistent ChatGPT-style non-diagnostic AI disclaimer.
- **Unverified Detail:** Specific LLM provider and embedding model are not yet locked in backend code (`PLANNED / UNVERIFIED`).

---

## 14. Database and Domain Model

### 14.1 Core Domain Entities (`APPROVED REQUIREMENT` — PDF Figure 11 & Table 5)

No PostgreSQL schema or migration files exist in the repository yet (`PLANNED / UNVERIFIED`). In `mobile/`, Dart domain models (`mobile/lib/domain/models/health_models.dart`) mirror these entities on the client, and `LocalTelemetryCacheService` implements two local SQLite tables (`manual_bp`, `telemetry_queue`).

| # | Core Entity (PDF Table 5) | Stereotype | Owner Subsystem | Key Approved Attributes & Constraints | Current Repo Status |
|---|---|---|---|---|---|
| 1 | `User` | `«entity»` | Subsystem 1 | `id`, `email`, `bcrypt` password hash, JWT creds, `role` (`PRIMARY`, `CAREGIVER`, `ADMIN`), timestamps acknowledging Non-MDA & AI disclaimers | Dart model `UserAccount` (`IMPLEMENTED`); Postgres table `PLANNED` |
| 2 | `HealthProfile` | `«entity»` | Subsystem 1 | `1:0..1` with Primary User; AES-256 encrypted `age`, `sex`, emergency contact; constrained `chronicCondition` dropdown (`NONE`, `DIABETES`, `HTN`, `DYSLIPIDEMIA`) | Dart model `HealthProfile` (`IMPLEMENTED`); Postgres table `PLANNED` |
| 3 | `CaregiverLink` | `«entity»` | Subsystem 1 | Expiring cryptographic pairing code, `permission = "VIEW_ONLY"`, active/revoked state for instant access termination | Dart models `CaregiverLink`, `PairingCodeInfo` (`IMPLEMENTED`); Postgres `PLANNED` |
| 4 | `AuditLog` | `«entity»` | Subsystem 1 | Auth events, access changes, uptime telemetry; **`containsPhi = false`** enforced for Zero-PHI Admin isolation | `PLANNED / UNVERIFIED` (Figma `W4` only) |
| 5 | `HealthMeasurement` | `«entity»` | Subsystem 2 | Time-stamped HR, SpO₂, steps, stress (`0–100`), sleep, manual systolic/diastolic BP, optional ECG flag, `watchBrand`, `batteryPct`, `artifactFiltered` | Dart models `HealthMetricReading`, `BloodPressureRecord` + SQLite `manual_bp`, `telemetry_queue` (`IMPLEMENTED`); Postgres `PLANNED` |
| 6 | `PersonalBaseline` | `«entity»` | Subsystem 2 | `rollingWindowDays = 30`, 5 automated watch metric averages, `recalibratePostIllness()` timestamp/note | Dart model `PersonalBaseline` (`IMPLEMENTED`); Postgres `PLANNED` |
| 7 | `SymptomMoodCheckIn` | `«entity»` | Subsystem 3 / 4 | Optional daily mood tag, free-text symptom notes, skipped-entry tolerance, `hasRedFlag` screen | Dart model `SymptomMoodCheckIn` (`IMPLEMENTED`); Postgres `PLANNED` |
| 8 | `HealthVectorDocument` | `«pgvector»` | Subsystem 4 | Daily aggregated baseline summaries & symptom notes stored as **1536-dimensional embeddings** in `pgvector` | `PLANNED / UNVERIFIED` (not yet implemented) |
| 9 | `RiskAssessment` | `«entity»` | Subsystem 3 | `riskLevel` (`LOW_FIT`, `MODERATE_UNFIT`, `HIGH_EMERGENCY`), `anomalyDurationHrs`, `dailyAlertCount`, $\text{SpO}_2 < 95\%$ override flag, plain-language explanation | Dart model `RiskAssessmentSummary` (`IMPLEMENTED`); Postgres `PLANNED` |
| 10 | `AlertLog` | `«entity»` | Subsystem 5 | `alertType` (`RISK`, `STALE_DATA`, `RED_FLAG`), FCM dispatch record, `responseStatus` (`PENDING`, `SEEKING_HELP`, `IGNORE`), `consecutiveIgnoreCount` | Dart model `HealthAlert` (`IMPLEMENTED`); Postgres `PLANNED` |
| 11 | `ClinicalSummaryReport` | `«entity»` | Subsystem 3 / 5 | Multi-horizon (`7/14/30d`) clinic summary PDF snapshot stamped with mandatory Non-MDA hardware disclaimer header | Client PDF generator `ClinicPdfService` (`IMPLEMENTED`); persistent DB record `PLANNED` |

### 14.2 Conceptual Domain ER Diagram (`APPROVED REQUIREMENT` — From PDF Figure 11 / Table 5)

> *Note: This diagram represents the approved conceptual domain model from `PROJECT_DESIGN_303808.pdf`, not yet materialized as PostgreSQL DDL migrations.*

```mermaid
erDiagram
    User ||--o| HealthProfile : "composes (PRIMARY only)"
    User ||--o{ CaregiverLink : "authorizes (primary)"
    User ||--o{ CaregiverLink : "monitors VIEW_ONLY (caregiver)"
    User ||--o{ AuditLog : "records non-PHI events"
    User ||--o{ HealthMeasurement : "syncs / logs"
    User ||--o| PersonalBaseline : "maintains rolling 30d"
    User ||--o{ SymptomMoodCheckIn : "optionally logs"
    User ||--o{ HealthVectorDocument : "embeds 1536-dim summaries"
    User ||--o{ RiskAssessment : "evaluated into"
    User ||--o{ AlertLog : "notified via FCM"
    User ||--o{ ClinicalSummaryReport : "exports PDF"

    PersonalBaseline ||--o{ RiskAssessment : "contextualizes"
    HealthMeasurement ||--o{ RiskAssessment : "inputs"
    RiskAssessment ||--o{ AlertLog : "triggers (cooldown-filtered)"
    PersonalBaseline ||--o{ HealthVectorDocument : "summarized into"
    SymptomMoodCheckIn ||--o{ HealthVectorDocument : "contextualizes"
```

### 14.3 Local Mobile SQLite Schema (`IMPLEMENTED` in `local_telemetry_cache_service.dart`)
- Database file: `carebeacon_offline_cache.db` (version `1`)
- `manual_bp(id TEXT PK, systolic INT, diastolic INT, recorded_at TEXT, note TEXT, synced INT DEFAULT 0)` — active CRUD implemented.
- `telemetry_queue(id TEXT PK, metric_type TEXT, numeric_value REAL, recorded_at TEXT, synced INT DEFAULT 0)` — schema created; automated batch enqueue/upload pending backend endpoints.

---

## 15. Notification and Alert Architecture (Subsystem 5)

- **Delivery Channel (`APPROVED REQUIREMENT`):** Firebase Cloud Messaging (FCM) delivering real-time push alerts to Primary User Android devices (and mirrored Android watch notifications) and authorized Caregiver Web clients (`CB_05_01`).
- **Alert Prioritization & Fatigue Management (`CB_05_02`):** Prioritizes by risk tier (`HIGH_EMERGENCY` > `MODERATE_UNFIT` > non-clinical `STALE_DATA`), anomaly duration (`anomalyDurationHrs`), and `dailyAlertCount`, applying a repeat-alert cooldown window (modeled as `4 hours` in Figma & Flutter) to prevent alert fatigue.
- **Simplified Two-Option Response Tracking (`CB_05_04`):** Both Primary User and Caregiver respond exclusively via **`Seeking Help`** or **`Ignore`** (no complex open-text triage notes). `Ignore` requires explicit confirmation and offers a `15-second` Undo snackbar.
- **Repeated-Ignore Clinic Escalation:** Consecutive physiological `Ignore` actions increment `consecutiveIgnoreCount` (modeled at `3` consecutive ignores within `36h` triggering a persistent Clinic Visit Recommended banner). **Non-clinical `STALE_DATA` / Watch-Offline notices strictly NEVER increment the clinical ignore counter.**

---

## 16. PDF Reporting (`CB_03_08` — Priority O)

- **Purpose:** Enable doctors to review structured longitudinal wellness summaries during outpatient clinic consultations **without introducing a separate Doctor Portal**.
- **Report Structure:** Selected date range (`7 / 14 / 30 Days`), mandatory **Non-MDA & Non-Diagnostic Clinical Limitation Header**, patient demographic & chronic profile summary, 6-metric table vs. 30-day personal baseline (marking missing metrics `Unavailable`), manual home arm-cuff BP log, alert & `Seeking Help` / `Ignore` response history, optional mood/symptom notes, and explicit `Optional ECG: Not recorded / Not 12-Lead` disclosure.
- **Implementation Status:**
  - **Mobile (`IMPLEMENTED`):** `ClinicPdfService` (`mobile/lib/data/services/clinic_pdf_service.dart`) generates real A4 `%PDF-` bytes client-side (`pdf 3.12.0` + `printing 5.14.3`) and invokes Android native Share/Save.
  - **Web Caregiver (`FIGMA DESIGN` `W3` · `PLANNED / UNVERIFIED`):** Designed for single-page monochrome-safe `@media print` A4 output (`[HIGH]`/`[ELEVATED]`/`[SHORT]`/`[NORMAL]` brackets); React/Next.js implementation pending.

---

## 17. Security, Privacy, and Compliance

| Control | Approved Requirement (`PROJECT_DESIGN_303808.pdf`) | Backend / System Enforcement Strategy | Current Status |
|---|---|---|---|
| **Encryption in Transit** | TLS 1.3 (`NFR 2.1`) | Enforce HTTPS/TLS 1.3 at reverse proxy / API gateway; reject plaintext HTTP in production | `PLANNED / UNVERIFIED` |
| **Encryption at Rest** | AES-256 (`NFR 2.1`) | Database volume + column-level encryption for sensitive `HealthProfile` fields | `PLANNED / UNVERIFIED` |
| **Password Hashing** | `bcrypt` (`NFR 2.1`) | Salt + hash passwords server-side via `bcrypt`; lockout after repeated failed logins | `PLANNED / UNVERIFIED` (lockout UI/demo in `mobile/`) |
| **Auth & RBAC** | JWT + 3-role RBAC (`NFR 2.2`) | Signed JWT carrying `sub` and `role`; FastAPI dependency guards per route | `PLANNED / UNVERIFIED` (Bearer header wired in `CareBeaconApiService`) |
| **Caregiver View-Only** | Strict `VIEW_ONLY` (`CB_01_03`, `CB_05_03`) | Reject `PUT`/`PATCH`/`DELETE` on patient profile/vitals for `CAREGIVER` role; allow only `GET` + `/alerts/{id}/respond` + PDF export when `CaregiverLink.is_active == true` | `FIGMA DESIGN` · `PLANNED / UNVERIFIED` |
| **Admin Zero-PHI** | Strict Admin isolation (`CB_01_04`, `NFR 2.2`) | Admin JWT explicitly denied on all `/health`, `/vitals`, `/ai`, and `/reports` routes; `AuditLog` stores masked UUIDs (`contains_phi = false`) only; ticket verification before account support | `FIGMA DESIGN` · `PLANNED / UNVERIFIED` |
| **PDPA Consent & Revocation** | Malaysia PDPA compliance (`NFR 2.2`) | Explicit onboarding timestamps for Non-MDA & AI disclaimers; 15-min expiring 6-digit pairing codes; instant Caregiver token invalidation & client cache purge on revoke (`W0d`) | Mobile UI `IMPLEMENTED`; Backend enforcement `PLANNED / UNVERIFIED` |

---

## 18. End-to-End System Workflows

### Workflow A: Onboarding and Caregiver Pairing (`CB_01_01`, `CB_01_02`, `CB_01_03`, `CB_03_03`, `CB_03_09`)

```mermaid
sequenceDiagram
    actor PU as Primary User (Flutter)
    participant API as FastAPI Backend
    participant DB as PostgreSQL 16
    participant HC as Android Health Connect
    actor CG as Caregiver (React Web)

    PU->>API: POST Register / Sign In (TLS 1.3)
    API->>DB: Verify / store bcrypt password hash
    API-->>PU: Issue signed JWT (role: PRIMARY)
    PU->>API: Submit HealthProfile (age, sex, chronic dropdown, emergency contact)
    API->>DB: Store AES-256 encrypted HealthProfile
    PU->>API: Acknowledge Non-MDA Hardware & Non-Diagnostic AI Disclaimers
    API->>DB: Persist disclaimer acknowledgement timestamps
    PU->>HC: Request approved read-only permissions
    HC-->>PU: Grant (or Deny -> honest fallback state)
    PU->>API: Request 6-digit expiring pairing code (15m TTL)
    API->>DB: Store CaregiverLink (pending, permission=VIEW_ONLY)
    API-->>PU: Return 6-digit code
    CG->>API: Authenticate + submit 6-digit pairing code
    API->>DB: Validate code, TTL & consent -> activate VIEW_ONLY link
    API-->>CG: Authorize strictly VIEW-ONLY dashboard access
```

### Workflow B: Wearable Synchronization, Offline Cache & Risk Assessment (`CB_02_01`–`03`, `CB_03_04`–`06`, `NFR 3.2`)

```mermaid
sequenceDiagram
    participant HC as Android Health Connect
    participant App as Flutter Mobile App
    participant SQ as SQLite (>=7d Cache)
    participant API as FastAPI Backend
    participant DB as PostgreSQL + pgvector
    participant FCM as Firebase Cloud Messaging

    App->>HC: Query authorized read-only records (last 24h)
    HC-->>App: Available readings (or empty/missing -> never 0)
    alt Device Offline
        App->>SQ: Queue readings & manual BP locally (synced=0)
        Note over App,SQ: Retains >=7 days; auto-sync target <=30s once online
    else Device Online
        App->>API: Upload wearable batch + manual BP (TLS 1.3 + JWT)
        API->>API: Clean artifacts & normalize cross-brand variance (Pandas/NumPy)
        API->>DB: Persist cleaned HealthMeasurement rows
        API->>DB: Update rolling 30d PersonalBaseline + 1536-dim HealthVectorDocument
        API->>API: Evaluate Risk Engine (SpO2 <95% hard override + Scikit-learn)
        API->>DB: Save RiskAssessment + plain-language explanation
        opt Elevated / High Risk or Stale >6h (passes cooldown)
            API->>DB: Write AlertLog
            API->>FCM: Dispatch push alert to Primary User & Caregiver
        end
        API-->>App: Updated summary, baseline & risk status
    end
```

### Workflow C: AI Virtual Caregiver Consultation & Red-Flag Escalation (`CB_03_07`, `CB_03_09`, `CB_04_01`–`03`)

```mermaid
sequenceDiagram
    actor PU as Primary User (Flutter)
    participant API as FastAPI Backend
    participant Vec as PostgreSQL pgvector
    participant LLM as LangChain / LLM Endpoint
    participant FCM as Firebase Cloud Messaging

    PU->>API: Send English question or optional mood/symptom check-in
    API->>API: Deterministic Red-Flag Screening (chest pain, SOB, fainting, SpO2 <95%)
    alt Red-Flag Detected
        API->>FCM: Dispatch HIGH_EMERGENCY alert to linked Caregiver
        API-->>PU: Halt normal chat -> Urgent 999 / Clinic Emergency Guidance
    else Standard Wellness Query
        API->>Vec: Semantic search over 1536-dim personal 30d HealthVectorDocument
        Vec-->>API: Top-K personal history & symptom context
        API->>LLM: Assemble grounded prompt (30d baseline + Asian norms + safety rules)
        LLM-->>API: Generated wellness guidance
        API->>API: Output safety guardrail check (block diagnosis / Rx / dosage)
        API-->>PU: Stream response (<=3.5s TTFT) + persistent Non-Diagnostic Disclaimer
    end
```

### Workflow D: Caregiver Alerts, View-Only Dashboard & Response (`CB_05_01`–`04`, `CB_03_08`)

```mermaid
sequenceDiagram
    participant Risk as Risk & Alert Engine
    participant DB as PostgreSQL 16
    participant FCM as Firebase Cloud Messaging
    actor CG as Designated Caregiver (React Web)

    Risk->>DB: Check anomaly duration, daily frequency & 4h cooldown
    Risk->>DB: Persist AlertLog (status=PENDING)
    Risk->>FCM: Dispatch push alert to authorized Caregiver
    FCM-->>CG: Mobile/Web push notification
    CG->>DB: Open VIEW-ONLY Dashboard via FastAPI (6 metrics, trends, alerts)
    CG->>Risk: Record approved action (Seeking Help OR Ignore)
    Risk->>DB: Log response actor, timestamp & update consecutiveIgnoreCount
    opt 3 Consecutive Physiological Ignores (excludes Watch-Offline)
        Risk-->>CG: Display Clinic-Intervention Warning Banner
    end
    opt Doctor Consultation Needed
        CG->>Risk: Request 7/14/30-day Clinic Summary PDF
        Risk-->>CG: Return Clinic Summary PDF (with Non-MDA header)
    end
```

---

## 19. Figma Screen and Feature Mapping (`szHSJ6sX8xE5ifVZly0AsO`)

> *Figma is the authoritative UI/UX reference (`FIGMA DESIGN`), not proof of backend implementation. All 15 existing pages were directly inspected via Figma Plugin API.*

| Figma Page | Inspected Key Frames | Role | Purpose & Backend Responsibilities | Use Cases | Edge / Recovery States Represented |
|---|---|---|---|---|---|
| `00 · Cover & System Map` (`0:1`) | Cover & architecture overview | All | High-level project map & actor matrix | Overview | — |
| `01 · Tokens & Components` (`2:2`) | `48:107` (`48:115` Color, `48:213` Controls/Nav, `48:275` 4-State Vital Cards, `48:340` Disclaimers/Dialog/Dark Mode, `48:376` System States) | All | Bound variables (`Primitives`, `Color Light/Dark`, `Spacing`, `Radius`) & reusable UI patterns | All | Empty, Loading, Error, Offline, Calibration, Revoke Modal |
| `02 · Mobile (Flutter Primary User)` (`2:3`) | `M1` Sign-In (`71:9`), `M1b` Onboarding (`71:50`), `M2` Profile (`71:85`), `M2b` HC Sync (`71:161`), `M3` Home (`71:224`), `M3b` Check-In (`73:2`), `M4` Trends (`73:61`), `M5a` AI (`73:167`), `M5b` 999 (`73:240`), `M6` Alerts/Pairing (`73:288`), `M3c` Calibration (`74:2`), `M2c` Denied (`74:99`), `M5c`/`M5d` AI Loading/Offline (`74:157`, `74:212`), `M3d` `390×844` (`74:271`), `M6b` Modals (`87:3`), `M1c` Validation (`87:24`), `M4b` Help (`87:50`) | Primary User | Full Android app (`412×915` & `390×844`): auth, profile dropdown, Health Connect, 6 vitals, 30d trends, Manual BP, optional check-in, AI chat, 999 takeover, alerts, pairing -> maps to Auth, Profile, Telemetry, Baseline, Risk, RAG, Alerts, PDF APIs | `CB_01_01`–`03`, `CB_02_01`–`04`, `CB_03_01`–`09`, `CB_04_01`–`03`, `CB_05_01`–`02`, `04` | 5-try lockout, inverted BP swap, HC denied/missing/stale/offline, Day 12 calibration, AI loading vs. offline retry, Confirm Ignore + 15s Undo, Cancel 999 guard |
| `03 · Web (Caregiver · Clinic PDF · Admin)` (`2:4`) | `W0` Auth/Pairing (`62:10`), `W0c` Tablet `768×900` (`64:2`), `W0b` Mobile Web `390×844` (`64:123`), `W1` Caregiver Overview (`62:79`), `W1b` Laptop `1366×768` (`64:235`), `W2` Alerts (`62:317`), `W3` Clinic PDF (`63:2`), `W4` Admin Console (`63:187`), `WebEdgeStatesColumn` (`75:13`: `W2b`, `W4b`, `W0d`, `W0e`), `WebModalsAndTooltipsCol` (`80:42`: `W2c`, `W4c`) | Caregiver & Admin | Zero-PHI pre-auth pairing, strictly `VIEW_ONLY` Caregiver overview/trends/alerts/responses across 4 viewports, single-page Clinic PDF, and Zero-PHI Admin Console -> maps to Caregiver Read-Only APIs, Alert Response API, PDF Service, Admin Ops/Audit APIs | `CB_01_01`, `03`, `04`, `CB_03_01`–`03`, `05`, `06`, `08`, `09`, `CB_05_01`–`04` | Expired pairing code, zero-match `Clear Filters` (`W2b`), Caregiver Revoked Zero-PHI (`W0d`) vs. Offline (`W0e`), Admin unverified ticket block (`W4b`), role-scoped shortcuts (`W2c`/`W4c`) |
| `04 · Smartwatch Link` (`2:5`) | `53:140` (`53:148` 4-brand HC bridge & `272×272` circular wrist mirrors) | Primary User | Health Connect wearable bridge & mirrored watch risk/stale alerts (`48dp`, `10dp` gap, `Hold to Ignore` + Step 2 fallback) | `CB_02_01`, `02`, `CB_05_01`, `04` | Watch `Battery 9%` low-battery stale state, 2-step ignore fallback |
| `05 · Shaders Showcase` (`2:6`) | Visual shader studies | Reference | Exploratory WebGPU prototype shaders (`CareBeacon Vital Aura`, `Clinical Frosted Glass`) | Reference only | — |
| `Page 01`–`Page 07` (`97:2`–`97:8`) | Traceability Matrix, Android/Caregiver/Admin/Health Connect/End-to-End 6-Layer System Flows & Exception States | All | System architecture, decision gates, and edge-case documentation boards | All 24 UCs | Full exception & recovery flow branches |
| `Page 08 — Final Clickable Prototype` (`97:9`) | 27 interactive frames (`A1`–`A14`, `HC1`/`HC3`–`HC5`, `C1`–`C6`, `AD1`–`AD3`), 80 `ON_CLICK -> NAVIGATE` links, 4 starting points | All | End-to-end interactive demo prototype (27/27 reachable, 0 dead ends) | All 24 UCs | Interactive denied/missing/offline/revoked/unverified branches |
| `Page 09 — Low-Fidelity Wireframes (FYP Panel)` (`115:2`) | 36 grayscale wireframes (`W-A01`–`18`, `W-HC01`–`08`, `W-C01`–`06`, `W-AD01`–`04`) + 17 exception cards (`E01`–`E17`) + 24 UC traceability table | All | Academic low-fidelity grayscale deliverable for FYP evaluation panel | All 24 UCs | All 17 structured 4-part error/empty/exception recovery states |

---

## 20. Use Case Traceability Matrix (All 24 Approved Use Cases)

Every approved use case from `PROJECT_DESIGN_303808.pdf` (Table 1 & Table 4) appears **exactly once** below.

| UC ID | Approved Function | Prio | Subsystem | Interface / App | Backend Module | Domain Entities | Figma Verification | Implementation Status |
|---|---|---|---|---|---|---|---|---|
| `CB_01_01` | Register & Authenticate Account | M | Sub 1 | Mobile, Web Caregiver, Web Admin | Auth & RBAC (`bcrypt` + JWT) | `User`, `AuditLog` | `M1`, `W0`, `A1–A3`, `C1`, `AD1`, `W-A01–03` | Mobile UI + demo/live auth stub `IMPLEMENTED`; Backend `PLANNED / UNVERIFIED` |
| `CB_01_02` | Manage Health Profile Dropdown | M | Sub 1 | Mobile | Health Profile (AES-256) | `User`, `HealthProfile` | `M2`, `A5`, `W-A04` | Mobile UI (`None`/`Diabetes Mellitus`/`Hypertension`/`Dyslipidemia`) `IMPLEMENTED`; Backend `PLANNED / UNVERIFIED` |
| `CB_01_03` | Manage View-Only Caregiver Access | M | Sub 1 | Mobile, Web Caregiver | Pairing & RBAC | `User`, `CaregiverLink`, `AuditLog` | `M6`, `W0`, `W0d`, `C2`, `C6`, `W-A16`, `W-C01–02` | Mobile UI (6-digit 15m code + revoke confirm) `IMPLEMENTED`; Web & Backend `PLANNED / UNVERIFIED` |
| `CB_01_04` | Monitor Uptime & Audit Logs (No PHI) | D | Sub 1 | Web Admin | Admin Ops & Audit | `AuditLog`, `User` | `W4`, `W4b`, `W4c`, `AD1–AD3`, `W-AD01–04` | `FIGMA DESIGN` · `PLANNED / UNVERIFIED` |
| `CB_02_01` | Sync Wearable Data & Manual BP Entry | M | Sub 2 | Mobile | Telemetry Ingestion | `HealthMeasurement` | `M2b`, `A6`, `A8`, `HC1`, `W-A06/10/11`, `W-HC01–04` | Mobile `HealthConnectService` + `ManualBpScreen` + SQLite `manual_bp` `IMPLEMENTED`; Live watch test & Backend `PLANNED / UNVERIFIED` |
| `CB_02_02` | Clean Artifacts & Alert Stale Data | M | Sub 2 | Mobile, Web Caregiver | Preprocessing & Alert Dispatcher | `HealthMeasurement`, `AlertLog` | `M2c`, `W1`, `W2`, `HC3–HC4`, `W-HC04–08` | Mobile missing/stale UI states `IMPLEMENTED`; Pandas/NumPy cleaner & stale FCM `PLANNED / UNVERIFIED` |
| `CB_02_03` | Compute & Recalibrate 1-Month Baseline | M | Sub 2 | Mobile, Web Caregiver | Adaptive Baseline Engine | `HealthMeasurement`, `PersonalBaseline` | `M3c`, `M4`, `W1`, `W2c`, `W-A08`, `W-C04` | Mobile calibration & baseline card UI `IMPLEMENTED`; 30d computation & `recalibratePostIllness()` `PLANNED / UNVERIFIED` |
| `CB_02_04` | Ingest Optional ECG Rhythm Data | O | Sub 2 | Mobile, Web Caregiver (PDF) | Telemetry Ingestion (Optional) | `HealthMeasurement` | `M2b`, `W3`, `Page 05`, `W-A06`, `W-HC02–04` | **OPTIONAL / FUTURE**: Isolated as non-mandatory `Not 12-Lead` UI disclosure; hardware ingestion `PLANNED / UNVERIFIED` |
| `CB_03_01` | View Daily Health Summary (6 Metrics) | M | Sub 3 | Mobile, Web Caregiver | Health Summary API | `HealthMeasurement`, `RiskAssessment` | `M3`, `M3d`, `W1`, `W1b`, `W0b`, `W0c`, `W-A07`, `W-C03` | Mobile 6-metric responsive grid `IMPLEMENTED`; Web & live API `PLANNED / UNVERIFIED` |
| `CB_03_02` | View Daily/Weekly/Monthly Trends vs. Baseline | M | Sub 3 | Mobile, Web Caregiver | Trends & Baseline API | `HealthMeasurement`, `PersonalBaseline` | `M4`, `W1`, `W1b`, `W0c`, `W-A09`, `W-C04` | Mobile `HealthTrendsScreen` + `HealthTrendChart` (`null ≠ 0`) `IMPLEMENTED`; Web Recharts & API `PLANNED / UNVERIFIED` |
| `CB_03_03` | Display Hardware & Non-MDA Sensor Disclaimer | M | Sub 3 | Mobile, Web Caregiver | Auth Consent + Reporting | `User`, `ClinicalSummaryReport` | `M1b`, `M2b`, `M3`, `W0`, `W3`, `W-A05` | Mobile `DisclaimersScreen`, `SafetyWarningCard`, PDF header `IMPLEMENTED`; Web & DB timestamp `PLANNED / UNVERIFIED` |
| `CB_03_04` | Detect Anomalies (Duration & Alert Frequency) | M | Sub 3 | Mobile, Web Caregiver | Risk Classification Engine | `HealthMeasurement`, `PersonalBaseline`, `RiskAssessment` | `M3`, `M6`, `W1`, `W2`, `Page 06`, `W-A07/15` | Mobile display UI `IMPLEMENTED`; Backend Scikit-learn/multi-indicator detector `PLANNED / UNVERIFIED` |
| `CB_03_05` | Classify Risk (Fit / Unfit / Emergency) | M | Sub 3 | Mobile, Web Caregiver | Risk Classification Engine (`SpO2 < 95%` override) | `RiskAssessment` | `M3`, `M3c`, `M5b`, `W1`, `W2`, `W-A07/14` | Mobile `RiskStatusBanner` & 3-tier `HealthStatusBadge` `IMPLEMENTED`; Backend classifier `PLANNED / UNVERIFIED` |
| `CB_03_06` | Generate Plain-Language Risk Explanation | M | Sub 3 | Mobile, Web Caregiver | Risk Classification Engine | `RiskAssessment` | `M3`, `M6`, `W1`, `W2`, `W-A07/15`, `W-C03/05` | Mobile rationale rendering `IMPLEMENTED`; Backend generator `PLANNED / UNVERIFIED` |
| `CB_03_07` | Log Optional Mood & Symptoms Check-In | D | Sub 3 | Mobile | Check-In & RAG Indexing | `SymptomMoodCheckIn`, `HealthVectorDocument` | `M3b`, `A9`, `W-A12` | Mobile optional `DailyCheckInScreen` (`Skip` + red-flag screen) `IMPLEMENTED`; Backend persistence `PLANNED / UNVERIFIED` |
| `CB_03_08` | Export Clinic Summary Report (PDF) | O | Sub 3 | Mobile, Web Caregiver | Reporting Service / Client PDF | `ClinicalSummaryReport`, `HealthMeasurement`, `PersonalBaseline`, `AlertLog` | `M4`, `A14`, `W3`, `C5`, `W-A17`, `W-C06` | Mobile client-side A4 PDF (`ClinicPdfService`) `IMPLEMENTED`; Web PDF & backend report storage `PLANNED / UNVERIFIED` |
| `CB_03_09` | Display Non-Diagnostic AI Usage Disclaimer | M | Sub 3 | Mobile, Web Caregiver | Auth Consent + RAG Guardrails | `User` | `M1b`, `M3`, `M5a`, `W0`, `W1`, `W-A05/13` | Mobile `AIDisclaimerBanner` & onboarding gate `IMPLEMENTED`; Web & DB timestamp `PLANNED / UNVERIFIED` |
| `CB_04_01` | Consult AI Virtual Caregiver (Asian Context) | M | Sub 4 | Mobile | RAG Virtual Caregiver (`pgvector` + LangChain/LLM) | `HealthVectorDocument`, `HealthProfile`, `SymptomMoodCheckIn` | `M5a`, `M5c`, `M5d`, `A11`, `W-A13` | Mobile `AiCaregiverScreen` + `/api/v1/ai/chat` stub + demo preview `IMPLEMENTED`; Live RAG backend `PLANNED / UNVERIFIED` |
| `CB_04_02` | Enforce Clinical Safety Guardrails | M | Sub 4 | Mobile | RAG Guardrails Module | `HealthVectorDocument` | `M5a`, `Page 02`, `Page 06`, `W-A13` | Client demo guardrail copy `IMPLEMENTED`; Live LLM prompt & output safety filter `PLANNED / UNVERIFIED` |
| `CB_04_03` | Escalate Red-Flag Emergency (999 / Clinic) | M | Sub 4 | Mobile, Web Caregiver | Red-Flag Pre-Screen & Alert Dispatcher | `SymptomMoodCheckIn`, `AlertLog` | `M3b`, `M5a`, `M5b`, `M6b`, `A12`, `W-A14` | Mobile keyword pre-screen + `Emergency999Screen` (`tel:999` + Safe Cancel confirm) `IMPLEMENTED`; Server escalation & caregiver FCM `PLANNED / UNVERIFIED` |
| `CB_05_01` | Dispatch Health Risk Alert | M | Sub 5 | Mobile, Watch Mirror, Web Caregiver | Alert & FCM Dispatcher | `RiskAssessment`, `AlertLog`, `CaregiverLink` | `M6`, `W1`, `W2`, `04·Watch`, `W-A15`, `W-C05` | `FIGMA DESIGN` · `PLANNED / UNVERIFIED` (FCM not yet integrated) |
| `CB_05_02` | Prioritize by Duration, Frequency & Fatigue | D | Sub 5 | Mobile, Web Caregiver | Alert Prioritization & Cooldown | `RiskAssessment`, `AlertLog` | `M6`, `W2`, `Page 06`, `W-A15`, `W-C05` | Mobile cooldown display `IMPLEMENTED`; Backend cooldown scheduler `PLANNED / UNVERIFIED` |
| `CB_05_03` | View Caregiver Web Dashboard (View-Only) | M | Sub 5 | Web Caregiver | Caregiver Read-Only APIs | `CaregiverLink`, `HealthMeasurement`, `PersonalBaseline`, `RiskAssessment`, `AlertLog` | `W1`, `W1b`, `W0b`, `W0c`, `C3`, `W-C03–04` | `FIGMA DESIGN` · `PLANNED / UNVERIFIED` (no `web/` repo yet) |
| `CB_05_04` | Respond to Alert (Seeking Help / Ignore) | D | Sub 5 | Mobile, Watch Mirror, Web Caregiver | Alert Response Service | `AlertLog`, `CaregiverLink` | `M6`, `M6b`, `W1`, `W2`, `W2c`, `W-A15`, `W-C05` | Mobile Confirm Ignore + 15s Undo + 3-Ignore banner (excluding stale) `IMPLEMENTED`; Web & Backend persistence `PLANNED / UNVERIFIED` |

---

## 21. Non-Functional Requirements (`PROJECT_DESIGN_303808.pdf` Table 2)

| NFR ID | Prio | Approved Target | Architectural Support | Verification Status |
|---|---|---|---|---|
| **NFR 1.1** | M | Standard metric, baseline & dashboard API `<= 2.0 s` | Indexed PostgreSQL queries, precomputed 30d `PersonalBaseline`, compact JSON payloads | `PLANNED / UNVERIFIED` (requires live FastAPI load test) |
| **NFR 1.2** | M | RAG AI response begins streaming `<= 3.5 s` | Server-Sent Events (SSE) streaming, `pgvector` HNSW/IVFFlat index on daily summaries, deterministic fast red-flag bypass | `PLANNED / UNVERIFIED` (requires live LLM streaming TTFT benchmark) |
| **NFR 2.1** | M | TLS 1.3 in transit, AES-256 at rest, `bcrypt` passwords | Reverse-proxy TLS 1.3, encrypted DB storage + profile columns, `bcrypt` hashing | `PLANNED / UNVERIFIED` (requires backend security audit) |
| **NFR 2.2** | M | RBAC, strict `VIEW_ONLY` caregiver, Zero-PHI admin, JWT, Malaysia PDPA | Server-side FastAPI role/link guards, isolated non-PHI admin tables, instant revocation & cache purge | `PLANNED / UNVERIFIED` (visual separation verified in Figma; requires live RBAC penetration tests) |
| **NFR 3.1** | M | `>= 99.5%` backend/PostgreSQL availability & 30d retention | Managed PostgreSQL backups, health-check endpoints monitored via Admin Ops console | `PLANNED / UNVERIFIED` |
| **NFR 3.2** | M | `>= 7 days` mobile SQLite offline cache; auto-sync `<= 30 s` online | `LocalTelemetryCacheService` (`sqflite` tables `manual_bp`, `telemetry_queue`) + planned connectivity listener | **Partially `IMPLEMENTED`** (SQLite tables & Manual BP storage exist; auto-sync worker & 30s reconnect benchmark `PLANNED / UNVERIFIED`) |
| **NFR 4.1** | M | WCAG 2.1 Level AA contrast, legible typography, large touch targets | *Quiet Clinical Confidence* palette (`16.4:1` / `6.8:1`), `Atkinson Hyperlegible`, `>= 14px` floor, `>= 48dp` mobile / `>= 44px` web, icon+label badges | **Static `40/40` Verified in Figma + Headless Flutter Tests**; Runtime TalkBack, `200%` text scaling, Dark Mode & Web keyboard traversal `PLANNED / UNVERIFIED` |
| **NFR 4.2** | M | Plain-language copy & cross-brand Health Connect normalization | Jargon-free English templates + `HealthConnectService` + backend Pandas/NumPy normalizer | Copy verified in Figma/Mobile; multi-brand runtime normalization `PLANNED / UNVERIFIED` |
| **NFR 5.1** | D | Concurrent monitoring for `>= 500` active primary users | Async FastAPI (`uvicorn`), PostgreSQL connection pooling, `pgvector` indexing | `PLANNED / UNVERIFIED` (requires 500-VU load benchmark) |

---

## 22. Error Handling and Offline Behavior

- **Authentication & Authorization:** Generic inline invalid-login feedback (prevents account enumeration), 5-attempt temporary lockout, JWT expiration re-auth modal preserving offline local cache, invalid/expired 15-min pairing code rejection keeping Zero-PHI pre-auth lock, and Caregiver revocation purging cached patient data (`W0d`).
- **Health Connect & Wearable Exceptions:** Honest detection of Health Connect unavailable (`API < 28` or uninstalled), permission denied (`PermissionDeniedState` + settings/retry), missing/unsupported metrics (`Unavailable` / `—`, never `0`, with `MissingDataCard` clarifying *missing data ≠ health decline*), and stale watch sync (`> 6h` or battery `< 10%`) separated from clinical deterioration.
- **Offline & Service Unavailability:** Local SQLite queues manual BP and telemetry (`OfflineState` showing `X of 7 Days Cached Locally`); AI network failure preserves the drafted prompt with one-tap `Retry Message` while keeping the `48dp` **`Call 999`** escalation path reachable offline; Web alert/audit filters expose `Clear All Filters` on zero-match states (`W2b`).

---

## 23. Current Implementation Status (Verified `2026-12-17`)

| Component | Status | Concrete Workspace Evidence |
|---|---|---|
| **Figma Prototype (`szHSJ6sX8xE5ifVZly0AsO`)** | `FIGMA DESIGN` (Complete) | 15 pages (`00`–`05`, `Page 01`–`Page 09`): certified `v11` `40/40` static spec (Mobile & Web), 27-frame clickable prototype (80 links), and 36-screen grayscale Low-Fi FYP panel wireframes |
| **Flutter Android Mobile (`mobile/`)** | `IMPLEMENTED` (UI, Local Services & Debug APK; Live Backend Pending) | 16 screens, 25+ reusable widgets, `CareBeaconTheme` + `textSelectionTheme`, `GoRouter`, `HealthConnectService` (`health 13.3.2`), SQLite `LocalTelemetryCacheService`, real A4 `ClinicPdfService`, `dart analyze` (`0` errors/warnings), `11/11` widget/responsive/PDF tests, `7/7` `412×915` goldens, compiled `app-debug.apk` (`minSdk 28`). Runs in labeled Demo Mode until `API_BASE_URL` is provided. |
| **React Web Caregiver & Admin (`web/`)** | `PLANNED / UNVERIFIED` | No web folder or `package.json` exists in `D:\codingProject\FYP2` yet |
| **Python FastAPI Backend (`backend/`)** | `PLANNED / UNVERIFIED` | No backend folder, `requirements.txt`, `pyproject.toml`, or API implementation exists yet |
| **PostgreSQL 16 + `pgvector` Database** | `PLANNED / UNVERIFIED` | No SQL schema, migrations, or RLS policies exist yet |
| **Firebase Cloud Messaging (FCM)** | `PLANNED / UNVERIFIED` | Not yet configured or added to `mobile/pubspec.yaml` |
| **Hosting / Deployment / CI-CD** | `NOT YET DECIDED` | No Dockerfile, cloud manifest, or deployment pipeline exists yet |
| **Agent Standards & Rules** | `IMPLEMENTED` | `AGENTS.md`, `.agents/rules/carebeacon-frontend-standard.md`, `.agents/skills/carebeacon-frontend-standard/` (`SKILL.md` + 4 references + examples), `docs/design-quality/` |

---

## 24. Known Gaps, Decisions, and Unverified Items

### Documented Discrepancies Across Sources
1. **PDF Location & Missing PDF Prototype:** The approved PDF sits at `D:\codingProject\FYP2\documents\PROJECT_DESIGN_303808.pdf` (not root). Section 3.0 (p. 6) claims an initial interface prototype appears at the end of Section 3, but Pages 36–39 contain only Table 5 and approval signature sheets — the real visual prototype lives in Figma `szHSJ6sX8xE5ifVZly0AsO`.
2. **Backend/RAG Stack Divergence (PDF vs. Earlier Planning Blueprint):** `PROJECT_DESIGN_303808.pdf` specifies Python FastAPI + PostgreSQL 16/`pgvector` + **LangChain** + React. An earlier planning document (`carebeacon_architecture_and_figma_plan.md`) proposed Supabase + Next.js + direct Gemini RAG (no LangChain) + a 3-endpoint FastAPI ML service. **Decision required before starting `backend/` and `web/`** to lock one implementation path while preserving all 24 use cases.
3. **Target Audience Wording:** PDF uses older-adult-focused phrasing; current operational scope targets **general adult users** while keeping WCAG 2.1 AA high-legibility and `48dp` touch targets intact.
4. **Wearable Brand & Sensor Constraints:** PDF lists `Apple, Huawei, Garmin` under Android Health Connect, but **Apple Watch cannot sync via Android Health Connect** (iOS/HealthKit only). Additionally, core Android Health Connect does not natively expose `Stress Score` or watch `battery_pct`; these require vendor bridges or honest `Unavailable` fallbacks.
5. **Embedding Dimension & LLM Model (`1536`-dim):** PDF Table 5 specifies `1536`-dimensional embeddings for `HealthVectorDocument`, but no LLM or embedding model has been selected or implemented in code yet.
6. **Legacy Figma Text Styles vs. Certified v11 / Flutter Fonts:** Early Figma text styles reference `Public Sans`/`JetBrains Mono`; certified v11 screens and Flutter `CareBeaconTheme` use `Source Serif 4`, `Atkinson Hyperlegible`, and `IBM Plex Mono`.

### Open Engineering & Verification Gaps
- Build `backend/` (FastAPI + PostgreSQL 16 + `pgvector` + Pandas/NumPy/Scikit-learn + RAG + JWT/`bcrypt` + FCM + Audit Logs).
- Build `web/` (React Caregiver View-Only Dashboard + Recharts + Clinic PDF + Zero-PHI Admin Console).
- Wire `mobile/` from Demo Mode to live FastAPI endpoints, implement `telemetry_queue` background sync (`<= 30s` reconnect per NFR 3.2), add `firebase_messaging`, and add `CareBeaconTheme.dark()`.
- Execute live runtime QA on `Pixel_9_Pro_XL` AVD / physical Android 9+ device (`integration_test/app_test.dart`, real Health Connect OAuth, TalkBack, `200%` font scaling, `tel:999`) and live Web QA (`:focus-visible`, `@media print`, RBAC/Zero-PHI penetration tests).
- Decide hosting/deployment platform (`NOT YET DECIDED`).
- Optional: Execute remaining 6 `/flutter-improve-design` polish plans in `docs/improvements/design/implementation-plans/` (`selection-color.md` is already applied).

---

## 25. Instructions for Future AI Agents

1. **Read First:** Read `AGENTS.md` and this `SYSTEM_ARCHITECTURE.md` before planning or coding any CareBeacon task.
2. **Verify Reality Before Claiming:** Inspect actual workspace files (`mobile/`, future `backend/`/`web/`) before stating a feature, API, or table is implemented.
3. **Respect the Hierarchy:** `PROJECT_DESIGN_303808.pdf` governs approved scope/requirements; Figma `szHSJ6sX8xE5ifVZly0AsO` governs UI/UX; source code governs current implementation truth.
4. **Frontend Standard:** For any mobile, watch, or web UI work, activate `.agents/skills/carebeacon-frontend-standard/SKILL.md` and apply `/flutter-ui-essentials` on Flutter edits.
5. **Protect Boundaries:** Never remove dual disclaimers, never allow caregivers to edit patient data, never expose PHI to System Administrators, never add a Doctor Portal, and never let an LLM override deterministic clinical risk rules (`SpO2 < 95%` -> High Risk).
6. **Keep Architecture FYP-Sized:** Do not introduce unnecessary microservices, message brokers, or unapproved third-party services.
7. **Flag Conflicts & Keep Docs Current:** If a user request conflicts with an approved requirement or architectural constraint here, explain the conflict and confirm before changing scope. Update this file whenever an approved architectural change is implemented.

---

## 26. Architecture Change Log

| Date | Version | Summary of Change | Author / Evidence |
|---|---|---|---|
| `2026-12-17` | `v1.0` | Initial master `SYSTEM_ARCHITECTURE.md` created from full audit of `documents/PROJECT_DESIGN_303808.pdf` (39 pp.), Figma `szHSJ6sX8xE5ifVZly0AsO` (15 pages), and workspace `mobile/` Flutter codebase. Recorded all 24 use cases, 11 domain entities, 4 sequence workflows, actual resolved `pubspec.lock` versions, discrepancies, and unverified runtime/backend gaps. | Verified against workspace & Figma |
