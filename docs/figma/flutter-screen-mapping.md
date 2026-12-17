# CareBeacon — Figma-to-Flutter Screen Mapping & Coverage Checklist

**Figma File:** `szHSJ6sX8xE5ifVZly0AsO` (*CareBeacon — Prototype (Mobile · Web · Health Connect)*)  
**Functional Source of Truth:** `D:\codingProject\FYP2\documents\PROJECT_DESIGN_303808.pdf` (All 24 Use Cases; Android Primary User Scope)  
**Target Platform:** Flutter Android Application (`D:\codingProject\FYP2\mobile`, Android 9.0 / API Level 28+)

---

## 1. Extracted Design System Tokens (`01 · Tokens & Components`, Node `2:2`)

| Token Category | Figma Name | Exact Value | Flutter Mapping |
|---|---|---|---|
| Background Canvas | Canvas | `#F6F8F7` | `CareBeaconColors.canvas` |
| Primary Surface | Surface | `#FFFFFF` | `CareBeaconColors.surface` |
| Inset / Well | Subtle Well | `#EEF3F1` | `CareBeaconColors.subtleWell` |
| Primary Brand | Botanical Pine | `#0B4F4A` (Soft `#E6F2F0`) | `CareBeaconColors.pine` / `pineSoft` |
| Primary Ink | Primary Ink | `#111C1B` (16.4:1 contrast) | `CareBeaconColors.inkPrimary` |
| Muted Ink | Muted Copy | `#4A5D5A` (6.8:1 contrast) | `CareBeaconColors.inkMuted` |
| Low Risk (`Fit`) | Low Risk (Fit) | `#0F6E56` / BG `#EBF7F2` | `CareBeaconColors.lowRisk` / `lowRiskBg` |
| Moderate Risk (`Unfit`) | Moderate (Unfit) | `#9A4D09` / BG `#FFF7E6` / Accent `#D97706` | `CareBeaconColors.moderateRisk` / `moderateRiskBg` |
| High Risk (`Emergency`) | High (Emergency) | `#B91C1C` / BG `#FEF2F2` | `CareBeaconColors.highRisk` / `highRiskBg` |
| Stale / Offline | Stale / Offline | `#3F5162` / BG `#EFF3F7` | `CareBeaconColors.stale` / `staleBg` |
| Typography | Display / Titles | Source Serif 4 SemiBold (30/36, 22/28) | `GoogleFonts.sourceSerif4` |
| Typography | Vitals & UI Body | Atkinson Hyperlegible (28/32 tabular, 15/22 body, 14px floor) | `GoogleFonts.atkinsonHyperlegible` |
| Typography | Clinical IDs / Codes | IBM Plex Mono Medium 14/20 tabular | `GoogleFonts.ibmPlexMono` |
| Corner Radii | Inputs / Cards / Modals / Pills | `10` / `14` / `18` / `999` | `CareBeaconRadii` |
| Touch Target Floor | Primary Actions | `>= 48dp` | `CareBeaconSpacing.minTouchTarget = 48.0` |

---

## 2. Figma-to-Flutter Screen Mapping Table

