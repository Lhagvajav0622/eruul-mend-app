import '../../ui.dart';

/// 1.3 Мэдэгдэл - Anujin
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    // Жишээ мэдэгдлүүд (Figma). Backend-д мэдэгдлийн API нэмэгдмэгц солино.
    final items = [
      ('visits_2', TeadIcons.calendar, 'visit_in_1_hour', 'dr_bat_erdene_14_00', '10_min', '/book/mine'),
      ('meds', TeadIcons.pill, 'time_to_take_your_meds', 'paracetamol_20_00', '1_h', '/health/meds'),
      ('all', TeadIcons.stethoscope, 'feeling_better', 'assessment_from_3_days_ago', 'yesterday', '/ai/follow-up'),
      ('visits_2', TeadIcons.check, 'booking_confirmed', 'confirmed', 'yesterday', '/book/mine'),
    ];
    return TeadPage(
      title: context.t('notifications'),
      gap: 12,
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final f in const ['all', 'visits_2', 'meds'])
              TeadTag(label: context.t(f), large: true, selected: _filter == f, onTap: () => setState(() => _filter = f)),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (type, icon, title, sub, ago, to) in items)
              if (_filter == 'all' || _filter == type)
                TeadListItem(icon: icon, title: context.t(title), subtitle: context.t(sub), meta: context.t(ago), onTap: () => context.push(to)),
          ],
        ),
      ],
    );
  }
}
