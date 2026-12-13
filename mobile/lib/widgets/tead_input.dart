import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import 'tead_inputs.dart';

/// Tead Input (Figma: Inputs -> Input · md). Label + 44px талбар + support text.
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
    this.inputFormatters,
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
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasError = error != null;
    OutlineInputBorder border(Color color, [double w = 1]) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(TeadSize.radiusInput), borderSide: BorderSide(color: color, width: w));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: TeadText.labelMedium.copyWith(color: c.textSecondary)),
        const SizedBox(height: 6),
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(TeadSize.radiusInput),
            boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1))],
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            onChanged: onChanged,
            autofocus: autofocus,
            maxLength: maxLength,
            inputFormatters: inputFormatters,
            style: TeadText.bodyMedium.copyWith(color: c.textPrimary),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TeadText.bodyMedium.copyWith(color: c.textPlaceholder),
              prefixText: prefixText,
              counterText: '',
              constraints: const BoxConstraints(minHeight: 44),
              filled: true,
              fillColor: c.bgSurface,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              enabledBorder: border(hasError ? c.borderError : c.borderStrong),
              focusedBorder: border(hasError ? c.borderError : c.borderBrand, 2),
            ),
          ),
        ),
        if (helper != null || hasError) ...[const SizedBox(height: 6), SupportText(error ?? helper!, error: hasError)],
      ],
    );
  }
}
