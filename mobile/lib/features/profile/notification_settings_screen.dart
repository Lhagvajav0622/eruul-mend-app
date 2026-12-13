import '../../ui.dart';

/// 5.4 Мэдэгдлийн тохиргоо — Dashka
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  final _on = <String, bool>{'appointment_reminders': true, 'medication_reminders': true, 'ai_follow_up_question': true, 'news_tips': false};
  String _channel = 'in_app';

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('appointment_reminders', '1_hour_before_the_visit', TeadIcons.calendar),
      ('medication_reminders', 'at_medication_time', TeadIcons.pill),
      ('ai_follow_up_question', 'after_3_days', TeadIcons.assistant),
      ('news_tips', 'health_tips', TeadIcons.info),
    ];
    return TeadPage(
      title: context.t('notifications'),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      gap: 12,
      children: [
        for (final (key, sub, icon) in rows)
          TeadCard(
            borderColor: context.colors.borderDefault,
            child: Row(
              children: [
                Icon(icon, color: context.colors.iconSecondary),
                const SizedBox(width: 12),
                Expanded(child: ToggleItem(title: context.t(key), subtitle: context.t(sub), value: _on[key]!, onChanged: (v) => setState(() => _on[key] = v))),
              ],
            ),
          ),
        const SizedBox(height: 10),
        SectionHeader(title: context.t('channels')),
        Wrap(
          spacing: 8,
          children: [
            for (final ch in const ['in_app', 'sms', 'email'])
              TeadTag(label: ch == 'sms' ? 'SMS' : context.t(ch), large: true, selected: _channel == ch, onTap: () => setState(() => _channel = ch)),
          ],
        ),
      ],
      // Backend-д мэдэгдлийн тохиргоо хадгалах API нэмэгдмэгц энд дуудна
      bottom: [TeadButton(label: context.t('save'), onPressed: () => context.pop())],
    );
  }
}
