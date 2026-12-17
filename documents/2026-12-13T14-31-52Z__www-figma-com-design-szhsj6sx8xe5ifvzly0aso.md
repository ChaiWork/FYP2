---
target: CareBeacon Figma Prototype v2 (szHSJ6sX8xE5ifVZly0AsO)
total_score: 22
max_score: 40
na_heuristics: 
p0_count: 2
p1_count: 2
target_identity: "url:https://www.figma.com/design/szHSJ6sX8xE5ifVZly0AsO"
timestamp: 2026-12-13T14-31-52Z
slug: www-figma-com-design-szhsj6sx8xe5ifvzly0aso
---
Method: dual-agent (A: a2af7871-313e-43cf-9608-743468bed9c6 · B: 34a68e7a-5a2f-40de-91c4-e7d64d204f0a)

# CareBeacon v2 — Senior Healthcare UI/UX Design Critique

## Design Health Score (22 / 40 · Overall Quality: 5.5 / 10 — Acceptable · +8 pts vs v1)

| # | Heuristic | Score | Key Issue |
|---|---|---|---|
| 1 | Visibility of System Status | 3 | Strong sync freshness (`Watch synced 12m ago · 78%`), `Day 12 of 30` calibration, and fatigue-guard suppression (`W2`). Deductions: `M1` `Sign In / Create Account` looks fully active while consent is unchecked; `M5` chat bar looks active while paused; no `<3.5s` AI streaming indicator (`NFR 1.2`); `W4` omits PostgreSQL/`pgvector` index status (`CB_01_04`). |
| 2 | Match System / Real World | 2 | Plain-language baseline deltas and Malaysian `999`/`MDA (KKM/SIRIM)` context are strong, with `0` leaked `CB_XX_XX` or dev-plumbing strings. Deductions: Stage 2 hypertensive BP (`144/90 mmHg`, `"above 136/84 normal"`) displays a reassuring teal/green checkmark (`✓`) on Page `01`, `M3`, `W1`, and `W0b`; Page `01` Dark Mode shows safe `97% SpO₂` inside a red Emergency card; audit meta-copy (`Ignore (Undo)`, `(Asks Confirmation)`, `Recovery Example`) leaks into controls; `M3` typo `SpO · Steps`. |
| 3 | User Control and Freedom | 2 | Good `Entered by Mistake · Undo Alert` (`M5`), `Skip Today`, and `Revoke Family Access` (`M6`). Deductions: No `Sign Out` or `Forgot Password` on Mobile (`M1`–`M6`); `W0` Sign-In renders a logged-in patient sidebar with `Sign Out` pre-auth; `M5` traps users in a paused void with no 1-tap `Call Mei Lin` escape. |
| 4 | Consistency and Standards | 2 | Consistent 4-tab mobile nav, persistent web sidebar, and `100%` WCAG AA token parity (`12/12` Light & Dark). Deductions: `W1` stays yellow `Moderate · Unfit` while showing a `09:40 AM` chest-tightness `999` advisory in bottom-right, and `W2` omits that `09:40 AM` emergency; `W0b` downgrades `W2`'s red 3-ignore escalation to yellow; `W2` uses `Seek Help` vs `Seeking Help`; `"6-digit"` prompt contradicts 8-char `CB-849-210`. |
| 5 | Error Prevention | 2 | Good BP bounds hints (`70–250` / `40–150`), structured chronic-condition dropdown (`M2`), and `83/83` passing touch targets (`>= 48dp` Mobile/Watch, `>= 44px` Web). Deductions: `M1` consent CTA isn't visibly disabled; `M2` mixes Emergency Contact name + phone in one field; `M4` manual BP lacks hypertensive-crisis warning; `W2` cell `C5` has `6px` (`< 8px`) button gap; `Ignore (Undo)` invites mis-taps. |
| 6 | Recognition Rather Than Recall | 3 | Labeled nav icons, inline 30-day normal deltas, and visible condition options (`M2`). Deductions: Single-metric charts (`M4`/`W1`) force working-memory bridging across Sleep/Stress; no inline point values; `M3` buries abnormal Sleep (`4.8h`) and Stress (`68/100`) inside HR sub-copy. |
| 7 | Flexibility and Efficiency | 2 | Good multi-patient switcher (`W1`), `Voice` input (`M5`), `Export Doctor PDF` shortcut (`W1`), and `W2`/`W4` filters. Deductions: Manual BP is buried at the bottom of `M4` Trends instead of 1-tap on `M3` Home; no 1-tap `Call Caregiver` (`tel:`) during emergencies; no `Print` button alongside PDF download on `W3`. |
| 8 | Aesthetic and Minimalist Design | 2 | Calm Alabaster/Teal palette and crisp `W3` Doctor Handout. Deductions: Heavy clutter on `M1` (two 4-line legal blocks + full auth) and `M5` (Check-In form + 30% blank void + chat bar during `999` takeover); uniform `1px` teal borders flatten hierarchy; `Page 05` shaders are unused. |
| 9 | Error Recovery | 2 | `W0` adds expired-code recovery and `Page 01` defines Offline/Error swatches (`0` unbound white frames). Deductions: `W0` leaks `Recovery Example — Code Expired`; no inline field-level validation errors on `M1`/`M2`/`M4`; no empty state for a newly paired watch with `0` readings. |
| 10 | Help and Documentation | 2 | Clear dual disclaimers (`Non-MDA` + `AI`) across all platforms and `Day 12 of 30` calibration note. Deductions: No contextual help (`?`) for Health Connect setup, watch fit, or `Dyslipidemia`; **no active AI Virtual Caregiver chat screen** (`CB_04_01`/`CB_04_02`) exists to show guidance or guardrail refusals. |
| **Total** | | **22/40** | **Acceptable (55% · 5.5/10)** — Mechanical WCAG AA & touch-target foundations now pass, but 2 P0 clinical-state/AI-chat gaps and high geriatric cognitive load remain. |

