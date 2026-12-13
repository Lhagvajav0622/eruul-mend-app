import '../../ui.dart';

/// 2.10 Дээрдсэн үү? (3 өдрийн дараах асуулт) — Namjilmaa
class AiFollowUpScreen extends StatelessWidget {
  const AiFollowUpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    void again() {
      TriageSession.instance.reset();
      context.pushReplacement('/ai/chat');
    }

    return TeadPage(
      title: context.t('how_you_feel'),
      children: [
        Text(context.t('3_days_ago_cough_sore_throat'), style: TeadText.caption.copyWith(color: c.textSecondary)),
        Semantics(header: true, child: Text(context.t('how_are_you_feeling_now'), style: TeadText.headingH2.copyWith(color: c.textPrimary))),
        TeadButton(
          label: context.t('better'),
          type: TeadButtonType.secondary,
          icon: Icons.sentiment_satisfied_alt,
          onPressed: () => context.go('/home'),
        ),
        TeadButton(label: context.t('same'), type: TeadButtonType.secondary, icon: Icons.sentiment_neutral, onPressed: again),
        TeadButton(label: context.t('worse'), type: TeadButtonType.secondary, icon: Icons.sentiment_dissatisfied, onPressed: again),
      ],
      bottom: [
        Text(context.t('if_the_same_or_worse_we_ll_check_again'), textAlign: TextAlign.center, style: TeadText.caption.copyWith(color: c.textSecondary)),
      ],
    );
  }
}
