# CareBeacon Mobile — Flutter Architecture

**Location:** `D:\codingProject\FYP2\mobile`  
**Pattern:** MVVM + Repository Pattern (`flutter-apply-architecture-best-practices` skill)  
**Navigation:** Declarative `go_router` with `StatefulShellRoute.indexedStack` (`flutter-setup-declarative-routing` skill)  
**Responsiveness:** `LayoutBuilder` & `ConstrainedBox(maxWidth: 600)` (`flutter-build-responsive-layout` skill)  
**Localization:** `flutter_localizations` + `intl` + `lib/l10n/app_en.arb` (`flutter-setup-localization` skill)

---

## 1. Layered Structure

```text
mobile/lib/
├── main.dart                                 # App bootstrap + initializeDateFormatting()
├── l10n/                                     # ARB English localization + generated AppLocalizations
├── core/
│   ├── config/app_config.dart                # --dart-define=API_BASE_URL configuration
│   ├── routing/carebeacon_router.dart        # GoRouter + 4-tab StatefulShellRoute
│   ├── theme/
│   │   ├── carebeacon_tokens.dart            # Exact Figma HEX colors, radii, spacing, 48dp floor
│   │   └── carebeacon_theme.dart             # Source Serif 4, Atkinson Hyperlegible, IBM Plex Mono
│   ├── utils/ui_essentials_extensions.dart   # StringX, DateTimeX, NumX (/flutter-ui-essentials)
│   └── widgets/
│       ├── bottom_padding.dart               # System gesture-bar scroll padding
│       ├── better_network_image.dart         # Cached fade-in image widget
│       ├── carebeacon_core_widgets.dart      # AppBar, Button (>=48dp), TextField, Card, Sheets, Dialogs
│       ├── carebeacon_health_widgets.dart    # VitalMetricCard, RiskStatusBanner, TrendChart, BaselineCard
│       └── carebeacon_ai_and_system_widgets.dart # ChatBubble, Disclaimers, 999 Guidance, Error/Offline/Denied
├── domain/
│   └── models/health_models.dart             # Immutable entities matching PDF Table 5
├── data/
│   ├── services/
│   │   ├── health_connect_service.dart       # Real Android Health Connect plugin wrapper
│   │   ├── local_telemetry_cache_service.dart# Real SQLite >=7-day offline cache (NFR 3.2)
│   │   ├── carebeacon_api_service.dart       # Configurable FastAPI REST client
│   │   └── clinic_pdf_service.dart           # Real A4 Clinic Summary PDF generator + share
│   └── repositories/carebeacon_repository.dart # Single source of truth (Live vs. clearly labeled Demo)
└── ui/
    ├── shared/
    │   ├── carebeacon_app_view_model.dart    # MVVM ChangeNotifier ViewModel
    │   ├── help_guide_sheet.dart             # Contextual Help & Safety Guide (M4b)
    │   └── widget_previews.dart              # @Preview interactive previews
    └── features/
        ├── onboarding/views/                 # Splash (A1), Mandatory Disclaimers (M1b/A4)
        ├── authentication/views/             # Sign In (M1/M1c), Register (A2)
        ├── profile/views/                    # Structured Health Profile Dropdown (M2)
        ├── health_connect/views/             # Health Connect Sync & Recovery (M2b/M2c/HC4/HC5)
        ├── dashboard/views/                  # 6-Metric Responsive Dashboard (M3/M3c/M3d)
        ├── blood_pressure/views/             # Manual Home-Cuff BP Entry & History (A8/M1c)
        ├── check_in/views/                   # Optional Mood & Symptoms + Skip (M3b)
        ├── health_trends/views/              # Daily/Weekly/30-Day Trends (M4)
        ├── ai_caregiver/views/               # AI Virtual Caregiver (M5a/c/d) & Red-Flag 999 (M5b)
        ├── alerts/views/                     # Seeking Help / Ignore & Caregiver Pairing (M6/M6b)
        └── clinic_report/views/              # 7/14/30d Selector, Preview & PDF Share (A14)
```

---

## 2. Backend & Environment Configuration

Pass the FastAPI / Supabase endpoint at build or run time:

```bash
# Android Emulator connecting to host localhost:8000
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000

# Production
flutter run --dart-define=API_BASE_URL=https://api.carebeacon.my
```

When `API_BASE_URL` is empty, `CareBeaconRepository.isDemoMode` is `true`, and all UI screens explicitly label preview data as `Demo Dataset Active` / `Demo Guardrail Preview (Not Live RAG)` so demo data is never misrepresented as live backend telemetry.
