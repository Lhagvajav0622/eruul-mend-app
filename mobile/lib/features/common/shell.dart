import '../../ui.dart';

/// Tab-тай дэлгэцүүдийн хүрээ: доор Floating tab bar, баруун доор 103 handle.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          SafeArea(bottom: false, child: shell),
          Positioned(right: 0, bottom: 130, child: SosHandle(onCall: () => context.push('/calling'))),
        ],
      ),
      bottomNavigationBar: FloatingTabBar(
        index: shell.currentIndex,
        onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
      ),
    );
  }
}
