import '../../ui.dart';

/// 3.4 Эмчийн дэлгэрэнгүй - Khuyagaa
class DoctorScreen extends StatefulWidget {
  const DoctorScreen({super.key});

  @override
  State<DoctorScreen> createState() => _DoctorScreenState();
}

class _DoctorScreenState extends State<DoctorScreen> {
  Future<List<Slot>>? _slots;

  BookingDraft get _draft => BookingDraft.instance;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final d = _draft.doctor;
    if (d != null) _slots ??= AppScope.read(context).api.slots(d.id, ymd(DateTime.now()));
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = _draft.doctor;
    if (d == null) {
      return TeadPage(title: context.t('doctor_info'), children: [TeadButton(label: context.t('choose_doctor'), onPressed: () => context.go('/book'))]);
    }
    return TeadPage(
      title: context.t('doctor_info'),
      children: [
        Row(
          children: [
            TeadAvatar(initials: initialsOf(d.name), size: 56),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(d.name, style: TeadText.headingH3.copyWith(color: c.textPrimary)),
                  const SizedBox(height: 4),
                  Text(d.department, style: TeadText.bodySmall.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 4),
                  TeadBadge(label: '★ ${d.rating.toStringAsFixed(1)}', color: BadgeColor.warning),
                ],
              ),
            ),
          ],
        ),
        SummaryCard(rows: [
          (context.t('clinic'), '${d.hospital}${d.room != null ? ', ${d.room}' : ''}', null),
          if (BookingDraft.instance.package != null)
            (context.t('selected_package'), '${BookingDraft.instance.package!.name} · ${money(BookingDraft.instance.package!.price)}', c.textSuccess)
          else
            (context.t('visit_fee'), money(d.fee), null),
          (context.t('insurance'), context.t('covered'), c.textSuccess),
        ]),
        SectionHeader(title: context.t('next_free_slots'), action: context.t('all'), onAction: () => context.push('/book/time')),
        FutureBuilder<List<Slot>>(
          future: _slots,
          builder: (context, snap) {
            final slots = (snap.data ?? const <Slot>[]).take(3).toList();
            if (snap.connectionState != ConnectionState.done) return const LinearProgressIndicator();
            if (slots.isEmpty) return NoteRow(text: context.t('from_tomorrow'));
            return Row(
              children: [
                for (var i = 0; i < slots.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: TimeSlot(
                      time: '${context.relativeDay(slots[i].startsAt)} ${hhmm(slots[i].startsAt)}',
                      selected: _draft.slot?.startsAt == slots[i].startsAt,
                      onTap: () => setState(() => _draft.slot = slots[i]),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
        if ((d.bio ?? '').trim().isNotEmpty) ...[
          SectionHeader(title: context.t('about')),
          Text(d.bio!.trim(), style: TeadText.bodyMedium.copyWith(color: c.textSecondary)),
        ],
      ],
      bottom: [
        TeadButton(
          label: context.t(_draft.slot != null ? 'choose_this_time' : 'choose_time'),
          onPressed: () => context.push(_draft.slot != null ? '/book/confirm' : '/book/time'),
        ),
      ],
    );
  }
}
