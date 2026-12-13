import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Tead List item (Figma: History → List item)
class TeadListItem extends StatelessWidget {
  const TeadListItem({super.key, required this.title, this.subtitle, this.icon, this.meta, this.onTap});

  final String title;
  final String? subtitle;
  final IconData? icon;
  final String? meta;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.bgSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(TeadSize.radiusLg), side: BorderSide(color: c.borderSubtle)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(TeadSize.spaceCardPadding),
          child: Row(
            children: [
              if (icon != null) ...[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(TeadSize.radiusMd)),
                  child: Icon(icon, color: c.iconSecondary, size: 22),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary)),
                    if (subtitle != null) Text(subtitle!, style: TeadText.bodySmall.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              if (meta != null) Text(meta!, style: TeadText.labelSmall.copyWith(color: c.textSecondary)),
              if (onTap != null) Icon(Icons.chevron_right, color: c.iconSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
