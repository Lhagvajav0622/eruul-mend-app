import '../../ui.dart';
import 'book_home_screen.dart';

/// 3.12 Миний захиалгууд · 3.16 цуцалсны дараа - Khuyagaa
/// "Цаг авах" tab дотор сегментээр солигддог (BookHomeScreen). /book/mine холбоосоор ирвэл энэ tab шууд нээгдэнэ.
class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) => const BookHomeScreen(initialTab: 1);
}

/// Миний захиалгуудын жагсаалт (Ирэх / Өнгөрсөн)
class MyBookingsView extends StatefulWidget {
  const MyBookingsView({super.key});

  @override
  State<MyBookingsView> createState() => _MyBookingsViewState();
}

class _MyBookingsViewState extends State<MyBookingsView> {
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
    );
  }
}
