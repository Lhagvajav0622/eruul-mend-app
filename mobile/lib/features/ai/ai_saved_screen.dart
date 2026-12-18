import '../../ui.dart';

/// 2.11d Үнэлгээ хадгалагдлаа - Namjilmaa
/// Зочноор хийсэн үнэлгээг нэвтэрсний дараа өөрийн түүх рүү холбоно.
class AiSavedScreen extends StatefulWidget {
  const AiSavedScreen({super.key});

  @override
  State<AiSavedScreen> createState() => _AiSavedScreenState();
}

class _AiSavedScreenState extends State<AiSavedScreen> {
  @override
  void initState() {
    super.initState();
    final s = TriageSession.instance;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = AppScope.read(context);
      if (app.isSignedIn && s.id != null && s.guestToken != null && !demoMode) {
        app.api.claimTriage(s.id!, s.guestToken!).catchError((_) {});
      }
    });
  }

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
