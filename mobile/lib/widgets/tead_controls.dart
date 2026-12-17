import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import 'tead_icons.dart';

/// Tead Tag (Figma: Tag). Сонгогдох боломжтой шошго, жишээ нь "Аа Том".
class TeadTag extends StatelessWidget {
  const TeadTag({super.key, required this.label, this.selected = false, this.onTap, this.icon, this.large = false, this.expand = false});

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final IconData? icon;

  /// Size=md (32) эсвэл sm (28)
  final bool large;

  /// Мөрийг дүүргэх (Row дотор Expanded-тай)
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = selected ? c.textBrand : c.textSecondary;
    return Semantics(
      button: onTap != null,
      selected: selected,
      child: Material(
        color: selected ? c.bgBrandSubtle : c.bgSurface,
        shape: StadiumBorder(side: BorderSide(color: selected ? c.borderBrand : c.borderStrong)),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: large ? 32 : 28,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: large ? 12 : 10),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if ((selected && !expand) || icon != null) ...[
                    Icon(icon ?? TeadIcons.check, size: 16, color: fg),
                    SizedBox(width: large ? 6 : 4),
                  ],
                  Flexible(
                    child: Text(label, style: (large ? TeadText.labelMedium : TeadText.labelSmall).copyWith(color: fg), overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum BadgeColor { gray, brand, success, warning, error, info }

/// Tead Badge (Figma: Badge). Төлөв харуулах жижиг шошго.
class TeadBadge extends StatelessWidget {
  const TeadBadge({super.key, required this.label, this.color = BadgeColor.gray, this.icon, this.trailingIcon, this.onTap, this.large = false});

  final String label;
  final BadgeColor color;
  final IconData? icon;
  final IconData? trailingIcon;
  final VoidCallback? onTap;

  /// Size=lg (28) эсвэл md (22)
  final bool large;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg, border) = switch (color) {
      BadgeColor.gray => (c.bgSubtle, c.textSecondary, c.borderDefault),
      BadgeColor.brand => (c.bgBrandSubtle, c.textBrand, c.borderBrandSubtle),
      BadgeColor.success => (c.bgSuccessSubtle, c.textSuccess, c.borderSuccessSubtle),
      BadgeColor.warning => (c.bgWarningSubtle, c.textWarning, c.borderWarningSubtle),
      BadgeColor.error => (c.bgErrorSubtle, c.textError, c.borderErrorSubtle),
      BadgeColor.info => (c.bgInfoSubtle, c.textInfo, c.borderInfoSubtle),
    };
    final style = (large ? TeadText.labelMedium : TeadText.labelSmall).copyWith(color: fg);
    final body = Padding(
      padding: EdgeInsets.symmetric(horizontal: large ? 12 : 8, vertical: large ? 4 : 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: large ? 14 : 12, color: fg), const SizedBox(width: 4)],
          Flexible(child: Text(label, style: style, overflow: TextOverflow.ellipsis)),
          if (trailingIcon != null) ...[const SizedBox(width: 4), Icon(trailingIcon, size: large ? 14 : 12, color: fg)],
        ],
      ),
    );
    return Material(
      color: bg,
      shape: StadiumBorder(side: BorderSide(color: border)),
      child: onTap == null
          ? body
          : InkWell(
              customBorder: const StadiumBorder(),
              onTap: onTap,
              child: ConstrainedBox(constraints: const BoxConstraints(minHeight: 44), child: Center(widthFactor: 1, child: body)),
            ),
    );
  }
}

/// Tead Date chip (Figma: Date chip) - 3.5 Огноо, цаг. "Лх / 28"
class DateChip extends StatelessWidget {
  const DateChip({super.key, required this.weekday, required this.day, this.selected = false, this.disabled = false, this.onTap});

  final String weekday;
  final String day;
  final bool selected;
  final bool disabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = disabled ? c.textDisabled : (selected ? c.textOnBrand : c.textPrimary);
    // Мөрөнд зэрэгцэхэд хооронд нь 4px зай үлдэнэ
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Semantics(
      button: true,
      selected: selected,
      enabled: !disabled,
      child: Material(
        color: disabled ? c.bgDisabled : (selected ? c.bgBrand : c.bgSurface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TeadSize.radiusLg),
          side: BorderSide(color: disabled ? c.borderDisabled : (selected ? c.bgBrand : c.borderDefault)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(TeadSize.radiusLg),
          onTap: disabled ? null : onTap,
          child: SizedBox(
            width: 56,
            height: 62,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(weekday, style: TeadText.caption.copyWith(color: disabled ? c.textDisabled : (selected ? c.textOnBrand : c.textTertiary))),
                const SizedBox(height: 2),
                Text(day, style: TeadText.labelLarge.copyWith(color: fg)),
              ],
            ),
          ),
        ),
      ),
    ),
    );
  }
}

