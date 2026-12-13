import '../../ui.dart';
import 'slot_picker.dart';

/// 3.5 Огноо, цаг — Khuyagaa
class TimeScreen extends StatefulWidget {
  const TimeScreen({super.key});

  @override
  State<TimeScreen> createState() => _TimeScreenState();
}

class _TimeScreenState extends State<TimeScreen> {
  BookingDraft get _draft => BookingDraft.instance;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = _draft.doctor;
    if (d == null) {
      return TeadPage(title: context.t('date_time'), children: [TeadButton(label: context.t('choose_doctor'), onPressed: () => context.go('/book'))]);
    }
    final slot = _draft.slot;
    return TeadPage(
      title: context.t('date_time'),
      children: [
        TeadStepper(steps: [context.t('doctor'), context.t('visits_2'), context.t('review'), context.t('payment')], current: 2),
        TeadListItem(avatar: initialsOf(d.name), title: '${d.name} · ${d.department}', subtitle: '${d.hospital}${d.room != null ? ', ${d.room}' : ''}'),
        SlotPicker(doctorId: d.id, selected: slot, onSelected: (s) => setState(() => _draft.slot = s)),
      ],
      bottom: [
        Row(
          children: [
            Expanded(child: Text(context.t('selected_time'), style: TeadText.bodySmall.copyWith(color: c.textSecondary))),
            Text(slot == null ? '—' : context.slotLabel(slot.startsAt), style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary)),
          ],
        ),
        TeadButton(label: context.t('choose_this_time'), onPressed: slot == null ? null : () => context.push('/book/confirm')),
      ],
    );
  }
}
