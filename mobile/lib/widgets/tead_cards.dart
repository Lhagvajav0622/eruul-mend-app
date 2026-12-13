import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'tead_controls.dart';
import 'tead_icons.dart';

/// Энгийн карт: surface + subtle хүрээ + 16 радиус. Дарж болдог бол [onTap].
class TeadCard extends StatelessWidget {
  const TeadCard({super.key, required this.child, this.onTap, this.padding = const EdgeInsets.all(16), this.color, this.borderColor});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(TeadSize.radiusCard);
    return Material(
      color: color ?? c.bgSurface,
      shape: RoundedRectangleBorder(borderRadius: radius, side: BorderSide(color: borderColor ?? c.borderSubtle)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, borderRadius: radius, child: Padding(padding: padding, child: child)),
    );
  }
}

/// Дугуй дэвсгэртэй икон (Figma: Icon circle / Icon wrap)
class IconCircle extends StatelessWidget {
  const IconCircle(this.icon, {super.key, this.size = 40, this.iconSize, this.background, this.color, this.square = false});

  final IconData icon;
  final double size;
  final double? iconSize;
  final Color? background;
  final Color? color;

  /// Дугуй биш, 8-12 радиустай дөрвөлжин
  final bool square;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? c.bgBrandSubtle,
        shape: square ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: square ? BorderRadius.circular(size >= 44 ? TeadSize.radiusMd : TeadSize.radiusSm) : null,
      ),
      child: Icon(icon, size: iconSize ?? size * 0.5, color: color ?? c.iconBrand),
    );
  }
}

/// Икон + гарчиг + тайлбар мөр (OB.2 боломжууд, OB.5 зөвшөөрөл г.м.)
class FeatureRow extends StatelessWidget {
  const FeatureRow({super.key, required this.icon, required this.title, this.subtitle});

  final IconData icon;
  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        IconCircle(icon),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary)),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: TeadText.bodySmall.copyWith(color: c.textSecondary)),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Тайлбар мөр: жижиг икон + caption (Figma: Note)
class NoteRow extends StatelessWidget {
  const NoteRow({super.key, required this.text, this.icon = TeadIcons.info});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: c.iconSecondary),
        const SizedBox(width: 8),
        Expanded(child: Text(text, style: TeadText.caption.copyWith(color: c.textSecondary))),
      ],
    );
  }
}

/// Саарал дэвсгэртэй жагсаалт карт (2.5 "103 руу залга", 2.7 "Тэр болтол" г.м.)
class BulletCard extends StatelessWidget {
  const BulletCard({super.key, required this.items});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(TeadSize.radiusCard)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            Text(items[i].startsWith('•') ? items[i] : '•  ${items[i]}', style: TeadText.bodyMedium.copyWith(color: c.textSecondary)),
          ],
        ],
      ),
    );
  }
}

/// Tead Package card (Figma: Package card) - икон + гарчиг + тайлбар + сум
class PackageCard extends StatelessWidget {
  const PackageCard({super.key, required this.title, this.subtitle, this.icon = TeadIcons.clipboardList, this.onTap, this.trailing});

  final String title;
  final String? subtitle;
  final IconData? icon;
  final VoidCallback? onTap;

  /// Сумны оронд өөр зүйл (жишээ нь хуулах икон)
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TeadCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          if (icon != null) ...[IconCircle(icon!, size: 44, iconSize: 22, square: true), const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: TeadText.caption.copyWith(color: c.textSecondary)),
                ],
              ],
            ),
          ),
          trailing ?? (onTap != null ? Icon(TeadIcons.chevronRight, size: 20, color: c.iconSecondary) : const SizedBox.shrink()),
        ],
      ),
    );
  }
}

