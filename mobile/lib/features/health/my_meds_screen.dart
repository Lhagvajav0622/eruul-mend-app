import '../../ui.dart';

/// 4.2b Миний эмүүд — Лхагважав
class MyMedsScreen extends StatefulWidget {
  const MyMedsScreen({super.key});

  @override
  State<MyMedsScreen> createState() => _MyMedsScreenState();
}

class _MyMedsScreenState extends State<MyMedsScreen> {
  Future<(List<Medication>, List<MedDose>)>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Future<(List<Medication>, List<MedDose>)> _load() async {
    final api = AppScope.read(context).api;
    return (await api.medications(), (await api.medsToday()).doses);
  }

  Future<void> _take(MedDose d) async {
    await AppScope.read(context).api.logDose(d, 'TAKEN');
    setState(() => _data = _load());
  }

  @override
  Widget build(BuildContext context) {
    return TeadPage(
      title: context.t('my_medications'),
      actions: [IconButton(onPressed: () => context.push('/health/meds/add'), icon: const Icon(TeadIcons.plus), tooltip: context.t('add_medication'))],
      gap: 12,
      children: [
        FutureBuilder(
          future: _data,
          builder: (context, snap) {
            if (snap.hasError) return TeadAlert(type: AlertType.error, title: context.t('check_your_connection_and_try_again'));
            if (!snap.hasData) return const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
            final (meds, doses) = snap.data!;
            final active = meds.where((m) => !m.finished).toList();
            final finished = meds.where((m) => m.finished).toList();
            final now = DateTime.now();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(title: context.tr('active_4', {'4': '${active.length}'})),
                const SizedBox(height: 12),
                for (final m in active) ...[
                  Builder(builder: (context) {
                    // Өнөөдрийн хамгийн ойрын тунгаар төлөв тодорхойлно
                    final mine = doses.where((d) => d.medicationId == m.id).toList();
                    final next = mine.where((d) => d.status == 'TO_TAKE').firstOrNull;
                    final taken = mine.where((d) => d.status == 'TAKEN').lastOrNull;
                    final (state, label) = next == null
                        ? (MedState.taken, taken != null ? context.tr('taken_08_04', {'08:04': taken.time}) : context.t('taken_2'))
                        : next.scheduledAt.isBefore(now.subtract(const Duration(hours: 2)))
                            ? (MedState.missed, context.t('skipped'))
                            : next.scheduledAt.isBefore(now.add(const Duration(minutes: 30)))
                                ? (MedState.due, context.t('taken_2'))
                                : (MedState.upcoming, context.tr('reminder_20_00', {'20:00': next.time}));
                    return MedicationCard(
                      name: m.name,
                      dosage: '${m.strength ?? ''} · ${m.times.join(', ')}',
                      time: next?.time ?? taken?.time ?? (m.times.isEmpty ? '' : m.times.first),
                      state: state,
                      statusLabel: label,
                      onAction: next == null ? null : () => _take(next),
                    );
                  }),
                  const SizedBox(height: 12),
                ],
                if (finished.isNotEmpty) ...[
                  SectionHeader(title: context.t('finished')),
                  const SizedBox(height: 12),
                  for (final m in finished) ...[
                    TeadListItem(icon: TeadIcons.pill, title: m.name, subtitle: m.endDate == null ? null : mmdd(m.endDate!)),
                    const SizedBox(height: 12),
                  ],
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
