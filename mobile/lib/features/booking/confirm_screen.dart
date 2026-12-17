import '../../ui.dart';

/// 3.9 Захиалгаа шалгах - Khuyagaa
/// Хэнд, ямар шалтгаанаар. Анх удаа бол (нэр байхгүй) 3.8 руу шилжинэ.
class ConfirmScreen extends StatefulWidget {
  const ConfirmScreen({super.key});

  @override
  State<ConfirmScreen> createState() => _ConfirmScreenState();
}

class _ConfirmScreenState extends State<ConfirmScreen> {
  final _note = TextEditingController();
  Future<List<FamilyMember>>? _family;

  BookingDraft get _draft => BookingDraft.instance;

  @override
  void initState() {
    super.initState();
    _note.text = _draft.note;
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkFirstTime());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _family ??= AppScope.read(context).api.family();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _checkFirstTime() async {
    try {
      final me = await AppScope.read(context).api.me();
      if (mounted && (me.name == null || me.name!.isEmpty)) context.pushReplacement('/book/details');
    } catch (_) {}
  }

  Future<void> _someoneElse() async {
    await context.push('/book/other');
    setState(() => _family = AppScope.read(context).api.family());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final d = _draft.doctor;
    final slot = _draft.slot;
    if (d == null || slot == null) {
      return TeadPage(title: context.t('review_booking'), children: [TeadButton(label: context.t('choose_doctor'), onPressed: () => context.go('/book'))]);
    }
    final reasons = ['fever', 'headache', 'cough', 'check_up'];
    return TeadPage(
      title: context.t('review_booking'),
      children: [
        TeadStepper(steps: [context.t('doctor'), context.t('visits_2'), context.t('review'), context.t('payment')], current: 3),
        if (BookingDraft.instance.package != null)
          SelectedPackageBanner(
            name: BookingDraft.instance.package!.name,
            price: money(BookingDraft.instance.package!.price),
            selectedLabel: context.t('selected_package'),
          ),
        TeadListItem(avatar: initialsOf(d.name), title: '${d.name} · ${d.department}', subtitle: '${context.slotLabel(slot.startsAt)} · ${d.hospital}'),
        SectionHeader(title: context.t('who_is_this_visit_for')),
        FutureBuilder<List<FamilyMember>>(
          future: _family,
          builder: (context, snap) => Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              TeadTag(label: context.t('myself'), selected: _draft.member == null, onTap: () => setState(() => _draft.member = null)),
              for (final m in snap.data ?? const <FamilyMember>[])
                TeadTag(label: m.name, selected: _draft.member?.id == m.id, onTap: () => setState(() => _draft.member = m)),
              TeadTag(label: context.t('someone_else'), onTap: _someoneElse),
            ],
          ),
        ),
        SectionHeader(title: context.t('reason_for_visit')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final r in reasons)
              TeadTag(
                label: context.t(r),
                selected: _draft.reasons.contains(context.t(r)),
                onTap: () => setState(() {
                  final v = context.t(r);
                  _draft.reasons.contains(v) ? _draft.reasons.remove(v) : _draft.reasons.add(v);
                }),
              ),
          ],
        ),
        TeadInput(label: context.t('additional_notes_optional'), controller: _note, onChanged: (v) => _draft.note = v),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: c.bgWarningSubtle, borderRadius: BorderRadius.circular(TeadSize.radiusMd)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(TeadIcons.alertTriangle, color: c.iconWarning),
              const SizedBox(width: 10),
              Expanded(child: Text(context.t('if_you_have_chest_pain_or_trouble_breath'), style: TeadText.bodySmall.copyWith(color: c.textPrimary))),
            ],
          ),
        ),
      ],
      bottom: [
        Row(
          children: [
            Expanded(
              child: Text(
                BookingDraft.instance.package?.name ?? context.t('visit_fee'),
                style: TeadText.bodySmall.copyWith(color: c.textSecondary),
              ),
            ),
            Text(money(BookingDraft.instance.price), style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary)),
          ],
        ),
        TeadButton(label: context.t('pay'), onPressed: () => context.push('/book/pay')),
      ],
    );
  }
}