/// Tead Hospital card · Compact (Figma: Hospital card) - гарчиг + дэд мөр + сум
class HospitalCard extends StatelessWidget {
  const HospitalCard({super.key, required this.title, this.subtitle, this.onTap, this.selected = false, this.leading, this.trailing});

  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final bool selected;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TeadCard(
      onTap: onTap,
      color: selected ? c.bgSelected : null,
      borderColor: selected ? c.borderSelected : c.borderDefault,
      child: Row(
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 12)],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TeadText.labelLarge.copyWith(color: c.textPrimary)),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(subtitle!, style: TeadText.bodySmall.copyWith(color: c.textSecondary)),
                ],
              ],
            ),
          ),
          trailing ?? (onTap != null ? Icon(TeadIcons.chevronRight, size: 20, color: c.iconSecondary) : const SizedBox.shrink()),
        ],
      ),
    );
  }
}

enum UrgencyLevel { emergency, urgent, soon, selfCare }

/// Tead Urgency card (Figma: Urgency card) - AI үнэлгээний дүн (2.5-2.9)
class UrgencyCard extends StatelessWidget {
  const UrgencyCard({
    super.key,
    required this.level,
    required this.levelLabel,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.disclaimer,
  });

  final UrgencyLevel level;

  /// Хэмжүүрийн хажуудах жижиг шошго ("Өнөөдөр үзүүл")
  final String levelLabel;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String? disclaimer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg, accent, bar, border, icon, bars) = switch (level) {
      UrgencyLevel.emergency => (c.bgErrorSubtle, c.textError, c.bgError, c.urgencyEmergencyBar, c.borderErrorSubtle, TeadIcons.alertTriangle, 4),
      UrgencyLevel.urgent => (c.bgWarningSubtle, c.urgencyTodayText, c.bgWarning, c.urgencyTodayBar, c.borderWarningSubtle, TeadIcons.alertCircle, 3),
      UrgencyLevel.soon => (c.bgInfoSubtle, c.urgencySoonText, c.bgInfo, c.urgencySoonBar, c.borderInfoSubtle, TeadIcons.calendar, 2),
      UrgencyLevel.selfCare => (c.bgSuccessSubtle, c.urgencySelfCareText, c.bgSuccess, c.urgencySelfCareBar, c.borderSuccessSubtle, TeadIcons.home, 1),
    };
    return Semantics(
      container: true,
      label: '$levelLabel. $title',
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(TeadSize.radiusCard), border: Border.all(color: border)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconCircle(icon, background: accent, color: c.iconOnBrand),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ExcludeSemantics(
                        child: Row(
                          children: [
                            for (var i = 0; i < 4; i++) ...[
                              if (i > 0) const SizedBox(width: 3),
                              Container(width: 16, height: 6, decoration: BoxDecoration(color: i < bars ? bar : c.urgencyTrack, borderRadius: BorderRadius.circular(3))),
                            ],
                            const SizedBox(width: 8),
                            Flexible(child: Text(levelLabel, style: TeadText.labelSmall.copyWith(color: fg))),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(title, style: TeadText.headingH4.copyWith(color: c.textPrimary)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(body, style: TeadText.bodySmall.copyWith(color: c.textSecondary)),
            if (actionLabel != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  backgroundColor: level == UrgencyLevel.emergency ? c.bgError : c.bgBrand,
                  foregroundColor: c.textOnBrand,
                  minimumSize: const Size.fromHeight(44),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(TeadSize.radiusButton)),
                ),
                icon: Icon(level == UrgencyLevel.emergency ? TeadIcons.phone : TeadIcons.calendar, size: 20),
                label: Text(actionLabel!, style: TeadText.buttonMedium),
              ),
            ],
            if (disclaimer != null) ...[
              const SizedBox(height: 16),
              Text(disclaimer!, style: TeadText.caption.copyWith(color: c.textTertiary)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tead Emergency banner · Inline (Figma: Emergency banner) - "Амь насанд аюултай бол 103"
class EmergencyBanner extends StatelessWidget {
  const EmergencyBanner({super.key, required this.text, required this.onCall});

  final String text;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: BorderRadius.circular(TeadSize.radiusCard),
        border: Border.all(color: c.urgencyEmergencyBar, width: 1.5),
      ),
      child: Row(
        children: [
          Icon(TeadIcons.ambulance, size: 24, color: c.iconError),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: TeadText.bodySmallSemibold.copyWith(color: c.textPrimary))),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: onCall,
            style: FilledButton.styleFrom(
              backgroundColor: c.bgError,
              foregroundColor: c.textOnBrand,
              minimumSize: const Size(73, 36),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(TeadSize.radiusButton)),
            ),
            icon: const Icon(TeadIcons.phone, size: 18),
            label: Text('103', style: TeadText.buttonSmall),
          ),
        ],
      ),
    );
  }
}

