import '../../ui.dart';

/// 3.11 Амжилттай - Khuyagaa
class DoneScreen extends StatefulWidget {
  const DoneScreen({super.key});

  @override
  State<DoneScreen> createState() => _DoneScreenState();
}

class _DoneScreenState extends State<DoneScreen> {
  bool _remind = true;

  @override
  Widget build(BuildContext context) {
    final draft = BookingDraft.instance;
    final a = draft.created;
    final d = draft.doctor;
    final at = a?.startsAt ?? draft.slot?.startsAt ?? DateTime.now();
    final remindAt = at.subtract(const Duration(hours: 1));
    return ResultPage(
      icon: TeadIcons.circleCheck,
      title: context.t('visit_booked'),
      subtitle: context.t('confirmation_sent_by_sms'),
      children: [
        SummaryCard(rows: [
          (context.t('date'), context.slotLabel(at), null),
          (context.t('doctor'), d?.name ?? a?.doctorName ?? '', null),
          (context.t('room'), '${d?.hospital ?? ''}${d?.room != null ? ', ${d!.room}' : ''}', null),
          (context.t('booking_no'), '#${(a?.id ?? '').toUpperCase().padRight(6, '0').substring(0, 6)}', null),
        ]),
        TeadCard(
          child: ToggleItem(
            title: context.t('remind_me_1_hour_before'),
            subtitle: context.tr('you_ll_be_notified_at_13_00', {'13:00': hhmm(remindAt)}),
            value: _remind,
            onChanged: (v) => setState(() => _remind = v),
          ),
        ),
        NoteRow(icon: TeadIcons.fileText, text: context.t('bring_id_card_insurance_book')),
      ],
      actions: [
        TeadButton(
          label: context.t('add_to_calendar'),
          type: TeadButtonType.secondary,
          icon: TeadIcons.calendar,
          // Хуанлид нэмэхэд add_2_calendar package хэрэгтэй - дараа нэмнэ.
          onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.t('add_to_calendar')))),
        ),
        TeadButton(
          label: context.t('back_to_home'),
          type: TeadButtonType.tertiary,
          onPressed: () {
            BookingDraft.instance.reset();
            context.go('/home');
          },
        ),
      ],
    );
  }
}
