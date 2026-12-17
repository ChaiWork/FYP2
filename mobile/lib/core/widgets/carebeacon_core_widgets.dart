import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/carebeacon_tokens.dart';
import 'bottom_padding.dart';

enum CareBeaconButtonVariant { primary, secondary, danger, ghost }

/// Standard CareBeacon AppBar matching Figma's calm header hierarchy.
class CareBeaconAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CareBeaconAppBar({
    super.key,
    required this.title,
    this.trailing,
    this.showBack = true,
    this.onBack,
  });

  final String title;
  final Widget? trailing;
  final bool showBack;
  final VoidCallback? onBack;

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      leadingWidth: showBack ? 64 : 0,
      leading: showBack
          ? Padding(
              padding: const EdgeInsets.only(left: 8),
              child: CareBeaconIconButton(
                icon: Icons.arrow_back_rounded,
                tooltip: 'Back',
                onPressed: onBack ?? () => Navigator.of(context).maybePop(),
              ),
            )
          : null,
      title: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge,
        overflow: TextOverflow.ellipsis,
      ),
      actions: trailing != null
          ? [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Center(child: trailing),
              ),
            ]
          : null,
    );
  }
}

/// Accessible >=48dp primary/secondary/danger button following Figma tokens.
class CareBeaconButton extends StatelessWidget {
  const CareBeaconButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = CareBeaconButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.fullWidth = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final CareBeaconButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) {
    final bool enabled = onPressed != null && !isLoading;

    final Color bg;
    final Color fg;
    final BorderSide side;

    switch (variant) {
      case CareBeaconButtonVariant.primary:
        bg = enabled ? CareBeaconColors.pine : CareBeaconColors.subtleWell;
        fg = enabled ? Colors.white : CareBeaconColors.inkSubtle;
        side = BorderSide.none;
      case CareBeaconButtonVariant.secondary:
        bg = CareBeaconColors.surface;
        fg = enabled ? CareBeaconColors.pine : CareBeaconColors.inkSubtle;
        side = BorderSide(
          color: enabled ? CareBeaconColors.pine : CareBeaconColors.border,
          width: 1.5,
        );
      case CareBeaconButtonVariant.danger:
        bg = enabled ? CareBeaconColors.highRisk : CareBeaconColors.highRiskBg;
        fg = enabled ? Colors.white : CareBeaconColors.highRisk;
        side = BorderSide.none;
      case CareBeaconButtonVariant.ghost:
        bg = Colors.transparent;
        fg = enabled ? CareBeaconColors.inkPrimary : CareBeaconColors.inkSubtle;
        side = const BorderSide(color: CareBeaconColors.border);
    }

    final child = Row(
      mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          ),
          const SizedBox(width: 10),
        ] else if (icon != null) ...[
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: fg,
            ),
          ),
        ),
      ],
    );

    return ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: CareBeaconSpacing.minTouchTarget,
        minWidth: fullWidth ? double.infinity : 0,
      ),
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: side,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: enabled ? onPressed : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            child: child,
          ),
        ),
      ),
    );
  }
}

/// Accessible 48x48dp icon button.
class CareBeaconIconButton extends StatelessWidget {
  const CareBeaconIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color = CareBeaconColors.inkPrimary,
    this.backgroundColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final Color color;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        label: tooltip,
        child: Material(
          color: backgroundColor ?? Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox(
              width: CareBeaconSpacing.minTouchTarget,
              height: CareBeaconSpacing.minTouchTarget,
              child: Icon(icon, color: color, size: 22),
            ),
          ),
        ),
      ),
    );
  }
}