## Design Specificity Verdict
- **LLM Assessment:** ~72% genuinely authored for CareBeacon (up from ~35% in v1) — Triage-First vital grouping, 30-day fever recalibration, Malaysia MDA/KKM/SIRIM notices, `SpO₂ < 95%` respiratory override, Fatigue Guard cooldowns, 3-ignore clinic escalation, Zero-PHI Admin, and stacked `48dp` watch mirrors. ~28% generic wireframe/engineering-spec residue (uniform `1px` borders flattening hierarchy, leaked audit meta-labels like `Ignore (Undo)` and `(Asks Confirmation)`, and unused `Page 05` WebGPU shaders).
- **Deterministic Scan (`impeccable detect` + Figma Mechanical Audit):** `impeccable detect --json "D:\codingProject\FYP2"` returned `[]` (exit `0`; no web/mobile code on disk yet, browser overlay N/A). Mechanical Figma audit verified major structural wins: **12/12 WCAG 2.1 AA contrast pairs PASS** in Light (`3.65:1`–`17.42:1`) and Dark (`4.19:1`–`17.66:1`), **`0/602` texts `<14px`**, **`83/83` interactive targets PASS** (`>= 48dp` Mobile/Watch, `>= 44px` Web), **`0` unbound `#FFFFFF` wrapper frames**, and **`0` leaked `CB_XX_XX`/dev jargon**. Remaining mechanical defects caught: **`13` clipped/overflowing text nodes** (`I16:199;15:162` overflows `M3` right edge by `+116px`; `3` clipped cells on `W2`/`W3`: `18:478`, `18:494`, `18:615`; `9` `+3–4px` clipped lines on `Page 04`) plus **`1` tight `6px` sibling gap** in `W2` cell `C5` (`Btn/Seek Help` ↔ `Btn/Ignore`).

## Priority Issues (P0–P2)
1. **[P0] Clinical Safety & State Contradictions Across Active Emergencies and Vitals:** `W1` stays yellow `Moderate · Unfit` while showing a `09:40 AM` chest-tightness `999` advisory in bottom-right (`W2` omits it); Stage 2 hypertensive BP (`144/90 mmHg`) displays a green/teal `✓` on Page `01`, `M3`, `W1`, and `W0b`; Page `01` Dark Mode shows safe `97% SpO₂` in a red Emergency card.
   - **Fix:** Synchronize the scenario timeline (promote `W1`/`W2` to Red `High · Emergency` for `09:40 AM` chest tightness or separate Moderate vs Emergency states cleanly), switch `144/90 mmHg` to Moderate amber (`▲`), and align Page `01` Dark Mode `SpO₂` to `93%` (Emergency) or green (`97%`). (`/impeccable audit`)
