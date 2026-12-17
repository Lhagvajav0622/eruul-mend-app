import '../../ui.dart';

/// OB.2 Апп юу хийдэг вэ - Namjilmaa
/// Гурван боломжийг зурагтай картаар, AI-н 3 түвшинг өнгөөр тайлбарлана.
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
      gap: 14,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
      children: [
        Semantics(header: true, child: Text(context.t('what_does_the_app_do'), style: TeadText.headingH2.copyWith(color: c.textPrimary))),
        const SizedBox(height: 2),
        IllustratedFeature(
          icon: TeadIcons.assistant,
          badge: TeadIcons.activity,
          background: c.bgBrandSubtle,
          color: c.iconBrand,
          title: context.t('know_how_urgent_it_is'),
          body: context.t('feature_urgent_body'),
        ),
        IllustratedFeature(
          icon: TeadIcons.calendar,
          badge: TeadIcons.check,
          background: c.bgSuccessSubtle,
          color: c.iconSuccess,
          title: context.t('book_a_doctor'),
          body: context.t('feature_book_body'),
        ),
        IllustratedFeature(
          icon: TeadIcons.pill,
          badge: TeadIcons.bell,
          background: c.bgWarningSubtle,
          color: c.iconWarning,
          title: context.t('track_meds_and_lab_results'),
          body: context.t('feature_meds_body'),
        ),
        const SizedBox(height: 6),
        Text(context.t('urgency_scale_title'), style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary)),
        UrgencyScale(labels: [context.t('level_call_103'), context.t('level_today'), context.t('level_home')]),
        NoteRow(text: context.t('the_ai_doesn_t_diagnose_in_an_emergency_')),
      ],
      bottom: [
        TeadButton(label: context.t('continue'), onPressed: () => context.push('/onboarding/who')),
      ],
    );
  }
}
