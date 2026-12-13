import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import 'top_bar.dart';

/// Хараахан хийгдээгүй дэлгэцийн түр орлуулагч.
/// Хийх хүн энэ мөрийг өөрийн дэлгэцээр солино.
class TodoScreen extends StatelessWidget {
  const TodoScreen({super.key, required this.code, required this.title, required this.owner});

  /// Figma дахь дэлгэцийн дугаар, жишээ нь '3.5'
  final String code;
  final String title;
  final String owner;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: TopBar(title: title),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.construction_outlined, size: 48, color: c.iconSecondary),
              const SizedBox(height: 12),
              Text('$code · $title', style: TeadText.headingH4.copyWith(color: c.textPrimary), textAlign: TextAlign.center),
              const SizedBox(height: 4),
              Text('Хийх: $owner', style: TeadText.bodySmall.copyWith(color: c.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Хараахан хийгдээгүй жижиг хэсгийн (view) түр орлуулагч.
class TodoBox extends StatelessWidget {
  const TodoBox({super.key, required this.code, required this.title, required this.owner});

  final String code;
  final String title;
  final String owner;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(border: Border.all(color: c.borderDefault), borderRadius: BorderRadius.circular(TeadSize.radiusLg)),
      child: Text('$code · $title\nХийх: $owner', textAlign: TextAlign.center, style: TeadText.bodySmall.copyWith(color: c.textSecondary)),
    );
  }
}
