import '../../ui.dart';

/// 1.3 Мэдэгдэл - Anujin
/// Figma Hi-Fi: 1 · Нүүр -> 1.3 (Бүгд), 1.3b (Цаг), 1.3c (Эм), 1.3d (Дэлгэрэнгүй), 1.3e (Хоосон), 1.3f (Эм · хоосон)
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

enum _Filter { all, visit, med }

enum _Kind { visit, med, ai }

enum _Group { today, yesterday, earlier }

class _Notif {
  const _Notif({
    required this.id,
    required this.kind,
    required this.group,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.time,
    this.unread = false,
    this.route,
  });

  final String id;
  final _Kind kind;
  final _Group group;
  final IconData icon;
  final String Function(BuildContext) title;
  final String Function(BuildContext) subtitle;
  final String Function(BuildContext) time;
  final bool unread;

  /// null бол мэдэгдлийн дэлгэрэнгүй (1.3d) нээгдэнэ
  final String? route;
}

/// Жишээ өгөгдөл (Figma 1.3-тай ижил)
List<_Notif> _load() => [
      _Notif(
        id: 'visit-reminder',
        kind: _Kind.visit,
        group: _Group.today,
        icon: TeadIcons.calendar,
        title: (c) => c.t('visit_in_1_hour'),
        subtitle: (c) => c.t('dr_bat_erdene_14_00'),
        time: (c) => c.t('10_min'),
        unread: true,
        route: '/book/detail/A-2041',
      ),
      _Notif(
        id: 'med-evening',
        kind: _Kind.med,
        group: _Group.today,
        icon: TeadIcons.pill,
        title: (c) => c.t('time_to_take_your_meds'),
        subtitle: (c) => '${c.t('paracetamol')} · 20:00',
        time: (c) => c.t('1_h'),
        unread: true,
        route: '/health/meds',
      ),
      _Notif(
        id: 'ai-follow-up',
        kind: _Kind.ai,
        group: _Group.yesterday,
        icon: TeadIcons.stethoscope,
        title: (c) => c.t('feeling_better'),
        subtitle: (c) => c.t('assessment_3_days_ago'),
        time: (c) => c.t('yesterday'),
        unread: true,
        route: '/ai/follow-up',
      ),
      _Notif(
        id: 'med-morning',
        kind: _Kind.med,
        group: _Group.yesterday,
        icon: TeadIcons.pill,
        title: (c) => c.t('morning_meds_taken'),
        subtitle: (c) => '${c.t('omeprazole')} · 08:00',
        time: (c) => c.t('yesterday'),
        route: '/health/meds',
      ),
      _Notif(
        id: 'booking-confirmed',
        kind: _Kind.visit,
        group: _Group.earlier,
        icon: TeadIcons.circleCheck,
        title: (c) => c.t('booking_confirmed'),
        subtitle: (c) => '11/05 · #A-2041',
        time: (c) => '11/05',
      ),
    ];

