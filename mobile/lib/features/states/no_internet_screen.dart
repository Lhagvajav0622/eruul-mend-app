import '../../ui.dart';

/// 6.5 Интернэт алга — Dashka
/// Холболт тасарсан үед. «Дахин оролдох» өмнөх дэлгэц рүү буцна.
class NoInternetScreen extends StatelessWidget {
  const NoInternetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return TeadPage(
      showTopBar: false,
      center: true,
      children: [
        EmptyState(
          icon: TeadIcons.wifiOff,
          title: context.t('no_internet_connection'),
          body: context.t('check_your_connection_and_try_again'),
          action: TeadButton(
            label: context.t('start_assessment'),
            type: TeadButtonType.secondary,
            icon: TeadIcons.assistant,
            expand: false,
            onPressed: () => context.go('/ai'),
          ),
        ),
      ],
      bottom: [
        EmergencyBanner(text: context.t('if_life_threatening_call_103'), onCall: call103),
        TeadButton(label: context.t('try_again'), onPressed: () => context.canPop() ? context.pop() : context.go('/home')),
      ],
    );
  }
}