/// Tead Symptom check card (Figma: Symptom check card) - нүүрний "Бие тань тавгүй байна уу?"
class SymptomCheckCard extends StatelessWidget {
  const SymptomCheckCard({super.key, required this.title, this.description, required this.buttonLabel, required this.onPressed});

  final String title;

  /// Type=Guest үед л тайлбар харагдана (Logged in-д null)
  final String? description;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: c.bgBrandSubtle,
        borderRadius: BorderRadius.circular(TeadSize.radiusCard),
        border: Border.all(color: c.borderBrandSubtle),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              IconCircle(TeadIcons.assistant, background: c.bgSurface, iconSize: 22),
              const SizedBox(width: 10),
              Expanded(child: Text(title, style: TeadText.headingH4.copyWith(color: c.textPrimary))),
            ],
          ),
          if (description != null) ...[
            const SizedBox(height: 12),
            Text(description!, style: TeadText.bodyMedium.copyWith(color: c.textSecondary)),
          ],
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: c.bgBrand,
              foregroundColor: c.textOnBrand,
              minimumSize: const Size.fromHeight(44),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(TeadSize.radiusButton)),
            ),
            icon: const Icon(TeadIcons.mic, size: 20),
            label: Text(buttonLabel, style: TeadText.buttonMedium),
          ),
        ],
      ),
    );
  }
}

enum MedState { upcoming, due, taken, missed }

/// Tead Medication card (Figma: Medication card) - 4.2b, 4.5
class MedicationCard extends StatelessWidget {
  const MedicationCard({
    super.key,
    required this.name,
    required this.dosage,
    required this.time,
    required this.state,
    this.statusLabel,
    this.onAction,
    this.reminder,
    this.onReminder,
  });

  final String name;
  final String dosage;

  /// Цагийн мөр: "08:00", "Одоо уух цаг", "Сануулга 20:00"
  final String time;
  final MedState state;

