import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/floating_tab_bar.dart';
import '../../widgets/sos_handle.dart';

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
          const Positioned(right: 0, bottom: 130, child: SosHandle()),
        ],
      ),
      bottomNavigationBar: FloatingTabBar(
        index: shell.currentIndex,
        onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
      ),
    );
  }
}
