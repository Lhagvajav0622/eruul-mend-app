import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/i18n/strings.dart';
import '../core/theme/app_theme.dart';
import 'tead_icons.dart';

/// Tead Floating tab bar: 3 tab (Нүүр, Цаг авах, Эрүүл мэнд) + тусдаа AI товч.
/// Профайл tab-д байхгүй - Нүүрний зүүн дээд Profile button -> Цэс.
/// Хөдөлгөөн: сонгосон tab-ын дэвсгэр гулсаж шилжинэ, дүрс бага зэрэг томорно,
/// дарахад товч жижгэрч, утас чичирнэ. "Хөдөлгөөн багасгах" асаалттай бол шууд солигдоно.
class FloatingTabBar extends StatelessWidget {
  const FloatingTabBar({super.key, required this.index, required this.onTap});

  /// 0 Нүүр, 1 Цаг авах, 2 Эрүүл мэнд, 3 AI
  final int index;
  final ValueChanged<int> onTap;

  static const _duration = Duration(milliseconds: 320);

  void _tap(int i) {
    HapticFeedback.selectionClick();
    onTap(i);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final still = MediaQuery.disableAnimationsOf(context);
    final d = still ? Duration.zero : _duration;
    final tabs = [
      (TeadIcons.home, context.t('home')),
      (TeadIcons.calendar, context.t('book')),
      (TeadIcons.heartPulse, context.t('health')),
    ];
    final shadow = [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 4))];
    final aiSelected = index == 3;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: c.bgSurface,
                borderRadius: BorderRadius.circular(TeadSize.radiusFull),
                border: Border.all(color: c.borderSubtle),
                boxShadow: shadow,
              ),
              child: Stack(
                children: [
                  // Гулсдаг сонголтын дэвсгэр (AI сонгогдсон үед алга болно)
                  Positioned.fill(
                    child: AnimatedOpacity(
                      opacity: aiSelected ? 0 : 1,
                      duration: d,
                      child: AnimatedAlign(
                        alignment: Alignment(-1 + (index.clamp(0, 2)) * 1.0, 0),
                        duration: d,
                        curve: Curves.easeOutBack,
                        child: FractionallySizedBox(
                          widthFactor: 1 / tabs.length,
                          heightFactor: 1,
                          child: Container(
                            decoration: BoxDecoration(color: c.bgBrandSubtle, borderRadius: BorderRadius.circular(TeadSize.radiusFull)),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < tabs.length; i++)
                        Expanded(
                          child: _Tab(
                            icon: tabs[i].$1,
                            label: tabs[i].$2,
                            selected: index == i,
                            onTap: () => _tap(i),
                            position: '${i + 1}/4',
                            duration: d,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            button: true,
            selected: aiSelected,
            label: 'AI, 4/4',
            child: _Pressable(
              onTap: () => _tap(3),
              child: AnimatedContainer(
                duration: d,
                curve: Curves.easeOutCubic,
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: aiSelected ? c.bgBrand : c.bgSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.borderSubtle),
                  boxShadow: shadow,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedScale(
                      scale: aiSelected ? 1.12 : 1,
                      duration: d,
                      curve: Curves.easeOutBack,
                      child: Icon(TeadIcons.assistant, color: aiSelected ? c.iconOnBrand : c.iconBrand),
                    ),
                    AnimatedDefaultTextStyle(
                      duration: d,
                      style: TeadText.labelXSmall.copyWith(color: aiSelected ? c.textOnBrand : c.textBrand),
                      child: const Text('AI'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({required this.icon, required this.label, required this.selected, required this.onTap, required this.position, required this.duration});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String position;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label, $position',
      excludeSemantics: true,
      child: _Pressable(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          color: Colors.transparent,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedScale(
                scale: selected ? 1.12 : 1,
                duration: duration,
                curve: Curves.easeOutBack,
                child: TweenAnimationBuilder<Color?>(
                  tween: ColorTween(end: selected ? c.iconBrand : c.iconSecondary),
                  duration: duration,
                  builder: (_, color, __) => Icon(icon, color: color, size: 24),
                ),
              ),
              const SizedBox(height: 2),
              AnimatedDefaultTextStyle(
                duration: duration,
                style: TeadText.labelXSmall.copyWith(color: selected ? c.textBrand : c.textSecondary),
                child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Дарахад бага зэрэг жижгэрч, тавихад буцна
class _Pressable extends StatefulWidget {
  const _Pressable({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _down = false;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _down = true),
      onTapCancel: () => setState(() => _down = false),
      onTapUp: (_) => setState(() => _down = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _down ? 0.92 : 1,
        duration: still ? Duration.zero : const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}
