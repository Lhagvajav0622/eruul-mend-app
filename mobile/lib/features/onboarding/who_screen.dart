import '../../ui.dart';

/// OB.3 Хэнд зориулж - Namjilmaa
/// Олон сонголттой. Сонгоогүй бол "Үргэлжлүүлэх" идэвхгүй.
class WhoScreen extends StatefulWidget {
  const WhoScreen({super.key});

  @override
  State<WhoScreen> createState() => _WhoScreenState();
}

class _WhoScreenState extends State<WhoScreen> {
  late final Set<String> _selected = {...AppScope.read(context).audience};

  void _toggle(String id) => setState(() => _selected.contains(id) ? _selected.remove(id) : _selected.add(id));

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final looks = {
      'myself': (TeadIcons.user, c.bgBrandSubtle, c.iconBrand),
      'child': (TeadIcons.baby, c.bgInfoSubtle, c.textInfo),
      'elderly': (TeadIcons.heartHandshake, c.bgWarningSubtle, c.iconWarning),
      'chronic': (TeadIcons.activity, c.bgSuccessSubtle, c.iconSuccess),
    };
    final options = [
      ('myself', 'myself', 'your_own_symptoms_visits_and_meds'),
      ('child', 'for_my_child', 'questions_suited_to_age_and_weight'),
      ('elderly', 'for_an_elderly_parent', 'track_your_parents_visits_and_meds'),
      ('chronic', 'for_someone_with_a_chronic_condition', 'diabetes_blood_pressure_etc'),
    ];
    return TeadPage(
      title: '',
      header: ProgressHeader(
        value: 0.5,
        skipLabel: context.t('skip'),
        onSkip: () {
          AppScope.read(context).finishOnboarding();
          context.go('/home');
        },
      ),
      gap: 12,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        PageHeading(title: context.t('who_will_you_use_it_for'), subtitle: context.t('you_can_choose_more_than_one')),
        const SizedBox(height: 4),
        for (final (id, title, sub) in options)
          OptionCard(
            icon: looks[id]!.$1,
            iconBackground: looks[id]!.$2,
            iconColor: looks[id]!.$3,
            title: context.t(title),
            subtitle: context.t(sub),
            selected: _selected.contains(id),
            multi: true,
            onTap: () => _toggle(id),
          ),
      ],
      bottom: [
        TeadButton(
          label: context.t('continue'),
          onPressed: _selected.isEmpty
              ? null
              : () {
                  AppScope.read(context).setAudience(_selected);
                  context.push('/onboarding/reading');
                },
        ),
      ],
    );
  }
}