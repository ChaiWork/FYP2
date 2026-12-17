---
target: CareBeacon Figma Prototype (szHSJ6sX8xE5ifVZly0AsO)
total_score: 14
max_score: 40
na_heuristics: 
p0_count: 3
p1_count: 3
target_identity: "url:https://www.figma.com/design/szHSJ6sX8xE5ifVZly0AsO"
timestamp: 2026-12-13T07-45-04Z
slug: www-figma-com-design-szhsj6sx8xe5ifvzly0aso
---
Method: dual-agent (A: 327e5634-6855-4178-a3c2-0681ef5313d7 · B: 7160cf4e-e868-48bc-ae44-bdef7d808aa9)

# CareBeacon — Senior Healthcare UI/UX Design Critique

## Design Health Score (14 / 40 · Overall Quality: 3.5 / 10 — Poor)

| # | Heuristic | Score | Key Issue |
|---|---|---|---|
| 1 | Visibility of System Status | 2 | Mobile Home (`M3`) omits last watch sync time & battery; `M1` falsely displays `Health Connect Active` pre-auth; no RAG streaming (`<3.5s`), 7-day offline cache sync, or Day 1–29 baseline calibration states; `W1`–`W3` badge says `Alert Log (2)` vs `1` pending alert on `W2`. |
| 2 | Match System / Real World | 1 | `VitalCard` colors abnormal elevated readings (`94 bpm +18`, `144/90 mmHg`, `Stress 68`, `Sleep 4.8h`) in Safe Fit Green (`#157F4D`); internal SRS codes (`CB_04_03`, `CB_02_01`) and dev plumbing (`SQLite Cache`, `AES-256`, `API 28+`, `Recharts`, `VIEW_ONLY`) leak into patient/family copy (violating NFR 4.2). |
| 3 | User Control and Freedom | 1 | `M2` (Profile & Health Connect) is unreachable from `M3` Home and lacks a Back arrow; no Undo/Confirmation on high-stakes `Ignore` (`SpO₂ 93%`) or `Revoke Caregiver Access`; no Sign Out or Monitored Person switcher on Web. |
| 4 | Consistency and Standards | 2 | Mobile `BottomNav` lacks icons and floats at different Y-heights (`y≈640–840`) on `M2`–`M6`; contradictory live patient states across screens (`M3`/`W1` Moderate `SpO₂ 97%` vs `M6`/`W2` Pending High `SpO₂ 93%`); `Admin (No-PHI)` leaked into Caregiver sidebar (`W1`–`W3`). |
| 5 | Error Prevention | 1 | `M1` places Sign-In buttons above mandatory safety disclaimers with a pre-checked box; `M4` BP entry lacks physiological bounds validation; `04 · Watch` places tiny `28dp` `[Seek Help]` and `[Ignore]` pills `6dp` apart near a curved bezel. |
| 6 | Recognition Rather Than Recall | 2 | Iconless navigation on Mobile and Web; `M6` pairing code `CB-849-210` lacks Copy/Share buttons; `M4` and `W1` trend charts have zero X/Y axis numbers, units, or legends; `W2` hides which actor clicked `Ignore (#1–#3)`. |
| 7 | Flexibility and Efficiency | 1 | `M5` lacks a chat text input/mic bar; `M4`/`W1` charts cannot switch across the 6 metrics; `W1` lacks `Daily/Weekly/Monthly` toggles; `M3` BP tile does not link to BP entry; `W2`/`W4` tables have zero filters or date pickers. |
| 8 | Aesthetic and Minimalist Design | 2 | Warm Alabaster & Deep Teal palette is calm and clinical, but undercut by nested cards (`M2`, `M6`, `04 · Watch`), banned ALL-CAPS eyebrow kickers, flat 6-across KPI strips (`W1`), and 250–400px of dead canvas on `M2`, `W2`–`W4`. |
| 9 | Error Recovery | 0 | Zero validation, empty, offline, revoked-permission, expired-code, or clinical-guardrail refusal states designed across all 10 screens, plus missing Admin account-unlock flow (`CB_01_04`). |
| 10 | Help and Documentation | 2 | Dual safety disclaimers (`CB_03_03`, `CB_03_09`) and plain-language risk prose are clear, but `M3` omits mandatory `CB_03_03`, and older adults get zero inline help for baseline bands, cuff BP posture, or sync recovery. |
| **Total** | | **14/40** | **Poor (35% · 3.5/10) — Major UX, accessibility & functional completion overhaul required** |

## Design Specificity Verdict
- **LLM Assessment:** Architectural wireframe wearing a clinical color coat (~35% CareBeacon-authored around plain-language baseline deltas, 3-strike ignore escalation, and the 1-page Malaysian MDA clinic sheet; ~65% SRS checklist shorthand, unbuilt interactive inputs, green-painted abnormal vitals, axis-free sparklines, nested cards, and banned eyebrow kickers).
- **Deterministic Scan (`impeccable detect` + Figma Mechanical Audit):** `impeccable detect --json "D:\codingProject\FYP2"` returned `[]` (exit `0`) because zero web/mobile source code exists on disk yet (live browser overlay skipped—target is Figma file `szHSJ6sX8xE5ifVZly0AsO`). Mechanical Figma inspection uncovered: (1) **catastrophic Dark-mode contrast failures** (`1.05:1` on `unfit-bg`, `1.15:1` on `emergency-bg`, `2.91:1` on `Call Emergency 999`, `1.07:1` across `207` un-cleared `#FFFFFF` wrapper frames); (2) **Light & Dark UI border contrast failure** (`#D9E2DD` on `#FFFFFF` = `1.32:1 < 3.0:1`); (3) **87.0% (`60/69`) touch-target failures** (`<48dp` mobile/watch, `<44px` web, `6px` web nav gap); and (4) **79.2% Mobile / 83.4% Web text set at `12–13px`**, violating NFR 4.1 elderly legibility.

