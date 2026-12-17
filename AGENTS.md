---
description: Workspace rules enforcing the CareBeacon approved Figma design system, Flutter UI standards, Impeccable 40/40 quality benchmark, and healthcare safety boundaries.
---

# CareBeacon Workspace Rules (`AGENTS.md`)

### Mandatory CareBeacon Project Context

Before planning, reviewing, or executing any CareBeacon task:

1. **Read `SYSTEM_ARCHITECTURE.md` First:** Always read `SYSTEM_ARCHITECTURE.md` at the repository root before planning or executing a CareBeacon task.
2. **Understand Architecture & Boundaries:** Understand the project scope, technology stack, user roles, 24 approved use cases (`CB_01_01`–`CB_05_04`), and security/privacy boundaries before proposing changes.
3. **Follow the Source-of-Truth Hierarchy:** Treat `documents/PROJECT_DESIGN_303808.pdf` as the authoritative functional reference and Figma `CareBeacon — Prototype (Mobile · Web · Health Connect)` (`szHSJ6sX8xE5ifVZly0AsO`) as the authoritative visual reference.
4. **Inspect Code Before Claiming:** Inspect actual workspace source code (`mobile/`, and future `web/` / `backend/` folders) before claiming a feature, API, or database entity exists or modifying architecture.
5. **Do Not Invent Specs:** Do not invent APIs, database fields, features, clinical thresholds, or user roles (no separate Doctor Portal).
6. **Protect Approved Functionality:** Do not change or remove approved functionality without explicit user approval.
7. **Preserve Design System & Figma Direction:** Preserve the existing *Quiet Clinical Confidence* design system and Figma implementation direction.
8. **Follow Documented Architecture:** Follow the documented frontend and backend architecture (cohesive FYP-sized modular FastAPI backend, MVVM+Repository Flutter mobile app, strictly view-only React caregiver dashboard).
9. **Maintain Strict Privacy Boundaries:** Enforce strictly `VIEW_ONLY` Caregiver permissions (excluding approved `Seeking Help` / `Ignore` alert actions and Clinic PDF export) and strict `Zero-PHI` System Administrator separation.
10. **Keep `SYSTEM_ARCHITECTURE.md` Up to Date:** Update `SYSTEM_ARCHITECTURE.md` whenever an approved architectural change or major implementation milestone is completed.
11. **Flag Conflicts Before Scope Changes:** When a request conflicts with `SYSTEM_ARCHITECTURE.md` or `documents/PROJECT_DESIGN_303808.pdf`, explain the conflict and ask for approval before making any scope-changing modification.

---

### Frontend Design, Flutter & Impeccable Quality Rules

1. **Consult Skill First:** Always load and follow `.agents/skills/carebeacon-frontend-standard/SKILL.md` (`carebeacon-frontend-standard`) before creating, modifying, or reviewing any CareBeacon Mobile (Flutter) or Web frontend UI.
2. **Figma as Visual Source of Truth:** Match layouts, hierarchy, states, and responsive breakpoints (`412×915`, `390×844` Mobile; `1440×900`, `1366×768`, `768×900`, `390×844` Web; `272×272` Watch) to Figma file `CareBeacon — Prototype (Mobile · Web · Health Connect)` (`szHSJ6sX8xE5ifVZly0AsO`), and functional requirements to `documents/PROJECT_DESIGN_303808.pdf`.
3. **Impeccable 40/40 Quality Benchmark:** Use `docs/design-quality/approved-design-baseline.md`, `docs/design-quality/evaluation-evidence.md`, and `.agents/skills/carebeacon-frontend-standard/references/impeccable-40-checklist.md` as the UX evaluation benchmark (`H1`–`H10`, `40` points).
4. **Reuse Approved Components:** Reuse existing widgets in `mobile/lib/core/widgets/` (`VitalMetricCard`, `RiskStatusBanner`, `HealthStatusBadge`, `PersonalBaselineCard`, `HealthTrendChart`, `HealthConnectStatusCard`, `CareBeaconButton`, `CareBeaconTextField`, `CaregiverChatBubble`, `AIDisclaimerBanner`, `SafetyWarningCard`, `EmergencyGuidanceCard`, and standardized state cards) before creating new UI components.
5. **Preserve Design Tokens:** Import colours, spacing, radii, and typography strictly from `mobile/lib/core/theme/carebeacon_tokens.dart` and `carebeacon_theme.dart` (*Quiet Clinical Confidence*: `#F6F8F7` canvas, `#FFFFFF` surface, `#0B4F4A` pine, `Source Serif 4`, `Atkinson Hyperlegible`, `IBM Plex Mono`, `>= 14px` body floor, `>= 48dp` mobile / `>= 44px` web touch targets).
6. **No Arbitrary Styling:** Do not introduce unapproved colours, gradients, heavy drop shadows, glassmorphism, "boxitis" nested outlines, or unrelated design templates.
7. **Apply `/flutter-ui-essentials`:** Always apply `.agents/skills/flutter-ui-essentials` rules (`BottomPadding`, `Scrollbar`, `StringX`/`DateTimeX`/`NumX`, `BetterNetworkImage`, `AutofillGroup`, `FocusManager.instance.primaryFocus?.unfocus()`, `HitTestBehavior.opaque`) on every Flutter UI change.
8. **Run Impeccable Critique:** Evaluate modified screens against all 10 Nielsen heuristics (`P0`–`P3`) and verify with `dart analyze`, tests, and screenshots/goldens. Respect `/flutter-improve-design` audit-only restrictions when running it.
9. **Honest 40/40 Reporting:** Never claim `40 / 40` without full evidence across static layout, interactions, tests, and runtime checks (`TalkBack`, `200%` text scaling, Dark Mode, live Health Connect, Web keyboard/print/RBAC). Always separate static verification from unverified runtime checks.
10. **Preserve Clinical Safety, Accessibility & Privacy:** Keep 3 risk tiers (`Low · Fit`, `Moderate · Unfit`, `High · Emergency` on `SpO2 < 95%`), 6 daily metrics (Manual Cuff BP distinct from watch; optional ECG non-mandatory/`Not 12-Lead`), missing data `Unavailable` (`—` ≠ `0`), Malaysia Non-MDA (`KKM/SIRIM`) & Non-Diagnostic AI disclaimers, `999` emergency takeover, Caregiver `VIEW_ONLY` access, Admin `Zero-PHI` separation, and **no separate doctor portal**.
