---
target: CareBeacon Figma Prototype v3 (szHSJ6sX8xE5ifVZly0AsO)
total_score: 26
max_score: 40
na_heuristics: 
p0_count: 2
p1_count: 2
target_identity: "url:https://www.figma.com/design/szHSJ6sX8xE5ifVZly0AsO"
timestamp: 2026-12-13T14-55-04Z
slug: www-figma-com-design-szhsj6sx8xe5ifvzly0aso
closed: true
---
Method: dual-agent (A: 16661974-0864-445f-826b-ab60093a9589 · B: 4f903495-7b6a-4f78-8f53-745c4cb778fc)

# CareBeacon v3 — Healthcare UI/UX Design Critique

## Design Health Score (26 / 40 · Overall Quality: 6.5 / 10 — Acceptable · +4 pts vs v2, +12 pts vs v1)

| # | Heuristic | Score | Key Issue |
|---|---|---|---|
| 1 | Visibility of System Status | 3 | Strong sync freshness, Fatigue Guard cooldown, 30d recalibration, and Admin SLA KPIs. Gaps: no AI streaming indicator on `M5a` or save toast on `M2`/`M4`. |
| 2 | Match System / Real World | 3 | Clear plain-language risk prose and Malaysian `999`/KKM/SIRIM/barley-tea context. Gaps: `M3` labels `4.8h` short sleep as `"Sleep · Elevated"`; `W0b` leaks wireframe layout copy in red alert banner. |
| 3 | User Control and Freedom | 2 | Good `Undo` on `M5b` and `Revoke` on `M6`. Gaps: `M5b` undo doesn't clarify whether Mei Lin receives a false-alarm cancellation; no edit/delete for mistyped BP (`M4`). |
| 4 | Consistency and Standards | 2 | `12/12` WCAG AA Light/Dark contrast pass & `0` unbound `#FFFFFF` wrappers. Gaps: `W1`/`W0b` show `"Tap to log →"` on view-only Caregiver BP cards; sidebar badge alternates `Alert Log (6)` vs `Alert Log (1)`; `M1` leaves `Continue with Google` visually active while consent is unchecked. |
| 5 | Error Prevention | 3 | Good BP bounds, structured NCD dropdown, and stacked `48dp` watch pills. Gaps: `Continue with Google` visually bypasses `M1` consent gate; `W0` Step 2 pairing looks active before Step 1 sign-in. |
| 6 | Recognition Rather Than Recall | 3 | Labeled nav icons, inline 30d baselines, and actor attribution. Gaps: `Daily Check-In` (`CB_03_07`) has a button on `M3` but no screen designed. |
| 7 | Flexibility and Efficiency | 2 | Good quick actions on `M3`, `Voice` on `M5a`, `Copy`/`Share` on `M6`. Gaps: `W2` 3-ignore banner advises calling directly without a `Call Mdm. Aminah` button. |
| 8 | Aesthetic and Minimalist Design | 3 | Strong Triage-First hierarchy on `M3`/`W1`/`W3`. Gaps: `Page 04` left watch button (`OK · Dismiss`) is off-center left; `M4`/`W1` stack 9 filter chips. |
| 9 | Error Recovery | 3 | Exemplary `W0` expired-code recovery and `W4` account unlock. Gaps: no in-context out-of-range BP validation example on `M4`. |
| 10 | Help and Documentation | 2 | Clear Non-MDA/AI notices and clinical ranges. Gaps: zero `?` contextual help entry points; `Page 04` is an architecture poster rather than in-app help. |
| **Total** | | **26/40** | **Acceptable (65% · 6.5/10)** — Strong clinical domain craft & WCAG AA contrast; ready for targeted `/impeccable polish` to clear remaining RBAC, copy, `12px` mobile text, and clipping defects. |

## Design Specificity Verdict
- **LLM Assessment:** ~82% authored for CareBeacon / ~18% wireframe residue (up from ~72% in v2 and ~35% in v1).
- **Deterministic Scan:** `impeccable detect --json "D:\codingProject\FYP2"` exited `0` (`[]`). Mechanical Figma audit verified `12/12` WCAG AA Light/Dark contrast PASS, `0` unbound `#FFFFFF` frames, `0` out-of-bounds frames, `0` leaked `CB_XX_XX` codes, and `74/74` touch targets PASS (`>= 48dp` Mobile/Watch, `>= 44px` Web, `0` tight gaps). Caught `31` newly added v3 text nodes at `12px` (`<14px`) on `Page 02` (`31:264`–`31:315`), `2` bare text links inside `M1` `31:263`, and `4` clipped web text nodes (`18:478`, `18:494`, `18:615`, `18:747`).

## Priority Issues (P0–P2)
1. **[P0] Caregiver View-Only RBAC Copy (`Tap to log →` on `W1`/`W0b`) & `W0b` Wireframe Copy Leak.** (`/impeccable clarify`)
2. **[P0] Missing `CB_03_07` Daily Check-In Screen & `31` `12px` Mobile Text Nodes (`31:264`–`31:315`).** (`/impeccable shape`, `/impeccable polish`)
3. **[P1] `M1` Google Sign-In Consent Visual Bypass, Unwrapped `M1` Links & `W0` Forgot Password.** (`/impeccable onboard`)
4. **[P1] `M3` `"Sleep · Elevated"` Inversion (`4.8h`) & `M5b` Undo Clarification.** (`/impeccable harden`)
5. **[P2] `4` Clipped Web Texts (`18:478`/`494`/`615`/`747`), `W1`–`W3` Sidebar Badge Mismatch, `W2` `Call Mdm. Aminah` CTA, & `Page 04` Watch Button Alignment.** (`/impeccable polish`)
