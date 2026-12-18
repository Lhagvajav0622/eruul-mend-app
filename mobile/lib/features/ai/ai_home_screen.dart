import '../../ui.dart';

/// 2.1 AI зөвлөгөө (AI tab) - Namjilmaa
class AiHomeScreen extends StatelessWidget {
  const AiHomeScreen({super.key});

  void _start(BuildContext context) {
    TriageSession.instance.reset();
    context.push('/ai/chat');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final signedIn = AppScope.of(context).isSignedIn;
    return ListView(
      // Доод tab bar-т дарагдахгүйн тулд 140
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 140),
      children: [
        Semantics(header: true, child: Text(context.t('feeling_unwell'), style: TeadText.headingH2.copyWith(color: c.textPrimary))),
        const SizedBox(height: 16),
        Text(context.t('describe_your_symptoms_to_learn_how_urge'), style: TeadText.bodyMedium.copyWith(color: c.textSecondary)),
        const SizedBox(height: 16),
        TeadButton(label: context.t('check_symptoms'), onPressed: () => _start(context)),
        const SizedBox(height: 24),
        SectionHeader(title: context.t('previous_assessments')),
        const SizedBox(height: 12),
        if (demoMode) ...[
          HospitalCard(
            title: context.t('headache_today'),
            subtitle: context.t('11_05_saraa'),
            onTap: () => context.push('/health/history'),
          ),
          const SizedBox(height: 12),
        ] else if (signedIn)
          _RecentAssessments()
        else
          Text(context.t('no_assessments_yet'), style: TeadText.bodySmall.copyWith(color: c.textSecondary)),
        if (!signedIn) ...[
          const SizedBox(height: 16),
          NoteRow(text: context.t('sign_in_to_save_assessments')),
        ],
      ],
    );
  }
}

/// Сүүлийн 3 үнэлгээ (backend: /api/me/history)
class _RecentAssessments extends StatefulWidget {
  @override
  State<_RecentAssessments> createState() => _RecentAssessmentsState();
}

class _RecentAssessmentsState extends State<_RecentAssessments> {
  Future<List<PastAssessment>>? _list;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _list ??= AppScope.read(context).api.history().then((h) => h.assessments.take(3).toList());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<PastAssessment>>(
      future: _list,
      builder: (context, snap) {
        final list = snap.data ?? const <PastAssessment>[];
        if (snap.connectionState != ConnectionState.done) return const SizedBox(height: 40);
        if (list.isEmpty) {
          return Text(context.t('no_assessments_yet'), style: TeadText.bodySmall.copyWith(color: context.colors.textSecondary));
        }
        return Column(
          children: [
            for (final a in list) ...[
              HospitalCard(
                title: context.t(switch (a.urgency) {
                  'EMERGENCY' => 'emergency',
                  'TODAY' || 'SOON' => 'see_a_doctor_soon',
                  _ => 'care_at_home',
                }),
                subtitle: '${mmdd(a.completedAt)} · ${hhmm(a.completedAt)}',
                onTap: () => context.push('/ai/result?urgency=${a.urgency ?? 'SELF_CARE'}'),
              ),
              const SizedBox(height: 12),
            ],
          ],
        );
      },
    );
  }
}
