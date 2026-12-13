import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'tead_icons.dart';
import 'tead_layout.dart';

/// Tead List item (Figma: List item). Leading = Icon эсвэл Avatar.
///
/// ```dart
/// TeadListItem(title: 'Др. Бат-Эрдэнэ', subtitle: 'Дотрын · УНТЭ', avatar: 'БЭ', meta: '14:00', onTap: ...)
/// TeadListItem(title: 'Эмийн жагсаалт', icon: TeadIcons.pill, onTap: ...)
/// ```
class TeadListItem extends StatelessWidget {
  const TeadListItem({super.key, required this.title, this.subtitle, this.icon, this.avatar, this.leading, this.meta, this.onTap, this.trailing});

  final String title;
  final String? subtitle;

  /// Leading=Icon
  final IconData? icon;

  /// Leading=Avatar (эхний үсгүүд)
  final String? avatar;

  /// Өөр leading (Pill shape г.м.)
  final Widget? leading;
  final String? meta;
  final VoidCallback? onTap;

  /// Сумны оронд өөр зүйл
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final lead = leading ??
        (avatar != null
            ? TeadAvatar(initials: avatar!)
            : icon != null
                ? Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(TeadSize.radiusMd)),
                    child: Icon(icon, color: c.iconSecondary, size: 20),
                  )
                : null);
    return Material(
      color: c.bgSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(TeadSize.radiusLg), side: BorderSide(color: c.borderSubtle)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                if (lead != null) ...[lead, const SizedBox(width: 12)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: TeadText.labelLarge.copyWith(color: c.textPrimary)),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: TeadText.bodySmall.copyWith(color: c.textTertiary)),
                      ],
                    ],
                  ),
                ),
                if (meta != null) ...[const SizedBox(width: 8), Text(meta!, style: TeadText.labelSmall.copyWith(color: c.textTertiary))],
                if (trailing != null)
                  trailing!
                else if (onTap != null) ...[const SizedBox(width: 4), Icon(TeadIcons.chevronRight, color: c.iconSecondary, size: 20)],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
