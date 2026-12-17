import '../../ui.dart';

/// 4.4 Өвчний түүх - Dashka
/// Шүүлтүүр: Бүгд / Үзлэг / AI үнэлгээ. Үзлэг дээр дарахад захиалгын дэлгэрэнгүй нээгдэнэ.
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

typedef _Row = ({String type, IconData icon, String title, String subtitle, DateTime at, String route});

class _HistoryScreenState extends State<HistoryScreen> {
  String _filter = 'all';
  Future<List<_Row>>? _rows;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _rows ??= demoMode ? Future.value(_sample(context)) : _load();
  }

  String _urgency(String? u) => context.t(switch (u) {
        'EMERGENCY' => 'emergency',
        'TODAY' || 'SOON' => 'see_a_doctor_soon',
        _ => 'care_at_home',
      });

  Future<List<_Row>> _load() async {
    final h = await AppScope.read(context).api.history();
    if (!mounted) return const [];
    final rows = <_Row>[
      for (final v in h.visits)
        (
          type: 'visits',
          icon: TeadIcons.clipboardList,
          title: [v.doctor?.department, v.doctor?.name ?? v.doctorName].whereType<String>().where((s) => s.isNotEmpty).join(' · '),
          subtitle: '${mmdd(v.startsAt)} · ${hhmm(v.startsAt)}${v.status == 'CANCELLED' ? ' · ${context.t('cancelled')}' : ''}',
          at: v.startsAt,
          route: '/book/detail/${v.id}',
        ),
      for (final a in h.assessments)
        (
          type: 'ai_assessments',
          icon: TeadIcons.activity,
          title: _urgency(a.urgency),
          subtitle: '${mmdd(a.completedAt)} · ${context.t('ai_assessments')}',
          at: a.completedAt,
          route: '/ai/result?urgency=${a.urgency ?? 'SELF_CARE'}',
        ),
    ]..sort((a, b) => b.at.compareTo(a.at));
    return rows;
  }

  /// Demo горимын жишээ (Figma)
  List<_Row> _sample(BuildContext c) {
    final now = DateTime.now();
    _Row r(String type, IconData icon, String title, String sub, String route) =>
        (type: type, icon: icon, title: c.t(title), subtitle: c.t(sub), at: now, route: route);
    return [
      r('visits', TeadIcons.clipboardList, 'internal_medicine_dr_bat_erdene', '11_05_visit', '/health/visit'),
      r('ai_assessments', TeadIcons.activity, 'headache_today', '11_05_ai_assessment', '/ai/result'),
      r('visits', TeadIcons.clipboardList, 'dentist_dr_enkhjin', '10_12_visit', '/health/visit'),
      r('ai_assessments', TeadIcons.activity, 'cough_home_care', '09_30_ai_assessment', '/ai/result'),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<_Row>>(
      future: _rows,
      builder: (context, snap) {
        final items = snap.data ?? const <_Row>[];
        final visible = items.where((r) => _filter == 'all' || _filter == r.type).toList();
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
            if (snap.connectionState != ConnectionState.done)
              const Center(child: Padding(padding: EdgeInsets.all(32), child: CircularProgressIndicator()))
            else if (snap.hasError)
              EmptyState(
                icon: TeadIcons.alertCircle,
                title: context.t('something_went_wrong'),
                body: '${snap.error}',
                action: TeadButton(
                  label: context.t('try_again'),
                  type: TeadButtonType.secondary,
                  size: TeadButtonSize.md,
                  expand: false,
                  onPressed: () => setState(() => _rows = _load()),
                ),
              )
            else if (visible.isEmpty)
              EmptyState(icon: TeadIcons.clipboardList, title: context.t('medical_history'), body: context.t('no_history_yet'))
            else
              Column(
                children: [
                  for (final r in visible)
                    TeadListItem(icon: r.icon, title: r.title, subtitle: r.subtitle, onTap: () => context.push(r.route)),
                ],
              ),
          ],
        );
      },
    );
  }
}
