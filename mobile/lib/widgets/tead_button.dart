import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// destructive - улаан дэвсгэртэй, danger - улаан текст (Tertiary + Destructive), link - brand өнгөтэй текст
enum TeadButtonType { primary, secondary, tertiary, destructive, danger, link }

/// Figma Button Size: sm 36, md 40, lg 44, xl 48
enum TeadButtonSize { sm, md, lg, xl }

/// Tead Button (Figma: Buttons -> Button). Default нь xl (48).
class TeadButton extends StatelessWidget {
  const TeadButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.type = TeadButtonType.primary,
    this.size = TeadButtonSize.xl,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final TeadButtonType type;
  final TeadButtonSize size;
  final IconData? icon;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final disabled = onPressed == null && !loading;
    final (bg, fg, border) = switch (type) {
      TeadButtonType.primary => (c.bgBrand, c.textOnBrand, null),
      TeadButtonType.secondary => (c.bgSurface, c.textSecondary, c.borderStrong),
      TeadButtonType.tertiary => (Colors.transparent, c.textSecondary, null),
      TeadButtonType.destructive => (c.bgError, c.textOnBrand, null),
      TeadButtonType.danger => (Colors.transparent, c.textError, null),
      TeadButtonType.link => (Colors.transparent, c.textBrand, null),
    };
    final filled = type == TeadButtonType.primary || type == TeadButtonType.secondary || type == TeadButtonType.destructive;
    final (height, padH, gap, textStyle) = switch (size) {
      TeadButtonSize.sm => (36.0, 12.0, 4.0, TeadText.buttonSmall),
      TeadButtonSize.md => (40.0, 16.0, 4.0, TeadText.buttonSmall),
      TeadButtonSize.lg => (44.0, 16.0, 6.0, TeadText.buttonMedium),
      TeadButtonSize.xl => (48.0, 20.0, 6.0, TeadText.buttonMedium),
    };
    final isLink = type == TeadButtonType.link;
    final fgNow = disabled ? c.textDisabled : fg;
    final bgNow = disabled && filled ? c.bgDisabled : bg;
    final borderNow = disabled && filled ? c.borderDisabled : border;
    final radius = BorderRadius.circular(TeadSize.radiusButton);

    final child = loading
        ? SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: fg))
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 20, color: fgNow), SizedBox(width: gap)],
              Flexible(child: Text(label, style: textStyle.copyWith(color: fgNow), textAlign: TextAlign.center)),
            ],
          );

    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        width: expand && !isLink ? double.infinity : null,
        height: isLink ? null : height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: filled && !disabled ? const [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))] : null,
          ),
          child: Material(
            color: bgNow,
            shape: RoundedRectangleBorder(borderRadius: radius, side: borderNow == null ? BorderSide.none : BorderSide(color: borderNow)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: loading ? null : onPressed,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: isLink ? 0 : padH),
                child: Center(widthFactor: 1, heightFactor: isLink ? 1 : null, child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
