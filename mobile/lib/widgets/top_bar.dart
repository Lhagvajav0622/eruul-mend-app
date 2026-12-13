import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Tead Top bar (Figma: Navigation -> Top bar). Буцах товч автоматаар.
class TopBar extends StatelessWidget implements PreferredSizeWidget {
  const TopBar({super.key, required this.title, this.actions, this.showBack = true});

  final String title;
  final List<Widget>? actions;
  final bool showBack;

  @override
  Size get preferredSize => const Size.fromHeight(56);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppBar(
      backgroundColor: c.bgSurface,
      surfaceTintColor: Colors.transparent,
      foregroundColor: c.textPrimary,
      centerTitle: true,
      automaticallyImplyLeading: showBack,
      title: Text(title, style: TeadText.headingH4.copyWith(color: c.textPrimary)),
      actions: actions,
      shape: Border(bottom: BorderSide(color: c.borderSubtle)),
    );
  }
}
