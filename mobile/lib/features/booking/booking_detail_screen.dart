import '../../ui.dart';

/// 3.13 Захиалгын дэлгэрэнгүй + 3.14 Цуцлах уу? (sheet) + 3.18 Цаг шилжсэн (`?rescheduled=1`) - Khuyagaa
class BookingDetailScreen extends StatefulWidget {
  const BookingDetailScreen({super.key});

  @override
  State<BookingDetailScreen> createState() => _BookingDetailScreenState();
}

class _BookingDetailScreenState extends State<BookingDetailScreen> {
  Future<Appointment>? _appt;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final id = GoRouterState.of(context).pathParameters['id']!;
    _appt ??= AppScope.read(context).api.appointment(id);
  }

  Future<void> _askCancel(Appointment a) async {
    var reason = 'i_feel_better';
    await showTeadSheet<void>(
      context,
      title: context.t('cancel_this_booking'),
      children: [
        StatefulBuilder(
          builder: (context, setSheet) {
            final c = context.colors;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${context.slotLabel(a.startsAt)} · ${a.doctorName ?? ''}', style: TeadText.bodyMedium.copyWith(color: c.textSecondary)),
                const SizedBox(height: 4),
                Text(context.t('cancel_at_least_2_hours_before_for_a_ref'), style: TeadText.bodySmall.copyWith(color: c.textSecondary)),
                const SizedBox(height: 16),
                SectionHeader(title: context.t('reason')),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final r in const ['i_feel_better', 'time_doesn_t_work', 'seeing_another_doctor', 'other'])
                      TeadTag(label: context.t(r), large: true, selected: reason == r, onTap: () => setSheet(() => reason = r)),
                  ],
                ),
                const SizedBox(height: 16),
                TeadButton(
                  label: context.t('yes_cancel'),
                  type: TeadButtonType.destructive,
                  onPressed: () async {
                    final nav = Navigator.of(context);
                    final router = GoRouter.of(context);
                    await AppScope.read(context).api.cancelAppointment(a.id);
                    nav.pop();
                    router.go('/book/cancelled', extra: a);
                  },
                ),
                const SizedBox(height: 10),
                TeadButton(label: context.t('no_keep_it'), type: TeadButtonType.secondary, onPressed: () => Navigator.pop(context)),
              ],
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rescheduled = GoRouterState.of(context).uri.queryParameters['rescheduled'] == '1';
    return FutureBuilder<Appointment>(
      future: _appt,
      builder: (context, snap) {
        if (snap.hasError) {
          return TeadPage(title: context.t('booking'), children: [TeadAlert(type: AlertType.error, title: context.t('check_your_connection_and_try_again'))]);
        }
        if (!snap.hasData) return TeadPage(title: context.t('booking'), children: const [Center(child: CircularProgressIndicator())]);
        final a = snap.data!;
        final d = a.doctor;
        final (label, color) = rescheduled
            ? (context.t('rescheduled'), BadgeColor.success)
            : switch (a.status) {
                'CONFIRMED' => (context.t('confirmed'), BadgeColor.success),
                'CANCELLED' => (context.t('cancelled'), BadgeColor.error),
                'COMPLETED' => (context.t('completed'), BadgeColor.gray),
                _ => (context.t('pending'), BadgeColor.warning),
              };
        final active = a.status != 'CANCELLED' && a.status != 'COMPLETED';
        return TeadPage(
          title: context.t('booking'),
          children: [
            Align(alignment: Alignment.centerLeft, child: TeadBadge(label: label, color: color)),
            TeadListItem(avatar: initialsOf(a.doctorName ?? ''), title: a.doctorName ?? '', subtitle: '${d?.department ?? ''} · ${d?.hospital ?? ''}'),
            SummaryCard(rows: [
              (context.t('date'), context.slotLabel(a.startsAt), null),
              (context.t('room'), '${d?.hospital ?? ''}${d?.room != null ? ', ${d!.room}' : ''}', null),
              (context.t('for_2'), context.t('myself'), null),
              if (a.status == 'PENDING')
                (context.t('payment'), context.t('awaiting_payment'), c.textWarning)
              else if (a.status != 'CANCELLED')
                (context.t('payment'), context.t('paid_qpay'), c.textSuccess),
              (context.t('booking_no'), '#${a.id.toUpperCase().padRight(6, '0').substring(0, 6)}', null),
            ]),
            TeadListItem(
              icon: TeadIcons.mapPin,
              title: context.t('get_directions'),
              subtitle: [d?.hospital, d?.hospitalAddress].whereType<String>().join(' · '),
              onTap: () => openMap(d?.hospital ?? '', d?.hospitalAddress),
            ),
            if (active)
              TeadListItem(
                icon: TeadIcons.calendar,
                title: context.t('add_to_calendar'),
                subtitle: context.t('add_to_calendar_hint'),
                onTap: () => addToCalendar(a),
              ),
            NoteRow(text: context.t('cancel_at_least_2_hours_before_for_a_ref')),
          ],
          bottom: active
              ? [
                  TeadButton(label: context.t('reschedule'), type: TeadButtonType.secondary, onPressed: () => context.push('/book/reschedule/${a.id}')),
                  if (!rescheduled) TeadButton(label: context.t('cancel_booking'), type: TeadButtonType.danger, onPressed: () => _askCancel(a)),
                ]
              : null,
        );
      },
    );
  }
}
