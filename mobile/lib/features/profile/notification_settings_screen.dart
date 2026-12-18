import '../../ui.dart';

/// 5.4 Мэдэгдлийн тохиргоо - Dashka
class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  static const _keys = ['appointment_reminders', 'medication_reminders'];
  final _on = <String, bool>{};
  String _channel = 'in_app';
  String? _email;
  bool _loaded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loaded) return;
    _loaded = true;
    final app = AppScope.of(context);
    for (final k in _keys) {
      _on[k] = app.notifOn(k);
    }
    _channel = app.notifChannel;
    _loadEmail();
  }

  Future<void> _loadEmail() async {
    try {
      final u = await AppScope.read(context).api.me();
      if (mounted) setState(() => _email = u.email);
    } catch (_) {}
  }

  bool get _hasEmail => (_email ?? '').trim().isNotEmpty;

  Future<void> _pick(String ch) async {
    if (ch == 'email' && !_hasEmail) {
      // И-мэйл хаяггүй бол и-мэйл сувгийг сонгож болохгүй
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(context.t('add_email_first')),
          action: SnackBarAction(
            label: context.t('add'),
            onPressed: () async {
              await context.push('/profile/personal');
              if (mounted) _loadEmail();
            },
          ),
        ),
      );
      return;
    }
    setState(() => _channel = ch);
  }

  void _save() {
    final channel = _channel == 'email' && !_hasEmail ? 'in_app' : _channel;
    AppScope.read(context).saveNotifSettings(_on, channel);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(child: Text(context.t('changes_saved'))),
          ],
        ),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rows = [
      ('appointment_reminders', '1_hour_before_the_visit', TeadIcons.calendar),
      ('medication_reminders', 'at_medication_time', TeadIcons.pill),
    ];
    return TeadPage(
      title: context.t('notifications'),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      gap: 12,
      children: [
        for (final (key, sub, icon) in rows)
          TeadCard(
            borderColor: c.borderDefault,
            child: Row(
              children: [
                Icon(icon, color: c.iconSecondary),
                const SizedBox(width: 12),
                Expanded(child: ToggleItem(title: context.t(key), subtitle: context.t(sub), value: _on[key] ?? true, onChanged: (v) => setState(() => _on[key] = v))),
              ],
            ),
          ),
        const SizedBox(height: 10),
        SectionHeader(title: context.t('channels')),
        Wrap(
          spacing: 8,
          children: [
            for (final ch in const ['in_app', 'sms', 'email'])
              TeadTag(label: ch == 'sms' ? 'SMS' : context.t(ch), large: true, selected: _channel == ch, onTap: () => _pick(ch)),
          ],
        ),
        if (_channel == 'email' && _hasEmail) Text(_email!, style: TeadText.bodyMedium.copyWith(color: c.textSecondary)),
        if (_channel != 'in_app') Text(context.t('channel_coming_soon'), style: TeadText.caption.copyWith(color: c.textTertiary)),
      ],
      bottom: [TeadButton(label: context.t('save'), onPressed: _save)],
    );
  }
}
