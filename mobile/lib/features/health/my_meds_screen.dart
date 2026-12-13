import '../../ui.dart';

/// 4.2b Миний эмүүд — Лхагважав
/// Эм бүрийн өнөөдрийн төлөв: уусан / одоо уух / удахгүй (сануулгатай) / алгассан.
class MyMedsScreen extends StatefulWidget {
  const MyMedsScreen({super.key});

  @override
  State<MyMedsScreen> createState() => _MyMedsScreenState();
}

class _MyMedsScreenState extends State<MyMedsScreen> {
  Future<(List<Medication>, List<MedDose>)>? _data;

  /// Сануулга асаалттай эсэх (эм бүрээр)
  final _reminders = <String, bool>{};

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

  /// «Өдөрт 1 · 08:00» эсвэл «5 хоног · 08:00, 13:00»
  String _dosage(Medication m) {
    final times = m.times.join(', ');
    if (m.startDate != null && m.endDate != null) {
      final days = m.endDate!.difference(m.startDate!).inDays + 1;
      return '${context.tr('5_days', {'5': '$days'})} · $times';
    }
    if (m.times.length == 1) return context.tr('once_a_day_08_00', {'08:00': m.times.first});
    return times;
  }

  Widget _card(Medication m, List<MedDose> doses) {
    final now = DateTime.now();
    final mine = doses.where((d) => d.medicationId == m.id).toList();
    final open = mine.where((d) => d.status == 'TO_TAKE').toList();
    final dueDose = open.where((d) => d.scheduledAt.isBefore(now.add(const Duration(minutes: 30))) && d.scheduledAt.isAfter(now.subtract(const Duration(hours: 2)))).firstOrNull;
    final next = open.where((d) => d.scheduledAt.isAfter(now)).firstOrNull;
    final missed = mine.where((d) => d.status == 'SKIPPED').firstOrNull ?? open.where((d) => d.scheduledAt.isBefore(now.subtract(const Duration(hours: 2)))).firstOrNull;
    final taken = mine.where((d) => d.status == 'TAKEN').lastOrNull;

    if (dueDose != null) {
      return MedicationCard(
        name: m.name,
        dosage: _dosage(m),
        time: context.t('due_now'),
        state: MedState.due,
        statusLabel: context.t('taken_2'),
        onAction: () => _take(dueDose),
      );
    }
    if (next != null) {
      return MedicationCard(
        name: m.name,
        dosage: _dosage(m),
        time: context.tr('reminder_20_00', {'20:00': next.time}),
        state: MedState.upcoming,
        statusLabel: context.tr('reminder_20_00', {'20:00': next.time}),
        reminder: _reminders[m.id] ?? true,
        onReminder: (v) => setState(() => _reminders[m.id] = v),
      );
    }
    if (missed != null) {
      return MedicationCard(name: m.name, dosage: _dosage(m), time: missed.time, state: MedState.missed, statusLabel: context.t('skipped'));
    }
    final t = taken?.time ?? (m.times.isEmpty ? '' : m.times.first);
    return MedicationCard(name: m.name, dosage: _dosage(m), time: t, state: MedState.taken, statusLabel: context.tr('taken_08_04', {'08:04': t}));
  }

  @override
  Widget build(BuildContext context) {
    return TeadPage(
      title: context.t('my_medications'),
      actions: [IconButton(onPressed: () => context.push('/profile/notifications'), icon: const Icon(TeadIcons.bell), tooltip: context.t('notifications'))],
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
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionHeader(title: context.tr('active_4', {'4': '${active.length}'})),
                const SizedBox(height: 12),
                for (final m in active) ...[_card(m, doses), const SizedBox(height: 12)],
                if (finished.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  SectionHeader(title: context.t('finished')),
                  const SizedBox(height: 12),
                  for (final m in finished) ...[
                    TeadListItem(
                      icon: TeadIcons.pill,
                      title: m.name,
                      subtitle: m.startDate != null && m.endDate != null
                          ? '${mmdd(m.startDate!)} – ${mmdd(m.endDate!)} · ${context.tr('7_days', {'7': '${m.endDate!.difference(m.startDate!).inDays + 1}'})}'
                          : null,
                      onTap: () {},
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              ],
            );
          },
        ),
      ],
      bottom: [
        TeadButton(label: context.t('add_medication'), type: TeadButtonType.secondary, icon: TeadIcons.plus, onPressed: () => context.push('/health/meds/add')),
      ],
    );
  }
}
