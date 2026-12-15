import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Tead Notification item (Figma: History -> Notification item). State = Unread / Read.
/// Уншаагүй үед brand-subtle дэвсгэр, тод гарчиг, brand цэгтэй. Өргөн 358 (mobile).
class NotificationItem extends StatelessWidget {
  const NotificationItem({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    required this.time,
    this.unread = false,
    this.unreadLabel,
    this.onTap,
  });

  /// Дэлгэц уншигчид зориулсан "Уншаагүй" текст (context.t('unread'))
  final String? unreadLabel;

  final IconData icon;
  final String title;
  final String? subtitle;
  final String time;
  final bool unread;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final radius = BorderRadius.circular(TeadSize.radiusCard);
    return Semantics(
      button: onTap != null,
      // Дэлгэц уншигчид "Уншаагүй" гэдгийг цэгээр биш үгээр хэлнэ
      hint: unread ? unreadLabel : null,
      child: Material(
        color: unread ? c.bgBrandSubtle : c.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: unread ? c.borderBrandSubtle : c.borderSubtle),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: unread ? c.bgSurface : c.bgSubtle,
                    borderRadius: BorderRadius.circular(TeadSize.radiusLg),
                  ),
                  child: Icon(icon, size: 20, color: unread ? c.iconBrand : c.iconSecondary),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: (unread ? TeadText.bodyMediumSemibold : TeadText.labelLarge).copyWith(color: c.textPrimary),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 2),
                        Text(subtitle!, style: TeadText.bodySmall.copyWith(color: c.textTertiary)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(time, style: TeadText.labelSmall.copyWith(color: c.textTertiary)),
                    if (unread) ...[
                      const SizedBox(height: 8),
                      Container(width: 8, height: 8, decoration: BoxDecoration(color: c.bgBrand, shape: BoxShape.circle)),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
