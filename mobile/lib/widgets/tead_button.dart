import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// destructive - улаан дэвсгэртэй, danger - улаан текст (Tertiary + Destructive)
enum TeadButtonType { primary, secondary, tertiary, destructive, danger }

/// Tead Button (Figma: Buttons -> Button). Өндөр 48 (xl) - touch target ≥ 44.
class TeadButton extends StatelessWidget {
  const TeadButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = TeadButtonType.primary,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final TeadButtonType type;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg, border) = switch (type) {
      TeadButtonType.primary => (c.bgBrand, c.textOnBrand, Colors.transparent),
      TeadButtonType.secondary => (c.bgSurface, c.textPrimary, c.borderDefault),
      TeadButtonType.tertiary => (Colors.transparent, c.textBrand, Colors.transparent),
      TeadButtonType.destructive => (c.bgError, c.textOnBrand, Colors.transparent),
      TeadButtonType.danger => (Colors.transparent, c.textError, Colors.transparent),
    };
    final fgNow = onPressed == null && !loading ? c.textDisabled : fg;
    final child = loading
        ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: fg))
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 20, color: fgNow), const SizedBox(width: 8)],
              Flexible(child: Text(label, style: TeadText.buttonMedium.copyWith(color: fgNow), textAlign: TextAlign.center)),
            ],
          );

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        width: expand ? double.infinity : null,
        child: TextButton(
          onPressed: loading ? null : onPressed,
          style: TextButton.styleFrom(
            backgroundColor: onPressed == null ? c.bgDisabled : bg,
            foregroundColor: fg,
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(TeadSize.radiusButton),
              side: BorderSide(color: border),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
