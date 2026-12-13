import 'package:flutter/material.dart';

import '../core/i18n/strings.dart';
import '../core/theme/app_theme.dart';
import 'tead_icons.dart';

/// Tead Floating tab bar: 3 tab (Нүүр, Цаг авах, Эрүүл мэнд) + тусдаа AI товч.
/// Профайл tab-д байхгүй - Нүүрний зүүн дээд Profile button -> Цэс.
class FloatingTabBar extends StatelessWidget {
  const FloatingTabBar({super.key, required this.index, required this.onTap});

  /// 0 Нүүр, 1 Цаг авах, 2 Эрүүл мэнд, 3 AI
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final tabs = [
      (TeadIcons.home, context.t('home')),
      (TeadIcons.calendar, context.t('book')),
      (TeadIcons.heartPulse, context.t('health')),
    ];
    final shadow = [BoxShadow(color: Colors.black.withValues(alpha: 0.12), blurRadius: 16, offset: const Offset(0, 4))];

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
              child: Row(
                children: [
                  for (var i = 0; i < tabs.length; i++) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Expanded(
                      child: _Tab(icon: tabs[i].$1, label: tabs[i].$2, selected: index == i, onTap: () => onTap(i), position: '${i + 1}/4'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Semantics(
            button: true,
            selected: index == 3,
            label: 'AI, 4/4',
            child: GestureDetector(
              onTap: () => onTap(3),
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: index == 3 ? c.bgBrand : c.bgSurface,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.borderSubtle),
                  boxShadow: shadow,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(TeadIcons.assistant, color: index == 3 ? c.iconOnBrand : c.iconBrand),
                    Text('AI', style: TeadText.labelXSmall.copyWith(color: index == 3 ? c.textOnBrand : c.textBrand)),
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
  const _Tab({required this.icon, required this.label, required this.selected, required this.onTap, required this.position});

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String position;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final color = selected ? c.iconBrand : c.iconSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label, $position',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(TeadSize.radiusFull),
        child: Container(
          constraints: const BoxConstraints(minHeight: 56),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? c.bgBrandSubtle : Colors.transparent,
            borderRadius: BorderRadius.circular(TeadSize.radiusFull),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: 2),
              Text(label, style: TeadText.labelXSmall.copyWith(color: selected ? c.textBrand : c.textSecondary), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}