  /// Шошго эсвэл товчны текст: "Уусан 08:05", "Уусан", "Алгассан"
  final String? statusLabel;
  final VoidCallback? onAction;
  final bool? reminder;
  final ValueChanged<bool>? onReminder;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (iconBg, iconFg) = switch (state) {
      MedState.taken => (c.bgSuccessSubtle, c.iconSuccess),
      MedState.due => (c.bgSurface, c.iconWarning),
      MedState.missed => (c.bgErrorSubtle, c.iconError),
      MedState.upcoming => (c.bgBrandSubtle, c.iconBrand),
    };
    final due = state == MedState.due;
    Widget? trailing;
    if (due && onAction != null && statusLabel != null) {
      trailing = FilledButton.icon(
        onPressed: onAction,
        style: FilledButton.styleFrom(
          backgroundColor: c.bgBrand,
          foregroundColor: c.textOnBrand,
          minimumSize: const Size(64, 40),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(TeadSize.radiusButton)),
        ),
        icon: const Icon(TeadIcons.check, size: 18),
        label: Text(statusLabel!, style: TeadText.buttonSmall),
      );
    } else if (state == MedState.upcoming && onReminder != null) {
      trailing = Semantics(label: statusLabel ?? time, toggled: reminder ?? false, child: TeadSwitch(value: reminder ?? false, onChanged: onReminder));
    } else if (statusLabel != null) {
      final (bg, fg, icon) = switch (state) {
        MedState.taken => (c.bgSuccessSubtle, c.textSuccess, TeadIcons.check),
        MedState.missed => (c.bgErrorSubtle, c.textError, Icons.circle),
        _ => (c.bgSubtle, c.textSecondary, null),
      };
      trailing = Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(TeadSize.radiusFull), border: Border.all(color: bg)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[Icon(icon, size: icon == Icons.circle ? 6 : 12, color: fg), const SizedBox(width: 4)],
            Text(statusLabel!, style: TeadText.labelSmall.copyWith(color: fg)),
          ],
        ),
      );
    }
    return TeadCard(
      color: due ? c.bgWarningSubtle : null,
      borderColor: due ? c.bgWarning : c.borderDefault,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(TeadSize.radiusLg)),
            child: Icon(TeadIcons.pill, size: 22, color: iconFg),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: TeadText.labelLarge.copyWith(color: state == MedState.taken ? c.textSecondary : c.textPrimary)),
                const SizedBox(height: 2),
                Text(dosage, style: TeadText.bodySmall.copyWith(color: c.textTertiary)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(TeadIcons.clock, size: 14, color: due ? c.iconWarning : c.iconSecondary),
                    const SizedBox(width: 4),
                    Flexible(child: Text(time, style: TeadText.labelSmall.copyWith(color: due ? c.textWarning : c.textSecondary))),
                  ],
                ),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing],
        ],
      ),
    );
  }
}

/// Tead Home widget (Figma: Home widget) - нүүрний жижиг карт (1.2)
class HomeWidget extends StatelessWidget {
  const HomeWidget({super.key, required this.icon, required this.label, required this.value, required this.caption, this.onTap});

  final IconData icon;
  final String label;
  final String value;
  final String caption;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TeadCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 24, color: c.iconBrand),
          const SizedBox(height: 6),
          Text(label, style: TeadText.labelSmall.copyWith(color: c.textSecondary)),
          const SizedBox(height: 6),
          Text(value, style: TeadText.headingH2.copyWith(color: c.textPrimary)),
          const SizedBox(height: 6),
          Text(caption, style: TeadText.caption.copyWith(color: c.textSecondary)),
        ],
      ),
    );
  }
}

enum GlucoseLevel { normal, high, low }

/// Tead Glucose card (Figma: Glucose card) - 1.2, 4.8
class GlucoseCard extends StatelessWidget {
  const GlucoseCard({
    super.key,
    required this.title,
    required this.value,
    required this.unit,
    required this.status,
    required this.level,
    this.nfcLabel,
    this.onNfc,
    this.listenLabel,
    this.onListen,
  });

  final String title;
  final String value;
  final String unit;
  final String status;
  final GlucoseLevel level;
  final String? nfcLabel;
  final VoidCallback? onNfc;
  final String? listenLabel;
  final VoidCallback? onListen;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final statusColor = switch (level) {
      GlucoseLevel.normal => c.textSuccess,
      GlucoseLevel.high => c.textError,
      GlucoseLevel.low => c.textWarning,
    };
    return TeadCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(TeadIcons.droplet, size: 20, color: c.iconBrand),
              const SizedBox(width: 8),
              Expanded(child: Text(title, style: TeadText.labelSmall.copyWith(color: c.textSecondary))),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(value, style: TeadText.dataKPI.copyWith(color: c.textPrimary)),
              const SizedBox(width: 6),
              Text(unit, style: TeadText.bodyMedium.copyWith(color: c.textSecondary)),
            ],
          ),
          const SizedBox(height: 8),
          Text(status, style: TeadText.bodySmallSemibold.copyWith(color: statusColor)),
          if (onNfc != null || onListen != null) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (onNfc != null) PillButton(icon: TeadIcons.smartphoneNfc, label: nfcLabel ?? 'NFC', onTap: onNfc!, primary: true),
                if (onListen != null) PillButton(icon: TeadIcons.volume, label: listenLabel ?? '', onTap: onListen!),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Дугуй булантай жижиг товч (Glucose card, Listen button)