## Priority Issues (P0–P2)
- **[P0] Missing Interactive Inputs Across Core Workflows (`CB_01_01`–`CB_01_04`, `CB_03_07`, `CB_04_01`):** Missing chat input/send bar (`M5`), uneditable profile text with no Save CTA (`M2`), missing free-text mood input (`M5`), missing Web Login & Pairing-Code Entry flow (`W1`–`W3`), and missing Admin filters & Account Recovery UI (`W4`).
- **[P0] False-Safe Green Clinical Signaling & Missing Mandatory Non-MDA Disclaimer on Home (`CB_03_01`, `CB_03_03`):** Single-variant `VitalCard` paints elevated `94 bpm (+18)`, `144/90 mmHg`, `Stress 68`, and `Sleep 4.8h` in Fit Green (`#157F4D`), while `M3` and `W1` omit mandatory `CB_03_03` hardware warnings.
- **[P0] Broken Navigation, Floating Mid-Screen Tab Bar & Caregiver-to-Admin RBAC Leak:** Mobile `BottomNav` lacks icons and shifts Y-position per screen (`M2`–`M6`); `M2` is unreachable from `M3`; Caregiver sidebar (`W1`–`W3`) exposes `Admin (No-PHI)`.
- **[P1] Severe Geriatric Accessibility & Dark-Mode Token Breakage (NFR 4.1):** `79.2%` Mobile / `83.4%` Web text is `12–13px`; `60/69` controls fail `48dp`/`44px` target height (including `46dp` `Call Emergency 999` and `28dp` watch pills); `border/default` is `1.32:1`; Dark mode fails (`1.05:1`–`2.91:1`) due to unadapted status tokens and `207` `#FFFFFF` wrapper frames.
- **[P1] Axis-Free Single-Metric Charts (`M4`, `W1`) & Incomplete Clinic PDF (`W3`, `CB_03_08`):** Trend charts have `0` text nodes (no X/Y axes, units, legend, or 6-metric switcher; `W1` lacks `D/W/M` toggle); Mobile lacks PDF export; `W3` omits `Daily Steps` and `Stress Score`.
- **[P1] Engineering Jargon Leakage (`NFR 4.2`), Inverted Consent Order (`M1`), Missing Ignore Actor Attribution (`W2`) & Cross-Screen Data Contradictions:** Strip `CB_XX_XX`/`SQLite`/`AES-256`/`Recharts` labels; require unchecked disclaimers *before* auth on `M1`; show who clicked `Ignore (#1–#3)` on `W2`; reconcile `Moderate (SpO₂ 97%)` vs `Pending Emergency (SpO₂ 93%)` and `May 18` vs `Dec 2026` dates.
- **[P2] Zero Error/Empty/Calibration States & Craft Floor Violations:** Add offline queue, Day 1–29 calibration, invalid BP, and expired pairing states; remove ALL-CAPS kickers and nested cards; differentiate `RiskBadge` icons (`✓`, `⚠`, `!`, `⟳`).

## Persona Red Flags
- **Jordan (First-Timer):** Clicks `Continue with Google` on `M1` before scrolling to pre-checked disclaimers; opens `AI Carer` (`M5`) and finds no input box; sees `(CB_04_03)` and `SQLite Cache`.
- **Sam (Accessibility / Low Vision):** `79–83%` `12–13px` text; `1.32:1` input/button borders; identical `●` dots on `RiskBadge`; green deltas on abnormal vitals; zero `:focus-visible` states; `1.05:1` Dark-mode failure.
- **Casey (One-Handed Mobile):** Jumping bottom nav bar (`y≈640–840`) breaks thumb memory; no Copy/Share button for expiring code `CB-849-210` on `M6`.
- **Mdm. Aminah (67, Patient):** Misinterprets green deltas on `M3` as healthy; cannot tap `Manual BP` tile on `M3` to log BP; cannot export Clinic PDF from phone (`CB_03_08`).
- **Mei Lin (Caregiver):** No Web screen to log in or enter pairing code `CB-849-210`; cannot see whether her mother or another caregiver clicked `Ignore (#3)` on `W2`; cannot switch `W1` chart to `SpO₂` or `Daily` view.

## Questions to Consider
1. Why force a 67-year-old patient at 2:00 AM to scan 6 equal white cards with green subtext instead of elevating only the deviating vitals into amber/crimson prominence while collapsing normal readings?
2. When `CB_04_03` triggers a `999` chest-pain alert on `M5`, shouldn't an emergency takeover suppress routine chat underneath until acknowledged?
3. Should `Ignore` carry deliberate friction, explicit actor attribution (`Ignored by Mdm. Aminah`), and a 10-second undo rather than sitting as an oversized `49dp` symmetrical peer next to `46dp` `Seeking Help`?
