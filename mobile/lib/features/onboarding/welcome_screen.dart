import '../../ui.dart';

/// OB.1 Тавтай морил - Namjilmaa
/// Апп анх нээгдэхэд. "Эхлэх" -> OB.2, "Шинж тэмдэг шалгах" -> AI шууд (нэвтрэлгүй).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = AppScope.of(context);
    return TeadPage(
      showTopBar: false,
      gap: 20,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        // Brand row: лого + хэл солих
        Row(
          children: [
            IconCircle(TeadIcons.heartPulse, background: c.bgBrand, color: c.iconOnBrand),
            const SizedBox(width: 10),
            Expanded(child: Text(context.t('health'), style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary))),
            TeadTag(
              label: context.t('mn_en'),
              onTap: () => app.setLocale(app.locale.languageCode == 'mn' ? 'en' : 'mn'),
            ),
          ],
        ),
        // Hero
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: c.bgBrandSubtle, borderRadius: BorderRadius.circular(24)),
          child: SymptomCheckCard(
            title: context.t('not_feeling_well'),
            description: context.t('describe_your_symptoms_and_learn_how_urg'),
            buttonLabel: context.t('check_symptoms'),
            onPressed: () => context.push('/ai/chat'),
          ),
        ),
        PageHeading(
          title: context.t('know_what_to_do_when_you_re_unwell_and_r'),
          subtitle: context.t('ai_advice_doctor_visits_and_medication_r'),
        ),
      ],
      bottom: [
        TeadButton(label: context.t('get_started'), onPressed: () => context.push('/onboarding/what')),
        EmergencyBanner(text: context.t('if_life_threatening_call_103'), onCall: call103),
      ],
    );
  }
}
