import '../../ui.dart';

/// 4.1 Эрүүл мэнд (Эрүүл мэнд tab) — Лхагважав
class HealthScreen extends StatefulWidget {
  const HealthScreen({super.key});

  @override
  State<HealthScreen> createState() => _HealthScreenState();
}

class _HealthScreenState extends State<HealthScreen> {
  Future<(List<GlucoseReading>, int, int, int)>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Future<(List<GlucoseReading>, int, int, int)> _load() async {
    final api = AppScope.read(context).api;
    final g = await api.glucose();
    final m = await api.medsToday();
    final meds = await api.medications();
    return (g, m.taken, m.total, meds.where((x) => !x.finished).length);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TopBar(title: context.t('health'), showBack: false),
      body: RefreshIndicator(
        onRefresh: () async => setState(() => _data = _load()),
        child: FutureBuilder(
          future: _data,
          builder: (context, snap) {
            if (snap.hasError) {
              return ListView(padding: const EdgeInsets.all(16), children: [TeadAlert(type: AlertType.error, title: context.t('check_your_connection_and_try_again'))]);
            }
            if (!snap.hasData) return const Center(child: CircularProgressIndicator());
            final (readings, taken, total, active) = snap.data!;
            final last = readings.isEmpty ? null : readings.first;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 140),
              children: [
                if (last != null)
                  GestureDetector(
                    onTap: () => context.push('/health/glucose'),
                    child: GlucoseCardFor(reading: last),
                  )
                else
                  TeadButton(label: context.t('measure_glucose'), icon: TeadIcons.smartphoneNfc, onPressed: () => context.push('/health/glucose/scan')),
                const SizedBox(height: 16),
                SectionHeader(title: context.t('today_s_meds'), action: context.t('all'), onAction: () => context.push('/health/meds')),
                const SizedBox(height: 16),
                TeadProgressBar(value: total == 0 ? 0 : taken / total, label: context.tr('2_4_meds_taken', {'2/4': '$taken/$total'})),
                const SizedBox(height: 16),
                SectionHeader(title: context.t('my_records')),
                const SizedBox(height: 16),
                TeadListItem(
                  icon: TeadIcons.pill,
                  title: context.t('medication_list'),
                  subtitle: context.tr('4_active_meds', {'4': '$active'}),
                  onTap: () => context.push('/health/meds/all'),
                ),
                const SizedBox(height: 12),
                TeadListItem(
                  icon: TeadIcons.clipboardList,
                  title: context.t('medical_history'),
                  subtitle: context.t('last_11_05_internal_medicine'),
                  onTap: () => context.push('/health/history'),
                ),
                const SizedBox(height: 12),
                TeadListItem(
                  icon: TeadIcons.fileText,
                  title: context.t('lab_results'),
                  subtitle: context.t('2_new_results'),
                  meta: 'PDF',
                  onTap: () => context.push('/health/labs'),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Сүүлийн хэмжилтээр Glucose card (4.1, 4.8-д хамт ашиглана)
class GlucoseCardFor extends StatelessWidget {
  const GlucoseCardFor({super.key, required this.reading});

  final GlucoseReading reading;

  @override
  Widget build(BuildContext context) {
    final level = switch (reading.level) {
      'HIGH' => GlucoseLevel.high,
      'LOW' => GlucoseLevel.low,
      _ => GlucoseLevel.normal,
    };
    return GlucoseCard(
      title: context.tr('blood_glucose_09_12', {'09:12': hhmm(reading.takenAt)}),
      value: reading.value.toStringAsFixed(1),
      unit: context.t('mmol_l'),
      status: context.t(switch (level) {
        GlucoseLevel.high => 'glucose_high',
        GlucoseLevel.low => 'glucose_low',
        GlucoseLevel.normal => 'normal_3_9_10_0',
      }),
      level: level,
      nfcLabel: context.t('scan_nfc'),
      onNfc: () => context.push('/health/glucose/scan'),
      listenLabel: context.t('listen'),
      // Дуугаар уншуулах (flutter_tts) — дараа нэмнэ
      onListen: () => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${reading.value.toStringAsFixed(1)} ${context.t('mmol_l')}')),
      ),
    );
  }
}
