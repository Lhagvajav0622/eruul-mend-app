import '../../ui.dart';

/// 2.11d Үнэлгээ хадгалагдлаа - Namjilmaa
class AiSavedScreen extends StatelessWidget {
  const AiSavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ResultPage(
      icon: TeadIcons.circleCheck,
      title: context.t('assessment_saved'),
      subtitle: context.t('you_can_view_it_in_your_medical_history'),
      actions: [
        TeadButton(label: context.t('view_medical_history'), onPressed: () => context.go('/health/history')),
        TeadButton(label: context.t('back_to_home'), type: TeadButtonType.tertiary, onPressed: () => context.go('/home')),
      ],
    );
  }
}
