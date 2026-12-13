import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/theme/app_theme.dart';
import 'tead_icons.dart';

/// Tead Top bar (Figma: Navigation -> Top bar). 40x40 товчнууд, гарчиг SemiBold 18.
class TopBar extends StatelessWidget implements PreferredSizeWidget {
  const TopBar({super.key, required this.title, this.actions, this.showBack = true});

  final String title;
  final List<Widget>? actions;
  final bool showBack;

  @override
  Size get preferredSize => const Size.fromHeight(48);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final canPop = showBack && (ModalRoute.of(context)?.impliesAppBarDismissal ?? false);
    final parent = showBack && !canPop ? parentPath(context) : null;
    return AppBar(
        backgroundColor: c.bgSurface,
        surfaceTintColor: Colors.transparent,
        foregroundColor: c.textSecondary,
        centerTitle: true,
        toolbarHeight: 48,
        leadingWidth: 48,
        automaticallyImplyLeading: false,
        leading: canPop || parent != null
            ? Padding(
                padding: const EdgeInsets.only(left: 8),
                child: IconButton(
                  onPressed: () => canPop ? Navigator.maybePop(context) : context.go(parent!),
                  tooltip: MaterialLocalizations.of(context).backButtonTooltip,
                  icon: const Icon(TeadIcons.arrowLeft),
                ),
              )
            : null,
        title: Text(title, style: TeadText.headingH4.copyWith(color: c.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: actions == null ? null : [Padding(padding: const EdgeInsets.only(right: 8), child: Row(mainAxisSize: MainAxisSize.min, children: actions!))],
        shape: Border(bottom: BorderSide(color: c.borderDefault)),
    );
  }
}

/// Tab-ын үндсэн дэлгэцүүд - буцах товчгүй
const _roots = {'/home', '/book', '/health', '/ai', '/profile', '/onboarding', '/login'};

/// Шууд холбоосоор орсон үед буцах зам: /health/meds/all -> /health/meds
String? parentPath(BuildContext context) {
  String path;
  try {
    path = GoRouterState.of(context).uri.path;
  } catch (_) {
    return null;
  }
  if (_roots.contains(path)) return null;
  final i = path.lastIndexOf('/');
  if (i <= 0) return '/home';
  final up = path.substring(0, i);
  return up == '/book/detail' || up == '/book/reschedule' ? '/book/mine' : up;
}
