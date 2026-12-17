import '../../ui.dart';

/// 3.15 Захиалга цуцлагдлаа - Khuyagaa
/// Цуцалсан захиалгыг `extra`-аар авна.
class CancelledScreen extends StatelessWidget {
  const CancelledScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final a = GoRouterState.of(context).extra as Appointment?;
    final d = a?.doctor;
    return ResultPage(
      icon: TeadIcons.circleCheck,
      title: context.t('booking_cancelled'),
      subtitle: context.t('your_visit_has_been_cancelled'),
      children: [
        if (a != null)
          SummaryCard(rows: [
            (context.t('date'), context.slotLabel(a.startsAt), null),
            (context.t('doctor'), a.doctorName ?? '', null),
            (context.t('room'), '${d?.hospital ?? ''}${d?.room != null ? ', ${d!.room}' : ''}', null),
            (context.t('booking_no'), '#${a.id.toUpperCase().padRight(6, '0').substring(0, 6)}', null),
          ]),
      ],
      actions: [
        TeadButton(label: context.t('my_bookings'), type: TeadButtonType.secondary, onPressed: () => context.go('/book/mine')),
        TeadButton(label: context.t('back_to_home'), type: TeadButtonType.tertiary, onPressed: () => context.go('/home')),
      ],
    );
  }
}
