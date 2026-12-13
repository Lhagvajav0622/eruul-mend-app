import '../../ui.dart';

/// 2.6 Яагаад ийм дүн? — Namjilmaa
class AiWhyScreen extends StatelessWidget {
  const AiWhyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    void book() {
      BookingDraft.instance
        ..reset()
        ..assessmentId = TriageSession.instance.id
        ..aiSummary = context.t('ai_assessment_see_a_doctor_today')
        ..department = Department(id: 'internal', slug: 'internal', name: context.t('internal_medicine'), doctorCount: 0);
      context.push('/book/doctors');
    }

    return TeadPage(
      title: context.t('why_this_result_2'),
      children: [
        SectionHeader(title: context.t('from_your_answers')),
        BulletCard(items: [context.t('fever_above_38_5'), context.t('headache_6_10'), context.t('lasted_2_days')]),
        SectionHeader(title: context.t('which_doctor_to_see')),
        PackageCard(
          icon: TeadIcons.stethoscope,
          title: context.t('internal_medicine'),
          subtitle: context.t('available_at_partner_clinics'),
          onTap: book,
        ),
      ],
      bottom: [TeadButton(label: context.t('choose_a_doctor_and_book'), onPressed: book)],
    );
  }
}
