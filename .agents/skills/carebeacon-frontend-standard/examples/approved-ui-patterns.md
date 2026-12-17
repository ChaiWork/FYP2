# CareBeacon Approved UI Patterns (Verified Code Examples)

All code snippets below are taken directly from verified implementations in `D:\codingProject\FYP2\mobile\lib\`.

---

## 1. Left-Edge Semantic Rail Without `IntrinsicHeight` Overflow
**Source:** `mobile/lib/core/widgets/carebeacon_health_widgets.dart` (`RiskStatusBanner`, lines `130–168`)

```dart
return Container(
  decoration: BoxDecoration(
    color: CareBeaconColors.surface,
    borderRadius: CareBeaconRadii.cardBorder,
    border: Border.all(color: border, width: 1),
  ),
  clipBehavior: Clip.antiAlias,
  child: Stack(
    children: [
      // Signature CareBeacon 4.5px left semantic rail (Figma M3)
      Positioned(
        left: 0,
        top: 0,
        bottom: 0,
        width: 4.5,
        child: ColoredBox(color: railColor),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                HealthStatusBadge.fromRisk(risk.level),
                if (risk.dailyAlertCount > 0)
                  Text(
                    'Alert #${risk.dailyAlertCount} Today',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
              ],
            ),
            // ...
          ],
        ),
      ),
    ],
  ),
);
```

**Why it works:** Replaces brittle `IntrinsicHeight` rows with `Stack` + `Positioned`, preserving Figma's signature left-edge semantic rail while allowing `Wrap` and text blocks to reflow cleanly at `360×800` and `200%` text scaling.

---

## 2. Overflow-Safe Header + Non-Color-Only Status Badge
**Source:** `mobile/lib/ui/features/alerts/views/alerts_and_caregiver_screen.dart` (lines `187–216`)

```dart
Row(
  mainAxisAlignment: MainAxisAlignment.spaceBetween,
  children: [
    Expanded(
      child: Text(
        '6-Digit Pairing Code',
        style: Theme.of(context).textTheme.titleMedium,
        overflow: TextOverflow.ellipsis,
      ),
    ),
    const SizedBox(width: 8),
    Flexible(
      child: HealthStatusBadge(
        label: code.isExpired
            ? 'Expired'
            : 'Expires ${code.expiresAt.formattedTime}',
        icon: code.isExpired
            ? Icons.timer_off_outlined
            : Icons.timer_outlined,
        foreground: code.isExpired
            ? CareBeaconColors.highRisk
            : CareBeaconColors.pine,
        background: code.isExpired
            ? CareBeaconColors.highRiskBg
            : CareBeaconColors.pineSoft,
      ),
    ),
  ],
)
```

**Why it works:** Pairing `Expanded` on the title with `Flexible` + `overflow: TextOverflow.ellipsis` inside `HealthStatusBadge` eliminated the `204px` overflow caught during golden capture.

---

## 3. Edge-to-Edge Horizontal Strip Inside a Scrollable Page
**Source:** `mobile/lib/ui/features/health_trends/views/health_trends_screen.dart` (lines `35–123`)

```dart
Scrollbar(
  child: SingleChildScrollView(
    // No horizontal padding on scroll view so horizontal chip list is edge-to-edge
    padding: EdgeInsets.only(
      top: MediaQuery.viewPaddingOf(context).top + 14,
      bottom: BottomPadding.of(context, minimum: 24),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row( /* Section Title + 48dp Help button */ ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 50, // >= 48dp touch target floor
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: HealthMetricType.values.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final item = HealthMetricType.values[index];
              final selected = item == metric;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => viewModel.selectTrendMetric(item),
                child: /* 48dp+ pill chip */,
              );
            },
          ),
        ),
      ],
    ),
  ),
)
```

**Why it works:** Satisfies `/flutter-ui-essentials` scrolling rules (`BottomPadding`, `Scrollbar`, no `SafeArea` clipping, edge-to-edge horizontal chip list) while maintaining the `>= 48dp` touch target height.

---

## 4. Safety-Critical Confirm Modal + 15-Second Undo Snackbar (`CB_05_04`)
**Source:** `mobile/lib/ui/features/dashboard/views/dashboard_screen.dart` (lines `28–50`)

```dart
final confirmed = await showCareBeaconConfirmDialog(
  context: context,
  title: 'Ignore ${alert.title}?',
  message:
      'Ignoring 3 physiological alerts within 36 hours advises a clinic visit and notifies your linked caregiver (${viewModel.profile.emergencyContactName}). Watch-offline notices never count toward this limit. You can undo within 15 seconds.',
  confirmLabel: 'Confirm Ignore (15s Undo)',
  cancelLabel: 'Keep Alert Active',
  isDestructive: true,
);
if (!confirmed || !context.mounted) return;
final prev = viewModel.respondToAlert(alert.id, AlertResponseStatus.ignore);
if (prev == null) return;
ScaffoldMessenger.of(context).showSnackBar(
  SnackBar(
    duration: const Duration(seconds: 15),
    content: const Text('Alert marked as Ignore.'),
    action: SnackBarAction(
      label: 'Undo',
      textColor: CareBeaconColors.moderateRiskBorder,
      onPressed: () => viewModel.undoAlertResponse(prev),
    ),
  ),
);
```

**Why it works:** Enforces **H3 (User Control)** and **H5 (Error Prevention)** — prevents accidental dismissal of clinical alerts while giving clear attribution, 3-ignore warning context, and a 15-second reversible Undo.

---

## 5. AutofillGroup + Secure Credential Completion (`CB_01_01`)
**Source:** `mobile/lib/ui/features/authentication/views/sign_in_screen.dart` (lines `40–57`, `82–150`)

```dart
Future<void> _submit() async {
  FocusManager.instance.primaryFocus?.unfocus();
  if (!(_formKey.currentState?.validate() ?? false)) return;

  final result = await widget.viewModel.signIn(
    email: _emailController.text.trim(),
    password: _passwordController.text,
  );

  if (!mounted) return;
  if (result.success) {
    // Save credentials in Android Autofill only on verified sign-in
    TextInput.finishAutofillContext();
    context.go('/home');
  } else {
    setState(() => _authError = result.error);
  }
}
```

**Why it works:** Avoids saving failed passwords in Android password managers, dismisses focus cleanly before submission, and surfaces failures via `ErrorState` above the form.

---

## 6. Responsive 6-Metric Grid (`LayoutBuilder`)
**Source:** `mobile/lib/ui/features/dashboard/views/dashboard_screen.dart` (lines `192–225`)

```dart
LayoutBuilder(
  builder: (context, constraints) {
    final crossAxisCount = constraints.maxWidth >= 520 ? 3 : 2;
    final aspectRatio = constraints.maxWidth < 360 ? 0.88 : 1.02;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: metrics.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: aspectRatio,
      ),
      itemBuilder: (context, index) => VitalMetricCard(reading: metrics[index], ...),
    );
  },
)
```

**Why it works:** Adapts cleanly between 2-column compact phone layouts (`360px`–`412px`) and 3-column tablet/wide layouts (`>= 520px` within `600px` max content width).
