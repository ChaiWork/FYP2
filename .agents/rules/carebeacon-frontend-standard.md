---
trigger: always_on
description: Enforces CareBeacon's approved Figma visual standard, Impeccable 40/40 UX bar, reusable components, and clinical safety/privacy rules on all frontend UI work.
---

# CareBeacon Frontend Standard Rule

Whenever a request creates, edits, refactors, audits, or extends any CareBeacon mobile (`mobile/`), smartwatch, or web frontend screen or widget:

1. **Activate and follow `carebeacon-frontend-standard`** (`.agents/skills/carebeacon-frontend-standard/SKILL.md`) before designing or editing UI code.
2. Follow the workflow in `SKILL.md` end-to-end (Inspect Figma & code -> Reuse `CareBeaconTokens` and `mobile/lib/core/widgets/` -> Apply `/flutter-ui-essentials` -> Implement -> Impeccable Critique -> Validate with `dart analyze`, tests & screenshots -> Report honestly).
3. Protect the certified `40/40` static Figma baseline (`docs/design-quality/approved-design-baseline.md`). If a legitimate requirement necessitates changing an established UI rule, explicitly explain the conflict and obtain confirmation rather than silently altering the visual language or clinical/privacy boundaries (`VIEW_ONLY` Caregiver, `Zero-PHI` Admin, dual disclaimers, no Doctor Portal).
