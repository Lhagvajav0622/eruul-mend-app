import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

/// Tead Input (Figma: Inputs -> Input). Label + талбар + support text (икон, fill width).
class TeadInput extends StatelessWidget {
  const TeadInput({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.error,
    this.keyboardType,
    this.prefixText,
    this.onChanged,
    this.autofocus = false,
    this.maxLength,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint;

  /// Туслах текст - Tead дүрмээр үргэлж харагдана
  final String? helper;

  /// Алдаа байвал helper-ийн оронд улаанаар
  final String? error;
  final TextInputType? keyboardType;
  final String? prefixText;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasError = error != null;
    OutlineInputBorder border(Color color, [double w = 1]) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(TeadSize.radiusInput), borderSide: BorderSide(color: color, width: w));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: TeadText.labelMedium.copyWith(color: c.textPrimary)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          autofocus: autofocus,
          maxLength: maxLength,
          style: TeadText.bodyLarge.copyWith(color: c.textPrimary),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TeadText.bodyLarge.copyWith(color: c.textPlaceholder),
            prefixText: prefixText,
            counterText: '',
            filled: true,
            fillColor: c.bgSurface,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            enabledBorder: border(hasError ? c.borderError : c.borderDefault),
            focusedBorder: border(hasError ? c.borderError : c.borderFocus, 2),
          ),
        ),
        if (helper != null || hasError) ...[
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(hasError ? Icons.error_outline : Icons.info_outline, size: 16, color: hasError ? c.iconError : c.iconSecondary),
              const SizedBox(width: 6),
              Expanded(
                child: Text(error ?? helper!, style: TeadText.caption.copyWith(color: hasError ? c.textError : c.textSecondary)),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