2. **[P0] Missing Active AI Virtual Caregiver Chat Screen (`CB_04_01`/`CB_04_02`) & Cluttered `999` Takeover (`M5`):** No screen shows an active Asian-context RAG conversation, clinical guardrail refusal, or `<3.5s` streaming state; `M5` leaves Check-In mood buttons, a 30% blank void, and an active-looking chat bar during a `999` emergency and omits 1-tap `Call Mei Lin`.
   - **Fix:** Split `M5` into **M5a (Active AI Carer Chat)** with baseline-grounded Asian wellness guidance + guardrail boundary example, and **M5b (Focused 999 Takeover)** hiding Check-In/chat input with `Call 999`, `Call Mei Lin`, and `Entered by Mistake · Undo`. Move Daily Check-In entry to `M3` Home (`CB_03_07`). (`/impeccable distill`)
3. **[P1] Unauthenticated Patient Sidebar Leak on `W0`, Overloaded `M1`, & Pairing Code Format Mismatch:** `W0` Sign-In exposes Mdm. Aminah's logged-in sidebar (`Mdm. Aminah (67)`, `Alert Log (1)`, `Sign Out`) pre-auth; `M1` stacks two legal walls + unchecked consent + active-looking combined `Sign In / Create Account` CTA with no `Full Name` or `Forgot Password`; `"6-digit"` prompt contradicts `CB-849-210`.
   - **Fix:** Remove the patient sidebar from `W0` (centered unauthenticated Sign-In/Register, moving Pairing Code to an authenticated step); split `M1` into Auth (with `Full Name`/`Forgot Password`) + Step 2 Consent Gate (visibly disabled CTA until checked); standardize pairing codes to strictly 6 digits (`849 210`). (`/impeccable onboard`)
4. **[P1] Leaked Audit Meta-Labels, Inconsistent Alert Actions, & `M3` Metric/Typo Defects:** Remove parenthetical review annotations (`Ignore (Undo)`, `(Asks Confirmation)`, `Recovery Example — Code Expired`, `Call 999 Emergency (Dark Mode 6.47:1)`); promote Sleep (`4.8h`) and Stress (`68/100`) to distinct scannable rows on `M3`; fix `SpO · Steps` → `SpO₂ · Steps`; standardize `Seeking Help` on `W2` and red 3-ignore escalation on `W0b`. (`/impeccable clarify`)
5. **[P2] Chart Cognitive Load (`M4`/`W1`), Text Overflows (`13` nodes), `W2` `6px` Gap, Missing `W4` DB Health & Unused Shaders:** Simplify `9` stacked chart controls with inline peak/latest callouts; add 1-tap `+ Log Cuff BP` on `M3`; add `PostgreSQL & pgvector Index` KPI on `W4` (`CB_01_04`); fix `13` clipped text nodes (`M3` `I16:199;15:162` `+116px`, `W2`/`W3` `3` nodes, `Page 04` `9` nodes) and `W2` `C5` `6px` → `8px+` gap; integrate or remove `Page 05` shaders with `prefers-reduced-motion` note. (`/impeccable layout`)

## Persona Red Flags
- **Jordan (First-Timer):** Sees unchecked consent above an active-looking `Sign In / Create Account` button on `M1`; freezes at contradictory `Ignore (Undo)`; told `"6-digit"` but given `CB-849-210`.
- **Sam (Accessibility / Low Vision):** Semantic contradictions (`✓` on `144/90 mmHg`, red card on `97% SpO₂` in Dark Mode); `13` clipped/overflowing text nodes (`+116px` on `M3` SpO₂ card); `Page 05` animated shader lacks `prefers-reduced-motion` guidance.
- **Mdm. Aminah (67, Patient):** Trapped during a `2:00 AM` `999` chest-tightness event on `M5` with mood buttons, empty white void, and no 1-tap `Call Mei Lin`; misled by teal `✓` on `144/90 mmHg`; no `Sign Out` or `Forgot Password` on mobile.
- **Mei Lin (Caregiver):** Sees yellow `Moderate` on `W1` despite her mother's `09:40 AM` chest-tightness `999` alert; sees her mother's name/alerts in `W0` sidebar before signing in; gets a downgraded yellow `W0b` mobile-web banner for 3 consecutive ignores.

## Questions to Consider
1. At `2:00 AM` during chest tightness (`M5`/`W1`), why does Mdm. Aminah's phone still display mood check-in buttons and an empty paused-chat void—and why does Mei Lin's dashboard stay yellow?
2. How can evaluators trust an "AI-Based Wearable Health Monitoring System" when not a single screen shows an active Asian-context RAG conversation or a clinical safety guardrail refusal?
3. What if the uniform `1px` teal wireframe borders were replaced with calm tonal surface elevation, so urgent anomalies (`144/90 mmHg` BP, `999` red flags) command instant visual authority while normal readings recede?
