# CareBeacon — Figma-to-Flutter Visual Validation Report

**Figma Source:** `CareBeacon — Prototype (Mobile · Web · Health Connect)` (`szHSJ6sX8xE5ifVZly0AsO`)  
**Flutter Viewport Tested:** `412 × 915` primary Android viewport (plus responsive layout overflow checks at `390 × 844` and `360 × 800`)  
**Comparison Method:** Direct visual comparison of exported Figma PNG frames (`M3`, `M4`, `M5b`, `M6`) against actual rendered Flutter test golden screenshots (`mobile/test/goldens/*.png`).

> **Honesty Note on Font Rendering in Headless Goldens:** Flutter's headless `flutter_test` golden harness uses the square-proportion "Ahem" test font for deterministic layout measurement (while runtime Android renders `Source Serif 4`, `Atkinson Hyperlegible`, and `IBM Plex Mono`). Layout proportions, card rails, colors, spacing, borders, charts, and zero-overflow constraints are genuinely verified below; live device typography rendering should be spot-checked on the `Pixel_9_Pro_XL` AVD or physical Android device.

---

## Side-by-Side Comparison Matrix

| Figma Frame | Flutter Screen | Visual Match | Specific Differences Observed | Resolution |
|---|---|---|---|---|
| `A1 · Splash & Welcome` (`101:2`) | `SplashScreen` (`mobile/test/goldens/splash.png`) | **Verified** | Exact `#F6F8F7` canvas, `#0B4F4A` Pine mark & primary CTA, outlined Sign In CTA, and non-MDA safety warning card. | Verified clean, zero overflow. |
| `M3_Home_Dashboard` (`71:226`) | `DashboardScreen` (`mobile/test/goldens/dashboard_412x915.png`) | **Verified (Refined)** | First pass lacked the signature 4.5px left-edge semantic rail (`#D97706`/`#0F6E56`) on `RiskStatusBanner` and `VitalMetricCard` and the 3-segment 30d baseline bar. Also caught an `IntrinsicHeight` RenderFlex overflow on narrow widths (`360×800`). | **Fixed:** Replaced `IntrinsicHeight` with `Stack` + `Positioned` left rails and added the 3-segment baseline bar. Verified zero overflow at `412×915`, `390×844`, and `360×800`. |
| `M4_Health_Analytics` (`73:63`) | `HealthTrendsScreen` (`mobile/test/goldens/trends_412x915.png`) | **Verified** | Matches `Daily / Weekly / 30-Day` segmented control, edge-to-edge horizontal metric chips, Pine trend line, shaded 30d personal baseline band, Y-axis ticks, abnormal amber peak dot, and missing-data gap legend. | Verified clean. Trailing-edge horizontal fade planned in `docs/improvements/design/implementation-plans/shader-mask.md`. |
| `M5a_AI_Virtual_Caregiver` (`73:169`) | `AiCaregiverScreen` (`mobile/test/goldens/ai_carer_412x915.png`) | **Verified** | Full 48dp Crimson Call 999 CTA, persistent compact AI disclaimer banner, edge-to-edge suggested prompt chips, grounded chat bubbles, and composer bar match Figma `M5a`. | Verified clean. |
| `M5b_RedFlag_Emergency_999` (`73:242`) | `Emergency999Screen` (`mobile/test/goldens/emergency_999_412x915.png`) | **Verified (Refined)** | First pass used a tinted rose full-page background instead of Figma's bold solid `#B91C1C` top header band and numbered `1/2/3` waiting steps. | **Fixed:** Rebuilt header as solid `#B91C1C` band with white display typography, `High · Emergency` + `Mei Lin Alerted` badges, rose operator summary card, and numbered `1/2/3` circles. |
| `M6_Alerts_And_Caregiver` (`73:290`) | `AlertsAndCaregiverScreen` (`mobile/test/goldens/alerts_pairing_412x915.png`) | **Verified (Refined)** | Initial capture revealed a `204px` right-edge `RenderFlex` overflow on the `6-Digit Pairing Code` + `Expires ...` header row. | **Fixed:** Wrapped title in `Expanded` and expiry badge in `Flexible`. Re-captured golden cleanly with zero overflow. |
| `M2b_Wearable_Sync` / `M2c` (`71:163`, `74:101`) | `HealthConnectScreen` (`mobile/test/goldens/health_connect_412x915.png`) | **Verified** | Status card, explicit permission list, optional hardware-dependent ECG row (`Not 12-Lead`), non-MDA warning, and Denied/Missing/Offline/Stale state cards match Figma. | Verified clean. |

---

## Remaining Visual Polish Notes

- In headless Ahem square-glyph testing, the 3rd bottom-nav label `"AI Carer"` wraps slightly because Ahem characters are square em-boxes; on real Android `Atkinson Hyperlegible`, `"AI Carer"` renders on a single line.
- Seven non-blocking UX polish opportunities identified by the read-only `/flutter-improve-design` audit are documented with self-contained plans in `docs/improvements/design/implementation-plans/`.
