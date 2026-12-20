import '../../ui.dart';

/// Tab-тай дэлгэцүүдийн хүрээ: доор Floating tab bar, баруун доор 103 handle.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    // Энгийн горимд нүүр дэлгэц доод цэсгүй, бусад хэсэгт буцах зам болж үлдэнэ
    final hideTabs = AppScope.of(context).simpleMode && shell.currentIndex == 0;
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            // Tab солиход шинэ дэлгэц зөөлөн тодорно
            child: TweenAnimationBuilder<double>(
              key: ValueKey(shell.currentIndex),
              tween: Tween(begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0, end: 1),
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              builder: (_, t, child) => Opacity(opacity: 0.4 + 0.6 * t, child: Transform.translate(offset: Offset(0, 8 * (1 - t)), child: child)),
              child: shell,
            ),
          ),
          Positioned(right: 0, bottom: 130, child: SosHandle(onCall: () => context.push('/calling'))),
        ],
      ),
      bottomNavigationBar: hideTabs
          ? null
          : FloatingTabBar(
              index: shell.currentIndex,
              onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
            ),
    );
  }
}
