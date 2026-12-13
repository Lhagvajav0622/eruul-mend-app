import '../../ui.dart';

/// 4.4 Өвчний түүх — Dashka
/// Шүүлтүүр: Бүгд / Үзлэг / AI үнэлгээ. Үзлэг дээр дарахад 4.5.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    // Жишээ өгөгдөл (Figma). Backend-д түүхийн API нэмэгдмэгц солино.
    final items = [
      ('visits', TeadIcons.clipboardList, 'internal_medicine_dr_bat_erdene', '11_05_visit'),
      ('ai_assessments', TeadIcons.heartPulse, 'headache_today', '11_05_ai_assessment'),
      ('visits', TeadIcons.clipboardList, 'dentist_dr_enkhjin', '10_12_visit'),
      ('ai_assessments', TeadIcons.heartPulse, 'cough_home_care', '09_30_ai_assessment'),
    ];
    return TeadPage(
      title: context.t('medical_history'),
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
      gap: 20,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in const ['all', 'visits', 'ai_assessments'])
              TeadTag(label: context.t(f), large: true, selected: _filter == f, onTap: () => setState(() => _filter = f)),
          ],
        ),
        Column(
          children: [
            for (final (type, icon, title, sub) in items)
              if (_filter == 'all' || _filter == type) ...[
                TeadListItem(
                  icon: icon,
                  title: context.t(title),
                  subtitle: context.t(sub),
                  onTap: () => context.push(type == 'visits' ? '/health/visit' : '/ai/result'),
                ),
                const SizedBox(height: 12),
              ],
          ],
        ),
      ],
    );
  }
}
