import 'package:flutter/material.dart';
import '../../core/theme/carebeacon_tokens.dart';
import '../../core/widgets/carebeacon_core_widgets.dart';

/// Contextual Help & Safety Guide Sheet (`M4b_Contextual_Help_Sheet`).
Future<void> showCareBeaconHelpSheet(BuildContext context) {
  return showCareBeaconBottomSheet<void>(
    context: context,
    title: 'CareBeacon Quick Help & Safety Guide',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const CareBeaconCard(
          backgroundColor: CareBeaconColors.infoBg,
          borderColor: CareBeaconColors.infoBorder,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '1. Home Arm-Cuff Blood Pressure Protocol',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: CareBeaconColors.info,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Sit quietly for 5 minutes with your back supported, feet flat on the floor, and arm resting at heart level. Standard consumer smartwatches do not measure cuff blood pressure—always log values from a home/clinical arm-cuff monitor (Asian home reference < 135/85 mmHg).',
                style: TextStyle(fontSize: 14, height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const CareBeaconCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '2. SpO2 < 95% Emergency Floor & Respiratory Exception',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: CareBeaconColors.inkPrimary,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'By default, Blood Oxygen (SpO2) below 95% triggers an immediate High (Emergency) Risk classification. Bring your CareBeacon Clinic Summary PDF to your doctor if you have a documented chronic lung condition requiring a personalized floor.',
                style: TextStyle(fontSize: 14, height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const CareBeaconCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '3. View-Only Family Sharing & Non-MDA Watch Limits',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: CareBeaconColors.inkPrimary,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Share your 6-digit code (expires in 15 minutes) for strictly View-Only family web access. You can revoke access anytime. Consumer smartwatches are NOT certified by Malaysia\'s MDA (KKM/SIRIM); motion, cold fingers, or watch battery below 10% can skew readings.',
                style: TextStyle(fontSize: 14, height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        CareBeaconButton(
          label: 'Got It · Close Help',
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    ),
  );
}