| Figma Page | Figma Frame (Node ID) | Flutter Screen (`mobile/lib/ui/features/...`) | Reusable Widgets | Navigation Destinations |
|---|---|---|---|---|
| `Page 08 · Clickable` | `A1 · Splash & Welcome` (`101:2`) | `onboarding/views/splash_screen.dart` | `CareBeaconButton`, `SafetyWarningCard` | `/register`, `/sign-in` |
| `Page 08 · Clickable` | `A2 · Register Account` (`101:17`) | `authentication/views/register_screen.dart` | `CareBeaconAppBar`, `CareBeaconTextField`, `CareBeaconButton` | `/disclaimers`, `/sign-in` |
| `02 · Mobile` / `Page 08` | `M1_Returning_SignIn` (`71:11`) / `A3` (`101:49`) | `authentication/views/sign_in_screen.dart` | `CareBeaconTextField`, `CareBeaconButton`, `ErrorState` | `/home`, `/register` |
| `02 · Mobile` / `Page 08` | `M1b_NewUser_Onboarding` (`71:52`) / `A4` (`101:89`) | `onboarding/views/disclaimers_screen.dart` | `CareBeaconAppBar`, `SafetyWarningCard`, `AIDisclaimerBanner`, `CareBeaconButton` | `/profile-setup`, `/sign-in` |
| `02 · Mobile` / `Page 08` | `M2_Health_Profile` (`71:87`) / `A5` (`101:126`) | `profile/views/health_profile_screen.dart` | `CareBeaconAppBar`, `CareBeaconTextField`, `CareBeaconCard`, `CareBeaconButton`, `ConfirmationDialog` | `/health-connect`, `/home`, `/sign-in` |
| `02 · Mobile` / `Page 08` | `M2b_Wearable_Sync` (`71:163`) / `A6` (`101:203`) / `HC1` | `health_connect/views/health_connect_screen.dart` | `CareBeaconAppBar`, `HealthConnectStatusCard`, `PermissionDeniedState`, `MissingDataCard`, `OfflineState` | `/home`, Android Health Connect Settings |
| `02 · Mobile` / `Page 08` | `M2c_Disconnected_Permission` (`74:101`) / `HC3` / `HC4` / `HC5` | Integrated states inside `health_connect/views/health_connect_screen.dart` | `PermissionDeniedState`, `MissingDataCard`, `OfflineState` | Restore HC permissions, Retry Sync, `/home` |
| `02 · Mobile` / `Page 08` | `M3_Home_Dashboard` (`71:226`) / `M3d` (`74:273`) / `A7` | `dashboard/views/dashboard_screen.dart` | `CareBeaconBottomNavigation`, `RiskStatusBanner`, `VitalMetricCard` (×6), `PersonalBaselineCard`, `HealthConnectStatusCard`, `AIDisclaimerBanner`, `SafetyWarningCard` | `/profile`, `/blood-pressure`, `/check-in`, `/trends`, `/ai-caregiver`, `/alerts`, `/health-connect` |
| `02 · Mobile` | `M3c_Calibration_State` (`74:4`) | `dashboard/views/dashboard_screen.dart` (Day < 30 banner + `PersonalBaselineCard`) | `PersonalBaselineCard`, `HealthStatusBadge` | `/trends` |
| `Page 08 · Clickable` | `A8 · Manual Home-Cuff BP` (`101:398`) + `M1c` (`87:26`) | `blood_pressure/views/manual_bp_screen.dart` | `CareBeaconAppBar`, `CareBeaconTextField`, `ManualBloodPressureCard`, `CareBeaconButton` | Save (15s Undo) -> `/home`, BP Guide BottomSheet |
| `02 · Mobile` / `Page 08` | `M3b_Daily_CheckIn` (`73:4`) / `A9` (`101:427`) | `check_in/views/daily_check_in_screen.dart` | `CareBeaconAppBar`, `CareBeaconCard`, `CareBeaconTextField`, `CareBeaconButton`, `EmergencyGuidanceCard` | Skip -> `/home`, Save -> `/home`, Urgent 999 -> `/emergency` |
| `02 · Mobile` / `Page 08` | `M4_Health_Analytics` (`73:63`) / `A10` (`101:484`) | `health_trends/views/health_trends_screen.dart` | `CareBeaconBottomNavigation`, `HealthTrendChart`, `PersonalBaselineCard`, `ManualBloodPressureCard`, `CareBeaconButton` | `/clinic-report`, `/blood-pressure`, `/home`, `/ai-caregiver`, `/alerts` |
| `02 · Mobile` / `Page 08` | `M5a_AI_Virtual_Caregiver` (`73:169`) / `M5c` (`74:159`) / `M5d` (`74:212`) | `ai_caregiver/views/ai_caregiver_screen.dart` | `CareBeaconBottomNavigation`, `CaregiverChatBubble`, `AIResponseLoading`, `AIDisclaimerBanner`, `OfflineState`, `CareBeaconButton` | `/emergency` (48dp Call 999), `/home`, `/trends`, `/alerts` |
| `02 · Mobile` / `Page 08` | `M5b_RedFlag_Emergency_999` (`73:242`) / `M6b` (`87:5`) | `ai_caregiver/views/emergency_999_screen.dart` | `EmergencyGuidanceCard`, `CareBeaconButton`, `ConfirmationDialog` | Dial `999` (`tel:999`), Call Emergency Contact, Safe Cancel -> `/home` |
| `02 · Mobile` / `Page 08` | `M6_Alerts_And_Caregiver` (`73:290`) / `M6b` (`87:5`) | `alerts/views/alerts_and_caregiver_screen.dart` + `caregiver_access/views/caregiver_access_section.dart` | `CareBeaconBottomNavigation`, `RiskStatusBanner`, `HealthStatusBadge`, `ConfirmationDialog`, `CareBeaconButton` | Seeking Help / Confirm Ignore (15s Undo), Generate/Copy/Revoke Caregiver Code |
| `Page 08 · Clickable` | `A14 · Export Clinic Summary PDF` (`101:787`) / `W3` (`63:4`) | `clinic_report/views/clinic_report_screen.dart` | `CareBeaconAppBar`, `CareBeaconCard`, `SafetyWarningCard`, `CareBeaconButton` | Select 7/14/30d -> Generate real PDF (`pdf` + `printing` share/save) |
| `02 · Mobile` | `M4b_Contextual_Help_Sheet` (`87:52`) | `ui/shared/help_guide_sheet.dart` | `CareBeaconBottomSheet`, `CareBeaconCard`, `CareBeaconButton` | Modal bottom sheet opened from `? Help` / `? BP Guide` |

---

## 3. Screen Coverage Checklist

- [x] Splash & Welcome (`A1`)
- [x] Register Account (`A2`)
- [x] Returning-User Sign In & 5x Lockout Error (`M1`, `M1c`)
- [x] Mandatory Dual Disclaimers Consent (`M1b` / `A4`)
- [x] Structured Health Profile Dropdown (`M2` / `A5`)
- [x] Android Health Connect Setup, Sync, Denied, Missing Data & Offline Queue (`M2b`, `M2c`, `HC4`, `HC5`)
- [x] Six-Metric Home Dashboard + Calibration Banner (`M3`, `M3c`, `M3d`)
- [x] Manual Home-Cuff Blood Pressure Entry, Validation & History (`A8`, `M1c`)
- [x] Optional Daily Mood & Symptoms Check-In + Skip + Red-Flag Trigger (`M3b`)
- [x] Daily / Weekly / 30-Day Health Trends & Recalibration Info (`M4`)
- [x] AI Virtual Caregiver (Asian Context, Guardrails, Streaming, Offline Retry, 48dp Call 999) (`M5a`, `M5c`, `M5d`)
- [x] Red-Flag 999 Emergency Takeover + Safe Cancel Confirmation (`M5b`, `M6b`)
- [x] Alerts List, Seeking Help / Confirm Ignore (15s Undo) & 3-Ignore Warning (`M6`, `M6b`)
- [x] View-Only Caregiver Pairing Code (6-Digit Expiring) & Revoke (`M6`)
- [x] Clinic Summary PDF Export (7/14/30d Selector, Preview & Real PDF Share/Print) (`A14`)
- [x] Contextual Help & Safety Guide Sheet (`M4b`)