/// Structured form text field implementing `/flutter-ui-essentials` keyboard, autofill & autocorrect rules.
class CareBeaconTextField extends StatelessWidget {
  const CareBeaconTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.helperText,
    this.errorText,
    this.keyboardType,
    this.autofillHints,
    this.textInputAction,
    this.onFieldSubmitted,
    this.validator,
    this.obscureText = false,
    this.autocorrect = false,
    this.textCapitalization = TextCapitalization.none,
    this.maxLines = 1,
    this.maxLength,
    this.inputFormatters,
    this.suffixIcon,
    this.suffixText,
    this.enabled = true,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final String? helperText;
  final String? errorText;
  final TextInputType? keyboardType;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final FormFieldValidator<String>? validator;
  final bool obscureText;
  final bool autocorrect;
  final TextCapitalization textCapitalization;
  final int maxLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;
  final Widget? suffixIcon;
  final String? suffixText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final bool isMultiline = maxLines > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: CareBeaconColors.inkPrimary,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          enabled: enabled,
          obscureText: obscureText,
          autocorrect: isMultiline ? true : autocorrect,
          textCapitalization: textCapitalization,
          // Per /flutter-ui-essentials: leave keyboardType & textInputAction unset on multiline fields
          keyboardType: isMultiline ? null : keyboardType,
          textInputAction: isMultiline ? null : textInputAction,
          autofillHints: autofillHints,
          onFieldSubmitted: onFieldSubmitted,
          validator: validator,
          maxLines: maxLines,
          maxLength: maxLength,
          inputFormatters: inputFormatters,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: hintText,
            helperText: helperText,
            errorText: errorText,
            counterText: '',
            suffixText: suffixText,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}

/// Primary CareBeacon surface card (`14px` radius, `1px` hairline border).
class CareBeaconCard extends StatelessWidget {
  const CareBeaconCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.backgroundColor = CareBeaconColors.surface,
    this.borderColor = CareBeaconColors.border,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color backgroundColor;
  final Color borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Container(
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: CareBeaconRadii.cardBorder,
        border: Border.all(color: borderColor, width: 1),
      ),
      child: onTap != null
          ? Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: CareBeaconRadii.cardBorder,
                onTap: onTap,
                child: Padding(padding: padding, child: child),
              ),
            )
          : Padding(padding: padding, child: child),
    );
    return content;
  }
}

class CareBeaconSectionHeader extends StatelessWidget {
  const CareBeaconSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.action,
  });

  final String title;
  final String? subtitle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: Theme.of(context).textTheme.bodySmall),
              ],
            ],
          ),
        ),
        ?action,
      ],
    );
  }
}

/// Reusable modal bottom sheet unfocusing active keyboards first (`/flutter-ui-essentials`).
Future<T?> showCareBeaconBottomSheet<T>({
  required BuildContext context,
  required String title,
  required Widget child,
}) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: CareBeaconColors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(CareBeaconRadii.modal)),
    ),
    builder: (ctx) {
      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.92,
        minChildSize: 0.4,
        builder: (_, scrollController) {
          return Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: CareBeaconColors.borderStrong,
                  borderRadius: CareBeaconRadii.pillBorder,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(ctx).textTheme.titleLarge,
                      ),
                    ),
                    CareBeaconIconButton(
                      icon: Icons.close_rounded,
                      tooltip: 'Close',
                      onPressed: () => Navigator.of(ctx).pop(),
                    ),
                  ],
                ),
              ),
              const Divider(),
              Expanded(
                child: Scrollbar(
                  controller: scrollController,
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: EdgeInsets.fromLTRB(
                      20,
                      16,
                      20,
                      BottomPadding.of(ctx, minimum: 24),
                    ),
                    child: child,
                  ),
                ),
              ),
            ],
          );
        },
      );
    },
  );
}

/// Accessible confirmation dialog for safety-critical actions (Ignore alert, Revoke caregiver, Cancel 999).
Future<bool> showCareBeaconConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Keep Active',
  bool isDestructive = false,
}) async {
  FocusManager.instance.primaryFocus?.unfocus();
  final result = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: CareBeaconColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: CareBeaconRadii.modalBorder,
      ),
      title: Text(title, style: Theme.of(ctx).textTheme.titleLarge),
      content: Text(message, style: Theme.of(ctx).textTheme.bodyMedium),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      actions: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CareBeaconButton(
              label: cancelLabel,
              variant: CareBeaconButtonVariant.secondary,
              onPressed: () => Navigator.of(ctx).pop(false),
            ),
            const SizedBox(height: 10),
            CareBeaconButton(
              label: confirmLabel,
              variant: isDestructive
                  ? CareBeaconButtonVariant.danger
                  : CareBeaconButtonVariant.primary,
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
          ],
        ),
      ],
    ),
  );
  return result ?? false;
}