class _NotificationsScreenState extends State<NotificationsScreen> {
  _Filter _filter = _Filter.all;
  final Set<String> _read = {};
  List<_Notif>? _items;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_items != null || _loading) return;
    if (GoRouterState.of(context).uri.queryParameters['empty'] == '1') {
      _items = [];
    } else if (demoMode) {
      _items = _load();
    } else {
      _fetch();
    }
  }

  bool _loading = false;

  /// Backend-ээс: ойрын цаг, эм уух цаг, цуцлагдсан цаг
  Future<void> _fetch() async {
    _loading = true;
    final api = AppScope.read(context).api;
    List<_Notif> items;
    try {
      final app = AppScope.read(context);
      // Тохиргоонд унтраасан төрлийг харуулахгүй
      final list = (await api.notifications()).where((n) {
        if (n.kind == 'MEDICATION') return app.notifOn('medication_reminders');
        if (n.kind == 'APPOINTMENT') return app.notifOn('appointment_reminders');
        return true;
      }).toList();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      items = [
        for (final n in list)
          _Notif(
            id: n.id,
            kind: n.kind == 'MEDICATION' ? _Kind.med : _Kind.visit,
            group: !n.at.isBefore(today)
                ? _Group.today
                : !n.at.isBefore(today.subtract(const Duration(days: 1)))
                    ? _Group.yesterday
                    : _Group.earlier,
            icon: switch (n.kind) {
              'MEDICATION' => TeadIcons.pill,
              'CANCELLED' => TeadIcons.alertCircle,
              _ => TeadIcons.calendar,
            },
            title: (_) => n.title,
            subtitle: (_) => n.body,
            time: (_) => !n.at.isBefore(today) ? hhmm(n.at) : mmdd(n.at),
            unread: !n.at.isBefore(today),
            route: n.link,
          ),
      ];
    } catch (_) {
      items = [];
    }
    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  bool _isUnread(_Notif n) => n.unread && !_read.contains(n.id);

  void _open(_Notif n) {
    setState(() => _read.add(n.id));
    if (n.route != null) {
      context.push(n.route!);
    } else {
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const _BookingNotificationDetail()));
    }
  }

  List<_Notif> get _visible => switch (_filter) {
        _Filter.all => _items!,
        _Filter.visit => _items!.where((n) => n.kind == _Kind.visit).toList(),
        _Filter.med => _items!.where((n) => n.kind == _Kind.med).toList(),
      };

  @override
  Widget build(BuildContext context) {
    if (_items == null) {
      return TeadPage(
        title: context.t('notifications'),
        center: true,
        children: const [Center(child: CircularProgressIndicator())],
      );
    }
    final items = _items!;
    final visible = _visible;
    final settings = IconButton(
      onPressed: () => context.push('/profile/notifications'),
      icon: const Icon(TeadIcons.settings),
      tooltip: context.t('notification_settings'),
    );

    // 1.3e - огт мэдэгдэлгүй: шүүлтүүргүй, голлуулсан
    if (items.isEmpty) {
      return TeadPage(
        title: context.t('notifications'),
        actions: [settings],
        center: true,
        children: [
          EmptyState(
            icon: TeadIcons.bell,
            title: context.t('no_notifications'),
            body: context.t('no_notifications_body'),
            action: TeadButton(
              label: context.t('notification_settings'),
              type: TeadButtonType.secondary,
              size: TeadButtonSize.md,
              expand: false,
              onPressed: () => context.push('/profile/notifications'),
            ),
          ),
        ],
      );
    }

    final children = <Widget>[_filters(context)];

    if (visible.isEmpty) {
      // 1.3f - шүүлтүүрт тохирох мэдэгдэл алга
      final med = _filter == _Filter.med;
      children.add(Padding(
        padding: const EdgeInsets.only(top: 48),
        child: EmptyState(
          icon: med ? TeadIcons.pill : TeadIcons.calendar,
          title: context.t(med ? 'no_med_reminders' : 'no_visit_reminders'),
          body: context.t(med ? 'no_med_reminders_body' : 'no_visit_reminders_body'),
          action: TeadButton(
            label: context.t(med ? 'add_medication' : 'book_visit'),
            type: TeadButtonType.secondary,
            size: TeadButtonSize.md,
            expand: false,
            onPressed: () {
              if (med) {
                context.push('/health/meds/add');
              } else {
                context.go('/book');
              }
            },
          ),
        ),
      ));
    } else {
      // 1.3 / 1.3b / 1.3c - Өнөөдөр, Өчигдөр, Өмнө
      final anyUnread = visible.any(_isUnread);
      var first = true;
      for (final g in _Group.values) {
        final list = visible.where((n) => n.group == g).toList();
        if (list.isEmpty) continue;
        children.add(_section(context, g, list, showMarkAll: first && anyUnread));
        first = false;
      }
    }

    return TeadPage(
      title: context.t('notifications'),
      actions: [settings],
      gap: TeadSize.spaceSection,
      children: children,
    );
  }

  Widget _filters(BuildContext context) {
    Widget tag(_Filter f, String key) => TeadTag(
          label: context.t(key),
          large: true,
          selected: _filter == f,
          onTap: () => setState(() => _filter = f),
        );
    return Wrap(
      spacing: TeadSize.spaceStackSm,
      runSpacing: TeadSize.spaceStackSm,
      children: [tag(_Filter.all, 'all'), tag(_Filter.visit, 'visits_2'), tag(_Filter.med, 'meds')],
    );
  }

  Widget _section(BuildContext context, _Group g, List<_Notif> list, {required bool showMarkAll}) {
    final title = switch (g) {
      _Group.today => context.t('today'),
      _Group.yesterday => context.t('yesterday'),
      _Group.earlier => context.t('earlier'),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: title,
          action: showMarkAll ? context.t('mark_all_read') : null,
          onAction: () => setState(() => _read.addAll(_items!.map((n) => n.id))),
        ),
        const SizedBox(height: TeadSize.spaceStackSm),
        for (var i = 0; i < list.length; i++) ...[
          if (i > 0) const SizedBox(height: TeadSize.spaceStackSm),
          NotificationItem(
            icon: list[i].icon,
            title: list[i].title(context),
            subtitle: list[i].subtitle(context),
            time: list[i].time(context),
            unread: _isUnread(list[i]),
            unreadLabel: context.t('unread'),
            onTap: () => _open(list[i]),
          ),
        ],
      ],
    );
  }
}

/// 1.3d Мэдэгдлийн дэлгэрэнгүй - "Захиалга баталгаажлаа"
/// router.dart-ийг өөрчлөхгүйн тулд Navigator.push-оор нээнэ.
class _BookingNotificationDetail extends StatelessWidget {
  const _BookingNotificationDetail();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TeadPage(
      title: context.t('notifications'),
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      bottom: [
        TeadButton(label: context.t('view_booking'), onPressed: () => context.push('/book/detail/A-2041')),
        TeadButton(
          label: context.t('add_to_calendar'),
          type: TeadButtonType.secondary,
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.t('added_to_calendar')))),
        ),
      ],
      children: [
        Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: c.bgSuccessSubtle, borderRadius: BorderRadius.circular(TeadSize.radiusXl)),
              child: Icon(TeadIcons.circleCheck, size: 28, color: c.iconSuccess),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.t('booking_confirmed'), style: TeadText.headingH3.copyWith(color: c.textPrimary)),
                  const SizedBox(height: 4),
                  Text('11/05 · 14:32', style: TeadText.bodySmall.copyWith(color: c.textTertiary)),
                ],
              ),
            ),
          ],
        ),
        Text(context.t('booking_confirmed_body'), style: TeadText.bodyMedium.copyWith(color: c.textSecondary)),
        SummaryCard(rows: [
          (context.t('doctor'), context.t('dr_bat_erdene'), null),
          (context.t('date'), '11/12 · 14:00', null),
          (context.t('department'), context.t('internal'), null),
          (context.t('booking_number'), '#A-2041', null),
        ]),
      ],
    );
  }
}
