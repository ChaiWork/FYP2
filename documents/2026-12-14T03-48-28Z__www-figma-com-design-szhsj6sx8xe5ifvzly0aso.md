---
target: CareBeacon Figma Prototype v4 (szHSJ6sX8xE5ifVZly0AsO)
total_score: 30
max_score: 40
na_heuristics: 
p0_count: 0
p1_count: 3
target_identity: "url:https://www.figma.com/design/szHSJ6sX8xE5ifVZly0AsO"
timestamp: 2026-12-14T03-48-28Z
slug: www-figma-com-design-szhsj6sx8xe5ifvzly0aso
closed: true
---
Method: dual-agent (A: e5a56bdd-ded2-4cc1-8134-af496289e809 · B: 1cecc82b-98f8-4a72-a40c-6d5c854e14b5)

# CareBeacon v4 — Healthcare UI/UX Design Critique

## Design Health Score (30 / 40 · Overall Quality: 7.5 / 10 — Good · +4 pts vs v3, +16 pts vs v1)

| # | Heuristic | Score | Key Issue |
|---|---|---|---|
| 1 | Visibility of System Status | 3 | Strong sync freshness, pairing timer, recalibration markers, fatigue guard, and Emergency Mode status. Minor gap: `W2` Row 2 (`06:10 AM`) repeats `Alert 2 today` instead of `Alert 1 today`. |
| 2 | Match System / Real World | 4 | Fluent plain-language Malaysian/Asian health copy throughout (`30-Day Personal Normal`, `Call 999`, KKM/SIRIM MDA, warm barley/ginger tea). |
| 3 | User Control and Freedom | 3 | Safe `Undo Alert & Notify Mei Lin I'm Safe` (`M5b`), `Skip Today` (`M3b`), `Revoke Family Access` (`M6`). Minor gap: `W0` lacks `Forgot Password?`. |
| 4 | Consistency and Standards | 3 | Cohesive WCAG AA tokens (`12/12` PASS), consistent `Alert Log (1)` sidebar, `0` `"Tap to log"` leaks on Web. Gaps: `W0b` escalation banner buttons diverge from `W2`; `M3b` `(Type or Speak)` lacks a `Voice` button. |
| 5 | Error Prevention | 3 | Consent gate, structured NCD dropdown, BP bounds, stacked watch buttons, AI dosage guardrail. Gaps: `M2` `Sign Out` matches `Sync Watch` style directly below it; `M6` `New Code` sits tightly beside `Copy`/`Share`; `W0` Step 2 pairing looks active before Step 1 sign-in. |
| 6 | Recognition Rather Than Recall | 3 | Labeled nav icons, inline 30d normals, co-located symptom check-in. Gaps: `M5a` lacks starter question chips; `W0b` hides Sleep/Stress/Steps without a view-more cue. |
| 7 | Flexibility and Efficiency | 3 | One-tap Google Sign-In, `Voice` input, 1-tap mood chips, direct PDF shortcuts. Gap: `W0b` lacks a one-tap `Call Mdm. Aminah` button inside the 3-ignore banner. |
| 8 | Aesthetic and Minimalist Design | 3 | Clean clinical surfaces and Triage-First hierarchy. Minor gap: `M3` duplicates BP logging (`Tap to log →` + `+ Log Cuff BP`). |
| 9 | Error Recovery | 3 | Exemplary `W0` expired-code recovery, `M5a` guardrail redirect, and `W4` account unlock. Minor gap: `15:225` and `16:44` use `opacity < 1`, lowering disabled contrast below `4.5:1`. |
| 10 | Help and Documentation | 2 | Clear inline micro-copy and dual disclaimers. Gap: no `? Help & Sync Guide` entry point in mobile or web navigation. |
| **Total** | | **30/40** | **Good (75% · 7.5/10)** — Zero P0 issues; ready for final `/impeccable polish` pass. |

## Design Specificity Verdict
- **LLM Assessment:** ~88% genuinely authored for CareBeacon / ~12% wireframe residue (up from ~82% v3, ~72% v2, ~35% v1); 24/24 Use Cases represented.
- **Deterministic Scan:** `impeccable detect --json "D:\codingProject\FYP2"` exited `0` (`[]`). Verified `12/12` WCAG AA Light/Dark contrast PASS, `0/624` texts `<14px`, `0` `Inter` nodes, `0` clipped/overflowing texts, `175/175` touch targets PASS (`91/91` Mobile, `79/79` Web, `5/5` Watch), `0` unbound `#FFFFFF` frames, `0` mobile `1220px` overflows, `0` `CB_XX_XX` leaks. Caught 3 micro-defects: `opacity < 1` on `15:225` & `16:44`, `0px` sibling gap inside `M1` `31:263`, and `"48dp"` spec jargon in `20:96`.

## Priority Issues (P1–P2, 0 P0)
1. **[P1] `W0b` Mobile-Web Escalation Mismatch (`Call Mdm. Aminah`) & Missing Compact Disclaimers / View-More Cue.** (`/impeccable polish`)
2. **[P1] Destructive Proximity & Disabled Contrast (`M2` `Sign Out`, `M6` `New Code`, `15:225` & `16:44` `opacity = 1`, `M1` `31:263` `12px` gap).** (`/impeccable polish`)
3. **[P1] `W0` Step-2 Lock Indicator & `Forgot Password?`.** (`/impeccable onboard`)
4. **[P2] Cross-Screen Polish (`W2` `Alert 1 today`, `M3` remove duplicate `+ Log Cuff BP`, `M3b` add `Voice` button, `M5a` `"can make mistakes"` disclaimer + starter chips, `Page 04` `20:96` clean title & `SpO2`).** (`/impeccable polish`)
5. **[P2] Contextual `? Help & Sync Guide` Entry Points (`M2`, `W1`–`W3`).** (`/impeccable clarify`)