class PillButton extends StatelessWidget {
  const PillButton({super.key, required this.icon, required this.label, required this.onTap, this.primary = false});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = primary ? c.textOnBrand : c.textSecondary;
    return Material(
      color: primary ? c.bgBrand : c.bgSubtle,
      shape: const StadiumBorder(),
      child: InkWell(
        customBorder: const StadiumBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: fg),
              const SizedBox(width: 6),
              Text(label, style: TeadText.labelMedium.copyWith(color: fg)),
            ],
          ),
        ),
      ),
    );
  }
}

enum AlertType { info, success, warning, error }

/// Tead Alert (Figma: Alert)
class TeadAlert extends StatelessWidget {
  const TeadAlert({super.key, required this.type, required this.title, this.body});

  final AlertType type;
  final String title;
  final String? body;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (bg, fg, border, icon) = switch (type) {
      AlertType.info => (c.bgInfoSubtle, c.textInfo, c.borderInfoSubtle, TeadIcons.info),
      AlertType.success => (c.bgSuccessSubtle, c.iconSuccess, c.borderSuccessSubtle, TeadIcons.circleCheck),
      AlertType.warning => (c.bgWarningSubtle, c.iconWarning, c.borderWarningSubtle, TeadIcons.alertTriangle),
      AlertType.error => (c.bgErrorSubtle, c.iconError, c.borderErrorSubtle, TeadIcons.alertCircle),
    };
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(TeadSize.radiusLg), border: Border.all(color: border)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TeadText.bodySmallSemibold.copyWith(color: c.textPrimary)),
                  if (body != null) ...[
                    const SizedBox(height: 4),
                    Text(body!, style: TeadText.bodySmall.copyWith(color: c.textSecondary)),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tead Empty state (Figma: Empty state) - 6.x
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, this.body, this.action, this.iconColor, this.iconBackground});

  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;
  final Color? iconColor;
  final Color? iconBackground;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconCircle(icon, size: 64, iconSize: 28, background: iconBackground, color: iconColor),
          const SizedBox(height: 12),
          Text(title, textAlign: TextAlign.center, style: TeadText.headingH4.copyWith(color: c.textPrimary)),
          if (body != null) ...[
            const SizedBox(height: 12),
            Text(body!, textAlign: TextAlign.center, style: TeadText.bodySmall.copyWith(color: c.textTertiary)),
          ],
          if (action != null) ...[const SizedBox(height: 16), action!],
        ],
      ),
    );
  }
}

/// Хоёр баганат мэдээллийн мөр: зүүн талд шошго, баруун талд утга (3.9, 3.13 г.м.)
class InfoRow extends StatelessWidget {
  const InfoRow({super.key, required this.label, required this.value, this.icon, this.bold = false});

  final String label;
  final String value;
  final IconData? icon;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[Icon(icon, size: 20, color: c.iconSecondary), const SizedBox(width: 10)],
          Expanded(child: Text(label, style: TeadText.bodyMedium.copyWith(color: c.textSecondary))),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: (bold ? TeadText.bodyLargeSemibold : TeadText.bodyMediumSemibold).copyWith(color: c.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Хураангуй карт: "Огноо - Пү, 11/12 · 14:00" мөрүүд, хооронд нь зураас (3.4, 3.11, 3.13, 4.3d г.м.)
class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.rows, this.dashed = false});

  /// (шошго, утга, утгын өнгө)
  final List<(String, String, Color?)> rows;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TeadCard(
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 20, color: c.borderSubtle),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(rows[i].$1, style: TeadText.bodyMedium.copyWith(color: c.textSecondary))),
                const SizedBox(width: 12),
                Flexible(
                  flex: 2,
                  child: Text(rows[i].$2, textAlign: TextAlign.right, style: TeadText.bodyMediumSemibold.copyWith(color: rows[i].$3 ?? c.textPrimary)),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
