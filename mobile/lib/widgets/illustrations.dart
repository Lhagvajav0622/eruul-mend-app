import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'tead_icons.dart';

/// Онбординг, хоосон төлөвийн энгийн зураглал. Зураг файл биш, дизайн системийн
/// өнгө, дүрсээр зурдаг тул харанхуй горим, өндөр ялгаралд өөрөө тохирно.
/// Дэлгэц уншигчид зөвхөн чимэглэл учраас унших шаардлагагүй (ExcludeSemantics).

/// OB.1 Нүүр зураг: голд зүрх, эргэн тойронд эмч, цаг, эм, AI
class WelcomeIllustration extends StatelessWidget {
  const WelcomeIllustration({super.key, this.height = 240});

  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: LayoutBuilder(builder: (context, box) {
          final w = box.maxWidth;
          final cx = w / 2;
          final cy = height / 2;
          Widget bubble(IconData icon, Color bg, Color fg, double x, double y, {double size = 56}) => Positioned(
                left: cx + x - size / 2,
                top: cy + y - size / 2,
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: bg,
                    shape: BoxShape.circle,
                    border: Border.all(color: c.bgSurface, width: 3),
                    boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 12, offset: const Offset(0, 4))],
                  ),
                  child: Icon(icon, size: size * 0.46, color: fg),
                ),
              );
          return Stack(
            clipBehavior: Clip.none,
            children: [
              // Арын дугуйнууд
              Positioned(left: cx - 110, top: cy - 110, child: _Circle(220, c.bgBrandSubtle)),
              Positioned(left: cx - 78, top: cy - 78, child: _Circle(156, c.bgSurface.withValues(alpha: 0.7))),
              // Голын зүрх
              Positioned(
                left: cx - 48,
                top: cy - 48,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: c.bgBrand,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [BoxShadow(color: c.bgBrand.withValues(alpha: 0.3), blurRadius: 24, offset: const Offset(0, 8))],
                  ),
                  child: Icon(TeadIcons.heartPulse, size: 52, color: c.iconOnBrand),
                ),
              ),
              bubble(TeadIcons.assistant, c.bgSurface, c.iconBrand, -104, -62),
              bubble(TeadIcons.calendar, c.bgSuccessSubtle, c.iconSuccess, 106, -58),
              bubble(TeadIcons.pill, c.bgWarningSubtle, c.iconWarning, 112, 64, size: 50),
              bubble(TeadIcons.stethoscope, c.bgInfoSubtle, c.textInfo, -108, 66, size: 50),
              Positioned(left: cx - 6, top: cy - 104, child: _Circle(12, c.urgencySelfCareBar)),
              Positioned(left: cx + 60, top: cy + 92, child: _Circle(10, c.urgencyTodayBar)),
              Positioned(left: cx - 70, top: cy + 100, child: _Circle(8, c.bgBrand)),
            ],
          );
        }),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const _Circle(this.size, this.color);

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      Container(width: size, height: size, decoration: BoxDecoration(color: color, shape: BoxShape.circle));
}

/// Зурагтай боломжийн карт: зүүн талд өнгөт дөрвөлжинд том дүрс, баруун талд гарчиг, тайлбар
class IllustratedFeature extends StatelessWidget {
  const IllustratedFeature({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    required this.background,
    required this.color,
    this.badge,
  });

  final IconData icon;
  final String title;
  final String body;
  final Color background;
  final Color color;

  /// Баруун доод буланд жижиг нэмэлт дүрс (жишээ нь цаг дээр зөв тэмдэг)
  final IconData? badge;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      container: true,
      label: '$title. $body',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.bgSurface,
            borderRadius: BorderRadius.circular(TeadSize.radiusCard),
            border: Border.all(color: c.borderSubtle),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(18)),
                      child: Icon(icon, size: 32, color: color),
                    ),
                    if (badge != null)
                      Positioned(
                        right: -4,
                        bottom: -4,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: c.bgSurface, width: 2)),
                          child: Icon(badge, size: 14, color: c.bgSurface),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary)),
                    const SizedBox(height: 4),
                    Text(body, style: TeadText.bodySmall.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Яаралтай байдлын 3 түвшин: улаан 103, улбар шар өнөөдөр, ногоон гэртээ
class UrgencyScale extends StatelessWidget {
  const UrgencyScale({super.key, required this.labels});

  /// [яаралтай, өнөөдөр, гэртээ]
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final items = [
      (TeadIcons.ambulance, c.urgencyEmergencyBg, c.urgencyEmergencyText, labels[0]),
      (TeadIcons.clock, c.urgencyTodayBg, c.urgencyTodayText, labels[1]),
      (TeadIcons.home, c.urgencySelfCareBg, c.urgencySelfCareText, labels[2]),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
              decoration: BoxDecoration(color: items[i].$2, borderRadius: BorderRadius.circular(TeadSize.radiusMd)),
              child: Column(
                children: [
                  Icon(items[i].$1, size: 26, color: items[i].$3),
                  const SizedBox(height: 6),
                  Text(items[i].$4, textAlign: TextAlign.center, style: TeadText.bodySmallSemibold.copyWith(color: items[i].$3)),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

/// Шинэ элемент гарч ирэхэд зөөлөн дээш гулсаж тодорно (чат мессеж, карт).
/// "Хөдөлгөөн багасгах" асаалттай бол шууд харуулна.
class Appear extends StatelessWidget {
  const Appear({super.key, required this.child, this.delay = Duration.zero});

  final Widget child;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 280) + delay,
      curve: Interval(delay.inMilliseconds / (280 + delay.inMilliseconds), 1, curve: Curves.easeOutCubic),
      builder: (_, t, c) => Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 12 * (1 - t)), child: c)),
      child: child,
    );
  }
}

/// Сонгосон багцын тэмдэг: ногоон хүрээ, зөв тэмдэг, нэр, үнэ (цаг авах алхам бүрт харагдана)
class SelectedPackageBanner extends StatelessWidget {
  const SelectedPackageBanner({super.key, required this.name, required this.price, required this.selectedLabel, this.items = const [], this.onClear});

  final String name;
  final String price;
  final String selectedLabel;
  final List<String> items;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Appear(
      child: Semantics(
        container: true,
        label: '$selectedLabel: $name, $price',
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: c.bgSuccessSubtle,
            borderRadius: BorderRadius.circular(TeadSize.radiusCard),
            border: Border.all(color: c.iconSuccess, width: 1.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(color: c.iconSuccess, shape: BoxShape.circle),
                    child: Icon(TeadIcons.check, size: 18, color: c.bgSurface),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(selectedLabel, style: TeadText.caption.copyWith(color: c.textSuccess)),
                        Text(name, style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary)),
                      ],
                    ),
                  ),
                  Text(price, style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary)),
                  if (onClear != null)
                    IconButton(onPressed: onClear, icon: Icon(TeadIcons.x, size: 18, color: c.iconSecondary), tooltip: MaterialLocalizations.of(context).deleteButtonTooltip),
                ],
              ),
              if (items.isNotEmpty) ...[
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final i in items)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: c.bgSurface, borderRadius: BorderRadius.circular(TeadSize.radiusFull)),
                        child: Text(i, style: TeadText.caption.copyWith(color: c.textSecondary)),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
