import '../../ui.dart';

/// 6.6 Хайлт олдсонгүй — Dashka
/// Бусад дэлгэцийн дотор харагддаг хэсэг (Scaffold-гүй). Constructor-ийг өөрчлөхгүй.
class NoResultsView extends StatelessWidget {
  const NoResultsView({super.key, required this.query, this.onAskAi});

  /// Хайсан үг
  final String query;
  final VoidCallback? onAskAi;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmptyState(
          icon: TeadIcons.search,
          iconBackground: c.bgMuted,
          title: context.tr('no_results_for_cardiologist', {'кардиолог': query, 'cardiologist': query}),
          body: context.t('try_other_words_or_let_the_ai_check_your'),
        ),
        if (onAskAi != null)
          TeadButton(label: context.t('check_with_ai'), type: TeadButtonType.secondary, icon: TeadIcons.assistant, onPressed: onAskAi),
      ],
    );
  }
}
