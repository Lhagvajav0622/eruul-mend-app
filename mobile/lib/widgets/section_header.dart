import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Tead Section header: гарчиг + баруун талд "Бүгд" гэх мэт холбоос
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      header: true,
      child: Row(
        children: [
          Expanded(child: Text(title, style: TeadText.headingH4.copyWith(color: c.textPrimary))),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(minimumSize: const Size(32, 26), padding: const EdgeInsets.symmetric(horizontal: 4), tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              child: Text(action!, style: TeadText.labelMedium.copyWith(color: c.textBrand)),
            ),
        ],
      ),
    );
  }
}
