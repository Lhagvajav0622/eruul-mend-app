import '../../ui.dart';

/// 2.1 AI зөвлөгөө (AI tab) — Namjilmaa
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
        TeadButton(label: context.t('check_symptoms'), icon: TeadIcons.mic, onPressed: () => _start(context)),
        const SizedBox(height: 10),
        TeadButton(
          label: context.t('voice_mode'),
          type: TeadButtonType.secondary,
          icon: TeadIcons.volume,
          onPressed: () => context.push('/ai/voice'),
        ),
        const SizedBox(height: 24),
        SectionHeader(title: context.t('previous_assessments')),
        const SizedBox(height: 12),
        HospitalCard(
          title: context.t('headache_today'),
          subtitle: context.t('11_05_saraa'),
          onTap: () => context.push(signedIn ? '/health/history' : '/login?next=/health/history'),
        ),
        const SizedBox(height: 12),
        HospitalCard(
          title: context.t('cough_home_care'),
          subtitle: context.t('10_28_temuujin'),
          onTap: () => context.push(signedIn ? '/health/history' : '/login?next=/health/history'),
        ),
        if (!signedIn) ...[
          const SizedBox(height: 16),
          NoteRow(text: context.t('sign_in_to_save_assessments')),
        ],
      ],
    );
  }
}
