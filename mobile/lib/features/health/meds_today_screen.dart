import '../../ui.dart';

/// 4.2 Эм · өнөөдөр - Лхагважав
/// 7 хоногийн өдөр сонгоод тухайн өдрийн эмийн хуваарь. "Уусан" / "Алгасах" дарж тэмдэглэнэ.
class MedsTodayScreen extends StatefulWidget {
  const MedsTodayScreen({super.key});

  @override
  State<MedsTodayScreen> createState() => _MedsTodayScreenState();
}

class _MedsTodayScreenState extends State<MedsTodayScreen> {
  late DateTime _day = _today();
  Future<({int taken, int total, List<MedDose> doses})>? _data;

  static DateTime _today() {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Future<({int taken, int total, List<MedDose> doses})> _load() => AppScope.read(context).api.medsToday(ymd(_day));

  Future<void> _log(MedDose d, String status) async {
    await AppScope.read(context).api.logDose(d, status);
    setState(() => _data = _load());
  }

  @override
  Widget build(BuildContext context) {
    final days = [for (var i = 6; i >= 0; i--) _today().subtract(Duration(days: i))];
    return TeadPage(
      title: context.t('meds'),
      actions: [IconButton(onPressed: () => context.push('/profile/notifications'), icon: const Icon(TeadIcons.bell), tooltip: context.t('notifications'))],
      gap: 12,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final d in days)
              Expanded(
                child: DateChip(
                  weekday: context.weekdayShort(d),
                  day: '${d.day}',
                  selected: d == _day,
                  onTap: () => setState(() {
                    _day = d;
                    _data = _load();
                  }),
                ),
              ),
          ],
        ),
        FutureBuilder(
          future: _data,
          builder: (context, snap) {
            if (snap.hasError) return TeadAlert(type: AlertType.error, title: context.t('check_your_connection_and_try_again'));
            if (!snap.hasData) return const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
            final doses = snap.data!.doses;
            final groups = [
              ('morning', 'morning_08_00', '08:00'),
              ('afternoon', 'afternoon_13_00', '13:00'),
              ('evening', 'evening_21_00', '21:00'),
            ];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (period, key, sample) in groups)
                  if (doses.any((d) => d.period == period)) ...[
                    const SizedBox(height: 4),
                    SectionHeader(title: context.tr(key, {sample: doses.firstWhere((d) => d.period == period).time})),
                    const SizedBox(height: 12),
                    for (final d in doses.where((d) => d.period == period)) ...[
                      _MedLogRow(dose: d, onTaken: () => _log(d, 'TAKEN'), onSkip: () => _log(d, 'SKIPPED')),
                      const SizedBox(height: 12),
                    ],
                  ],
              ],
            );
          },
        ),
      ],
      bottom: [
        TeadButton(label: context.t('add_medication'), type: TeadButtonType.secondary, onPressed: () => context.push('/health/meds/add')),
      ],
    );
  }
}

/// Med log row (Figma: Med log row) - To take / Taken / Skipped
class _MedLogRow extends StatelessWidget {
  const _MedLogRow({required this.dose, required this.onTaken, required this.onSkip});

  final MedDose dose;
  final VoidCallback onTaken;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final toTake = dose.status == 'TO_TAKE';
    final taken = dose.status == 'TAKEN';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: c.bgSurface, borderRadius: BorderRadius.circular(TeadSize.radiusCard)),
      child: Column(
        children: [
          Row(
            children: [
              Container(width: 36, height: 36, decoration: BoxDecoration(color: toTake ? c.bgBrandSubtle : c.bgSubtle, shape: BoxShape.circle)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(dose.name, style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary)),
                    const SizedBox(height: 2),
                    if (dose.strength != null) Text(dose.strength!, style: TeadText.caption.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              if (!toTake)
                Row(
                  children: [
                    Icon(taken ? TeadIcons.circleCheck : Icons.cancel_outlined, size: 16, color: taken ? c.iconSuccess : c.iconSecondary),
                    const SizedBox(width: 4),
                    Text(
                      taken ? context.tr('taken_08_04', {'08:04': dose.time}) : context.t('skipped'),
                      style: TeadText.labelSmall.copyWith(color: taken ? c.textSuccess : c.textSecondary),
                    ),
                  ],
                ),
            ],
          ),
          if (toTake) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: _PillAction(label: context.t('skip'), onTap: onSkip)),
                const SizedBox(width: 6),
                Expanded(child: _PillAction(label: context.t('taken_2'), onTap: onTaken, primary: true)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Med log row-ийн дугуй товч (44px, r9999)
class _PillAction extends StatelessWidget {
  const _PillAction({required this.label, required this.onTap, this.primary = false});

  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      button: true,
      child: Material(
        color: primary ? c.bgBrand : c.bgSubtle,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 44,
            child: Center(child: Text(label, style: TeadText.labelMedium.copyWith(color: primary ? c.textOnBrand : c.textPrimary))),
          ),
        ),
      ),
    );
  }
}