/// Tead Time slot (Figma: Time slot) - "14:30"
class TimeSlot extends StatelessWidget {
  const TimeSlot({super.key, required this.time, this.selected = false, this.disabled = false, this.onTap});

  final String time;
  final bool selected;
  final bool disabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      enabled: !disabled,
      child: Material(
        color: disabled ? c.bgDisabled : (selected ? c.bgBrand : c.bgSurface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TeadSize.radiusMd),
          side: BorderSide(color: disabled ? c.borderDisabled : (selected ? c.bgBrand : c.borderStrong)),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(TeadSize.radiusMd),
          onTap: disabled ? null : onTap,
          child: SizedBox(
            height: 40,
            child: Center(
              child: Text(
                time,
                style: TeadText.labelMedium.copyWith(
                  color: disabled ? c.textDisabled : (selected ? c.textOnBrand : c.textPrimary),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tead Toggle (Figma: Toggle item -> Control). 44×24
class TeadSwitch extends StatelessWidget {
  const TeadSwitch({super.key, required this.value, this.onChanged});

  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return GestureDetector(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: 44,
        height: 24,
        padding: const EdgeInsets.symmetric(horizontal: 2),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        decoration: BoxDecoration(color: value ? c.bgBrand : c.bgMuted, borderRadius: BorderRadius.circular(TeadSize.radiusFull)),
        child: Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: c.iconOnBrand,
            shape: BoxShape.circle,
            boxShadow: const [
              BoxShadow(color: Color(0x1A000000), blurRadius: 3, offset: Offset(0, 1)),
              BoxShadow(color: Color(0x1A000000), blurRadius: 2, spreadRadius: -1, offset: Offset(0, 1)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tead Toggle item: гарчиг + тайлбар + switch. Мөрийг бүхэлд нь дарж болно.
class ToggleItem extends StatelessWidget {
  const ToggleItem({super.key, required this.title, this.subtitle, required this.value, required this.onChanged});

  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return MergeSemantics(
      child: Semantics(
        toggled: value,
        child: InkWell(
          onTap: () => onChanged(!value),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: TeadText.labelMedium.copyWith(color: c.textSecondary)),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: TeadText.bodySmall.copyWith(color: c.textTertiary)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ExcludeSemantics(child: TeadSwitch(value: value, onChanged: onChanged)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tead Progress bar. value: 0..1
class TeadProgressBar extends StatelessWidget {
  const TeadProgressBar({super.key, required this.value, this.label});

  final double value;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final pct = '${(value * 100).round()}%';
    return Semantics(
      label: label,
      value: pct,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null) ...[
            Row(
              children: [
                Expanded(child: Text(label!, style: TeadText.labelMedium.copyWith(color: c.textSecondary))),
                Text(pct, style: TeadText.labelMedium.copyWith(color: c.textPrimary)),
              ],
            ),
            const SizedBox(height: 8),
          ],
          ClipRRect(
            borderRadius: BorderRadius.circular(TeadSize.radiusFull),
            child: LinearProgressIndicator(value: value.clamp(0, 1), minHeight: 8, color: c.bgBrand, backgroundColor: c.bgMuted),
          ),
        ],
      ),
    );
  }
}

/// Tead Stepper (Figma: Stepper) - 3.x захиалгын алхам, 4.3 эм нэмэх.
class TeadStepper extends StatelessWidget {
  const TeadStepper({super.key, required this.steps, required this.current});

  /// Алхмын нэрс
  final List<String> steps;

  /// 1-ээс эхэлнэ
  final int current;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final children = <Widget>[];
    for (var i = 0; i < steps.length; i++) {
      final n = i + 1;
      final done = n < current;
      final active = n == current;
      children.add(SizedBox(
        width: 72,
        child: Column(
          children: [
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: done ? c.bgBrand : (active ? c.bgBrandSubtle : c.bgSurface),
                shape: BoxShape.circle,
                border: done ? null : Border.all(color: active ? c.borderBrand : c.borderDefault, width: active ? 2 : 1),
              ),
              child: done
                  ? Icon(TeadIcons.check, size: 16, color: c.iconOnBrand)
                  : Text('$n', style: TeadText.labelSmall.copyWith(color: active ? c.textBrand : c.textTertiary)),
            ),
            const SizedBox(height: 8),
            Text(
              steps[i],
              textAlign: TextAlign.center,
              style: TeadText.caption.copyWith(color: active ? c.textPrimary : (done ? c.textSecondary : c.textTertiary)),
            ),
          ],
        ),
      ));
      if (i < steps.length - 1) {
        children.add(Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 13),
            child: Container(height: 2, color: done ? c.bgBrand : c.bgMuted),
          ),
        ));
      }
    }
    return Semantics(
      label: '$current/${steps.length} · ${steps[current - 1]}',
      child: ExcludeSemantics(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: children)),
    );
  }
}

/// Tead Option card (Figma: Option card) - радио сонголттой карт (OB.3).
class OptionCard extends StatelessWidget {
  const OptionCard({
    super.key,
    required this.title,
    this.subtitle,
    required this.selected,
    required this.onTap,
    this.multi = false,
    this.icon,
    this.iconBackground,
    this.iconColor,
  });

  /// Зүүн талын өнгөт дүрс (заавал биш)
  final IconData? icon;
  final Color? iconBackground;
  final Color? iconColor;

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  /// Олон сонголттой бол дөрвөлжин checkbox
  final bool multi;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? c.bgSelected : c.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(TeadSize.radiusXl),
          side: BorderSide(color: selected ? c.borderSelected : c.borderDefault, width: selected ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(TeadSize.radiusXl),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                if (icon != null) ...[
                  ExcludeSemantics(
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(color: iconBackground ?? c.bgBrandSubtle, borderRadius: BorderRadius.circular(14)),
                      child: Icon(icon, size: 26, color: iconColor ?? c.iconBrand),
                    ),
                  ),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary)),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: TeadText.bodySmall.copyWith(color: c.textTertiary)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: selected ? c.bgBrand : c.bgSurface,
                    shape: BoxShape.circle,
                    border: selected ? null : Border.all(color: c.borderStrong),
                  ),
                  alignment: Alignment.center,
                  child: !selected
                      ? null
                      : multi
                          ? Icon(TeadIcons.check, size: 14, color: c.iconOnBrand)
                          : Container(width: 8, height: 8, decoration: BoxDecoration(color: c.iconOnBrand, shape: BoxShape.circle)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tead Pain scale (Figma: Pain scale) - 2.4. 0..10
class PainScale extends StatelessWidget {
  const PainScale({super.key, required this.title, required this.value, required this.onChanged, this.minLabel, this.maxLabel});

  final String title;
  final int? value;
  final ValueChanged<int> onChanged;
  final String? minLabel;
  final String? maxLabel;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: TeadText.headingH4.copyWith(color: c.textPrimary)),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var i = 0; i <= 10; i++) ...[
              if (i > 0) const SizedBox(width: 4),
              Expanded(
                child: Semantics(
                  button: true,
                  selected: value == i,
                  label: '$i',
                  child: Material(
                    color: value == i ? c.bgBrand : c.bgSurface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(TeadSize.radiusSm),
                      side: BorderSide(color: value == i ? c.borderBrand : c.borderDefault),
                    ),
                    child: InkWell(
                      onTap: () => onChanged(i),
                      child: SizedBox(
                        height: 44,
                        child: Center(
                          child: Text('$i', style: TeadText.labelMedium.copyWith(color: value == i ? c.textOnBrand : c.textPrimary)),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        if (minLabel != null || maxLabel != null) ...[
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(minLabel ?? '', style: TeadText.caption.copyWith(color: c.textTertiary)),
              Text(maxLabel ?? '', style: TeadText.caption.copyWith(color: c.textTertiary)),
            ],
          ),
        ],
      ],
    );
  }
}

/// Segment control (Figma: Segment) - "Шинэ цаг | Миний захиалгууд"
class TeadSegment extends StatelessWidget {
  const TeadSegment({super.key, required this.labels, required this.index, required this.onChanged});

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final still = MediaQuery.disableAnimationsOf(context);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: c.bgMuted, borderRadius: BorderRadius.circular(TeadSize.radiusLg)),
      child: Stack(
        children: [
          // Сонгосон хэсгийн цагаан "thumb" нь гулсаж шилжинэ
          AnimatedAlign(
            alignment: Alignment(labels.length == 1 ? 0 : -1 + 2 * index / (labels.length - 1), 0),
            duration: still ? Duration.zero : const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            child: FractionallySizedBox(
              widthFactor: 1 / labels.length,
              child: Container(
                height: 40,
                decoration: BoxDecoration(
                  color: c.bgSurface,
                  borderRadius: BorderRadius.circular(9),
                  boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 3, offset: Offset(0, 1))],
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (var i = 0; i < labels.length; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == index,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(9),
                      onTap: () {
                        if (i != index) HapticFeedback.selectionClick();
                        onChanged(i);
                      },
                      child: SizedBox(
                        height: 40,
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: still ? Duration.zero : const Duration(milliseconds: 200),
                            style: TeadText.labelMedium.copyWith(color: i == index ? c.textPrimary : c.textSecondary),
                            child: Text(labels[i]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
