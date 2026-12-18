import '../../ui.dart';

/// 2.6 Яагаад ийм дүн? - Namjilmaa
class AiWhyScreen extends StatelessWidget {
  const AiWhyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = TriageSession.instance;
    final r = s.result;
    final specialty = (r?.specialty == null || r!.specialty == 'emergency') ? 'internal' : r.specialty;
    void book() {
      BookingDraft.instance
        ..reset()
        ..assessmentId = s.id
        ..aiSummary = r?.ai?.summary ?? context.t('ai_assessment_see_a_doctor_today')
        ..department = Department(id: specialty, slug: specialty, name: '', doctorCount: 0);
      context.push('/book/doctors');
    }

    // Дүрмийн шалтгаан (pain:6, fever:>38.5 гэх мэт) -> ойлгомжтой текст
    String reason(String code) {
      final mn = AppScope.read(context).locale.languageCode == 'mn';
      final parts = code.split(':');
      return switch (parts.first) {
        'pain' => mn ? 'Өвдөлт ${parts.last}/10' : 'Pain ${parts.last}/10',
        'fever' => mn ? 'Халуун ${parts.last}' : 'Fever ${parts.last}',
        'duration' => mn ? '1 долоо хоногоос удсан' : 'Lasting over a week',
        'infant_with_fever' => mn ? '1 хүртэлх насны хүүхэд халуурсан' : 'Baby under 1 with fever',
        'age' => mn ? '65-аас дээш настай' : 'Aged 65+',
        'stiff_neck_with_fever' => mn ? 'Хүзүү хөшиж, өндөр халуурсан' : 'Stiff neck with high fever',
        'red_flag' => mn ? 'Аюултай шинж тэмдэг' : 'Danger sign',
        'ai' => mn ? 'AI нэмэлт шалгалтаар' : 'Raised by the AI check',
        _ => code,
      };
    }

    final symptom = s.answers['symptom'];
    final items = [
      if (symptom is String && symptom.isNotEmpty) symptom,
      ...?r?.reasons.map(reason),
    ];

    return TeadPage(
      title: context.t('why_this_result_2'),
      children: [
        SectionHeader(title: context.t('from_your_answers')),
        BulletCard(items: items.isEmpty ? [context.t('mild_symptoms_only')] : items),
        if (r?.ai?.summary != null) ...[
          SectionHeader(title: context.t('ai_explanation')),
          BulletCard(items: [r!.ai!.summary]),
        ],
        SectionHeader(title: context.t('which_doctor_to_see')),
        PackageCard(
          icon: TeadIcons.stethoscope,
          title: context.t(switch (specialty) {
            'cardiology' => 'cardiology',
            'neurology' => 'neurology',
            'pediatrics' => 'pediatrics',
            'dental' => 'dental',
            'dermatology' => 'dermatology',
            _ => 'internal_medicine',
          }),
          subtitle: context.t('available_at_partner_clinics'),
          onTap: book,
        ),
      ],
      bottom: [TeadButton(label: context.t('choose_a_doctor_and_book'), onPressed: book)],
    );
  }
}