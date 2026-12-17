import 'package:flutter/material.dart';

/// Exact CareBeacon design tokens extracted from Figma (`01 · Tokens & Components`, Node `2:2`).
/// Design philosophy: "Quiet Clinical Confidence" — WCAG 2.1 AA, 14px+ typography floor, >=48dp touch targets.
abstract final class CareBeaconColors {
  // Mineral porcelain neutrals
  static const Color canvas = Color(0xFFF6F8F7);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color subtleWell = Color(0xFFEEF3F1);
  static const Color border = Color(0xFFD6E0DD);
  static const Color borderStrong = Color(0xFFB8C7C3);

  // Botanical Pine primary brand
  static const Color pine = Color(0xFF0B4F4A);
  static const Color pinePressed = Color(0xFF083A36);
  static const Color pineAccent = Color(0xFF1A6E5C);
  static const Color pineSoft = Color(0xFFE6F2F0);

  // Ink hierarchy (WCAG 2.1 AA: Primary 16.4:1, Muted 6.8:1)
  static const Color inkPrimary = Color(0xFF111C1B);
  static const Color inkMuted = Color(0xFF4A5D5A);
  static const Color inkSubtle = Color(0xFF5D706D);

  // Three approved clinical risk levels (always paired with icon + label)
  static const Color lowRisk = Color(0xFF0F6E56);
  static const Color lowRiskBg = Color(0xFFEBF7F2);
  static const Color lowRiskBorder = Color(0xFFA7DFC9);

  static const Color moderateRisk = Color(0xFF9A4D09);
  static const Color moderateRiskAccent = Color(0xFFD97706);
  static const Color moderateRiskBg = Color(0xFFFFF7E6);
  static const Color moderateRiskBorder = Color(0xFFFCD34D);

  static const Color highRisk = Color(0xFFB91C1C);
  static const Color highRiskBg = Color(0xFFFEF2F2);
  static const Color highRiskBorder = Color(0xFFFCA5A5);

  // Non-clinical stale / watch offline state (never counted as clinical deterioration)
  static const Color stale = Color(0xFF3F5162);
  static const Color staleBg = Color(0xFFEFF3F7);
  static const Color staleBorder = Color(0xFFCBD5E1);

  // Info / Manual cuff BP accent
  static const Color info = Color(0xFF075985);
  static const Color infoBg = Color(0xFFF0F9FF);
  static const Color infoBorder = Color(0xFF7DD3FC);
}

abstract final class CareBeaconSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double minTouchTarget = 48;
  static const double maxContentWidth = 600;
}

abstract final class CareBeaconRadii {
  static const double input = 10;
  static const double card = 14;
  static const double modal = 18;
  static const double pill = 999;

  static final BorderRadius inputBorder = BorderRadius.circular(input);
  static final BorderRadius cardBorder = BorderRadius.circular(card);
  static final BorderRadius modalBorder = BorderRadius.circular(modal);
  static final BorderRadius pillBorder = BorderRadius.circular(pill);
}
