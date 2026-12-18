import '../../ui.dart';

/// 0.4 / 0.5 Заавар (coach marks) - Namjilmaa
/// Онбордингийн дараа нэг удаа: 1/2 - 103 товч, 2/2 - AI товч. Дуусахад нүүр рүү.
class CoachScreen extends StatefulWidget {
  const CoachScreen({super.key});

  @override
  State<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> {
  int _step = 1;

  void _done() => context.go('/home');

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      body: Stack(
        children: [
          // Ард нь нүүрний загвар (хөдөлгөөнгүй)
          ExcludeSemantics(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppHeader(initials: '', onMenu: () {}, onBell: () {}),
                    const SizedBox(height: 12),
                    SymptomCheckCard(
                      title: context.t('not_feeling_well'),
                      description: context.t('describe_your_symptoms_and_learn_how_urg'),
                      buttonLabel: context.t('check_symptoms'),
                      onPressed: () {},
                    ),
                    const SizedBox(height: 12),
                    Text(context.t('packages'), style: TeadText.headingH4.copyWith(color: c.textPrimary)),
                    const SizedBox(height: 12),
                    PackageCard(title: context.t('full_body_check_up'), subtitle: context.t('100_000_12_markers'), onTap: () {}),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(child: ColoredBox(color: c.bgOverlay)),
          // 103 товч (1/2 үед тод харагдана)
          if (_step == 1) const Positioned(right: 0, bottom: 150, child: ExcludeSemantics(child: SosHandle())),
          Align(
            alignment: Alignment.bottomCenter,
            child: _step == 2 ? FloatingTabBar(index: 3, onTap: (_) => _done()) : const SizedBox.shrink(),
          ),
          // Coach mark
          Positioned(
            // 1/2: карт 103 товчийн зүүн талд, сум нь товчийн голыг баруун тийш заана (товч: right 0, bottom 150, 48x96)
            // 2/2: карт AI товчийн дээр, сум доош заана
            right: _step == 1 ? 48 + 6 : 16,
            bottom: _step == 1 ? 150 : 104,
            child: CoachMark(
              title: context.t(_step == 1 ? 'call_103_fast' : 'talk_to_ai'),
              body: context.t(_step == 1 ? 'drag_the_bottom_right_button_to_the_left' : 'tap_here_to_type_or_say_your_symptoms_th'),
              step: '$_step/2',
              skipLabel: _step == 1 ? context.t('skip') : null,
              onSkip: _done,
              gotItLabel: context.t('got_it'),
              onGotIt: () => _step == 1 ? setState(() => _step = 2) : _done(),
              arrowRight: _step == 1 ? null : 18,
              arrowSideBottom: _step == 1 ? 48 : null,
            ),
          ),
        ],
      ),
    );
  }
}