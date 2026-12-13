import '../../ui.dart';

/// 3.12 Миний захиалгууд · 3.16 цуцалсны дараа — Khuyagaa
class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  bool _past = false;
  Future<List<Appointment>>? _list;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _list ??= AppScope.read(context).api.myAppointments(past: _past);
  }

  void _setPast(bool v) => setState(() {
        _past = v;
        _list = AppScope.read(context).api.myAppointments(past: v);
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TopBar(title: context.t('book'), showBack: false),
      body: RefreshIndicator(
        onRefresh: () async => _setPast(_past),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 140),
          children: [
            TeadSegment(
              labels: [context.t('new_booking'), context.t('my_bookings')],
              index: 1,
              onChanged: (i) {
                if (i == 0) context.go('/book');
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                TeadTag(label: context.t('upcoming'), large: true, selected: !_past, onTap: () => _setPast(false)),
                const SizedBox(width: 8),
                TeadTag(label: context.t('past'), large: true, selected: _past, onTap: () => _setPast(true)),
              ],
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<Appointment>>(
              future: _list,
              builder: (context, snap) {
                if (snap.hasError) return TeadAlert(type: AlertType.error, title: context.t('check_your_connection_and_try_again'));
                if (!snap.hasData) return const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
                final list = snap.data!;
                if (list.isEmpty) {
                  return EmptyState(icon: TeadIcons.calendarX, title: context.t(_past ? 'no_past_bookings' : 'no_upcoming_bookings'));
                }
                return Column(
                  children: [
                    for (final a in list) ...[
                      TeadListItem(
                        avatar: initialsOf(a.doctorName ?? ''),
                        title: a.doctorName ?? '',
                        subtitle: '${a.doctor?.department ?? ''} · ${mmdd(a.startsAt)} · ${hhmm(a.startsAt)}',
                        meta: a.status == 'CANCELLED' ? context.t('cancelled') : context.relativeDay(a.startsAt),
                        onTap: () => context.push('/book/detail/${a.id}'),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                );
              },
            ),
            NoteRow(icon: TeadIcons.clock, text: context.t('you_ll_get_a_reminder_1_hour_before')),
          ],
        ),
      ),
    );
  }
}
