import '../../ui.dart';

/// OB.2 Апп юу хийдэг вэ — Namjilmaa
class WhatScreen extends StatelessWidget {
  const WhatScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TeadPage(
      title: '',
      header: ProgressHeader(
        value: 0.25,
        skipLabel: context.t('skip'),
        onSkip: () {
          AppScope.read(context).finishOnboarding();
          context.go('/home');
        },
      ),
      gap: 20,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        // Hero: AI үнэлгээний дүнгийн жишээ
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: c.bgBrandSubtle, borderRadius: BorderRadius.circular(24)),
          child: ExcludeSemantics(
            child: UrgencyCard(
              level: UrgencyLevel.urgent,
              levelLabel: context.t('see_a_doctor_today'),
              title: context.t('see_a_doctor_today'),
              body: context.t('fever_above_38_5_for_2_days_we_recommend'),
              actionLabel: context.t('book_for_today'),
              onAction: () {},
            ),
          ),
        ),
        Semantics(header: true, child: Text(context.t('what_does_the_app_do'), style: TeadText.headingH2.copyWith(color: c.textPrimary))),
        FeatureRow(icon: TeadIcons.assistant, title: context.t('know_how_urgent_it_is')),
        FeatureRow(icon: TeadIcons.calendar, title: context.t('book_a_doctor')),
        FeatureRow(icon: TeadIcons.pill, title: context.t('track_meds_and_lab_results')),
        NoteRow(text: context.t('the_ai_doesn_t_diagnose_in_an_emergency_')),
      ],
      bottom: [
        TeadButton(label: context.t('continue'), onPressed: () => context.push('/onboarding/who')),
      ],
    );
  }
}
