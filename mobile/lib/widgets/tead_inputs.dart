import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/app_theme.dart';
import 'tead_icons.dart';
import 'tead_layout.dart';

/// Талбарын доорх туслах текст (икон + текст). Алдаатай бол улаан.
class SupportText extends StatelessWidget {
  const SupportText(this.text, {super.key, this.error = false});

  final String text;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(error ? TeadIcons.alertCircle : TeadIcons.info, size: 16, color: error ? c.iconError : c.iconSecondary),
        const SizedBox(width: 6),
        Expanded(child: Text(text, style: TeadText.bodySmall.copyWith(color: error ? c.textError : c.textTertiary))),
      ],
    );
  }
}

/// Tead OTP input (Figma: OTP input) - 6 оронтой код. Нэг нуугдсан TextField + 6 нүд.
class OtpInput extends StatefulWidget {
  const OtpInput({super.key, required this.controller, this.length = 6, this.error, this.onCompleted, this.autofocus = true});

  final TextEditingController controller;
  final int length;
  final String? error;
  final ValueChanged<String>? onCompleted;
  final bool autofocus;

  @override
  State<OtpInput> createState() => _OtpInputState();
}

class _OtpInputState extends State<OtpInput> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onChange);
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onChange);
    _focus.dispose();
    super.dispose();
  }

  void _onChange() {
    setState(() {});
    if (widget.controller.text.length == widget.length) widget.onCompleted?.call(widget.controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = widget.controller.text;
    final hasError = widget.error != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            // Дэлгэц уншигч болон гарнаас бичих жинхэнэ талбар (харагдахгүй)
            Opacity(
              opacity: 0,
              child: SizedBox(
                height: 56,
                child: TextField(
                  controller: widget.controller,
                  focusNode: _focus,
                  autofocus: widget.autofocus,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  maxLength: widget.length,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(counterText: ''),
                ),
              ),
            ),
            GestureDetector(
              onTap: () => _focus.requestFocus(),
              child: ExcludeSemantics(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < widget.length; i++) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          height: 56,
                          width: 48,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: c.bgSurface,
                            borderRadius: BorderRadius.circular(TeadSize.radiusInput),
                            border: Border.all(
                              color: hasError
                                  ? c.borderError
                                  : (_focus.hasFocus && i == text.length ? c.borderBrand : c.borderDefault),
                              width: hasError || (_focus.hasFocus && i == text.length) ? 2 : 1,
                            ),
                          ),
                          child: Text(i < text.length ? text[i] : '', style: TeadText.headingH2.copyWith(color: c.textPrimary)),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        if (hasError) ...[const SizedBox(height: 8), SupportText(widget.error!, error: true)],
      ],
    );
  }
}

/// Tead Phone input (Figma: Phone input) - "+976 | 9999 9999"
class PhoneInput extends StatelessWidget {
  const PhoneInput({super.key, required this.label, required this.controller, this.helper, this.error, this.autofocus = false, this.onSubmitted});

  final String label;
  final TextEditingController controller;
  final String? helper;
  final String? error;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasError = error != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: TeadText.labelMedium.copyWith(color: c.textSecondary)),
        const SizedBox(height: 6),
        Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: c.bgSurface,
            borderRadius: BorderRadius.circular(TeadSize.radiusInput),
            border: Border.all(color: hasError ? c.borderError : c.borderDefault),
          ),
          child: Row(
            children: [
              Text('+976', style: TeadText.bodyMedium.copyWith(color: c.textPrimary)),
              const SizedBox(width: 10),
              Container(width: 1, height: 24, color: c.borderDefault),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  autofocus: autofocus,
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumberNational],
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
                  onSubmitted: onSubmitted,
                  style: TeadText.bodyMedium.copyWith(color: c.textPrimary),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: '9999 9999',
                    hintStyle: TeadText.bodyMedium.copyWith(color: c.textPlaceholder),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (hasError || helper != null) ...[const SizedBox(height: 6), SupportText(error ?? helper!, error: hasError)],
      ],
    );
  }
}

/// Tead Register input (Figma: Register input) - 2 үсэг + 8 орон (3.8, 5.3b).
/// Үсэг дээр дарахад [onPickLetter] дуудагдана (3.8b үсэг сонгох sheet).
class RegisterInput extends StatelessWidget {
  const RegisterInput({
    super.key,
    required this.label,
    required this.letters,
    required this.digits,
    required this.onPickLetter,
    this.helper,
    this.error,
  });

  final String label;

  /// 2 үсэг, хоосон бол ''
  final List<String> letters;
  final TextEditingController digits;
  final ValueChanged<int> onPickLetter;
  final String? helper;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final hasError = error != null;
    BoxDecoration box() => BoxDecoration(
          color: c.bgSurface,
          borderRadius: BorderRadius.circular(TeadSize.radiusInput),
          border: Border.all(color: hasError ? c.borderError : c.borderDefault),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: TeadText.labelMedium.copyWith(color: c.textPrimary)),
        const SizedBox(height: 6),
        Row(
          children: [
            for (var i = 0; i < 2; i++) ...[
              Semantics(
                button: true,
                label: '$label ${i + 1}: ${letters[i]}',
                child: InkWell(
                  onTap: () => onPickLetter(i),
                  borderRadius: BorderRadius.circular(TeadSize.radiusInput),
                  child: Container(
                    width: 64,
                    height: 48,
                    decoration: box(),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(letters[i].isEmpty ? '–' : letters[i], style: TeadText.bodyLargeSemibold.copyWith(color: letters[i].isEmpty ? c.textPlaceholder : c.textPrimary)),
                        const SizedBox(width: 4),
                        Icon(TeadIcons.chevronDown, size: 16, color: c.iconSecondary),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Container(
                height: 48,
                decoration: box(),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                alignment: Alignment.centerLeft,
                child: TextField(
                  controller: digits,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(8)],
                  style: TeadText.bodyLarge.copyWith(color: c.textPrimary),
                  decoration: InputDecoration(
                    isCollapsed: true,
                    border: InputBorder.none,
                    hintText: '00000000',
                    hintStyle: TeadText.bodyLarge.copyWith(color: c.textPlaceholder),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (hasError || helper != null) ...[const SizedBox(height: 6), SupportText(error ?? helper!, error: hasError)],
      ],
    );
  }
}

/// Tead Select (Figma: Select) - дарахад [onTap] (sheet нээх г.м.)
class TeadSelect extends StatelessWidget {
  const TeadSelect({super.key, required this.label, required this.value, this.placeholder, required this.onTap, this.helper});

  final String label;
  final String? value;
  final String? placeholder;
  final VoidCallback onTap;
  final String? helper;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: TeadText.labelMedium.copyWith(color: c.textSecondary)),
        const SizedBox(height: 6),
        Semantics(
          button: true,
          label: label,
          value: value,
          child: Material(
            color: c.bgSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(TeadSize.radiusInput),
              side: BorderSide(color: c.borderDefault),
            ),
            child: InkWell(
              borderRadius: BorderRadius.circular(TeadSize.radiusInput),
              onTap: onTap,
              child: SizedBox(
                height: 48,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          value ?? placeholder ?? '',
                          style: TeadText.bodyMedium.copyWith(color: value == null ? c.textPlaceholder : c.textPrimary),
                        ),
                      ),
                      Icon(TeadIcons.chevronDown, size: 20, color: c.iconSecondary),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (helper != null) ...[const SizedBox(height: 6), SupportText(helper!)],
      ],
    );
  }
}

/// Tead Chat input (Figma: Chat input) - 2.3
class ChatInput extends StatelessWidget {
  const ChatInput({super.key, required this.controller, required this.hint, required this.onSend, this.onMic, this.onAttach});

  final TextEditingController controller;
  final String hint;
  final VoidCallback onSend;
  final VoidCallback? onMic;
  final VoidCallback? onAttach;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: c.bgSurface, border: Border(top: BorderSide(color: c.borderDefault))),
      child: Row(
        children: [
          if (onAttach != null) IconButton(onPressed: onAttach, icon: Icon(TeadIcons.paperclip, color: c.iconSecondary), tooltip: '+'),
          Expanded(
            child: Container(
              height: 44,
              padding: const EdgeInsets.only(left: 16, right: 4),
              decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(TeadSize.radiusFull)),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => onSend(),
                      style: TeadText.bodyMedium.copyWith(color: c.textPrimary),
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        hintText: hint,
                        hintStyle: TeadText.bodyMedium.copyWith(color: c.textPlaceholder),
                      ),
                    ),
                  ),
                  if (onMic != null) IconButton(onPressed: onMic, icon: Icon(TeadIcons.mic, color: c.iconSecondary), tooltip: 'Mic'),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) {
              final enabled = controller.text.trim().isNotEmpty;
              return IconButton.filled(
                onPressed: enabled ? onSend : null,
                style: IconButton.styleFrom(
                  backgroundColor: c.bgBrand,
                  disabledBackgroundColor: c.bgDisabled,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(TeadSize.radiusButton)),
                ),
                icon: Icon(TeadIcons.send, color: enabled ? c.iconOnBrand : c.textDisabled),
                tooltip: 'Send',
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Хайлтын талбар (Figma: Input + search icon) - 1.1, 3.1, 3.2, 6.6
class TeadSearchField extends StatelessWidget {
  const TeadSearchField({super.key, required this.hint, this.controller, this.onChanged, this.onSubmitted, this.autofocus = false});

  final String hint;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    OutlineInputBorder border(Color color, [double w = 1]) =>
        OutlineInputBorder(borderRadius: BorderRadius.circular(TeadSize.radiusInput), borderSide: BorderSide(color: color, width: w));
    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      autofocus: autofocus,
      textInputAction: TextInputAction.search,
      style: TeadText.bodyMedium.copyWith(color: c.textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TeadText.bodyMedium.copyWith(color: c.textPlaceholder),
        prefixIcon: Padding(padding: const EdgeInsets.only(left: 16, right: 8), child: Icon(TeadIcons.search, color: c.iconSecondary, size: 20)),
        prefixIconConstraints: const BoxConstraints(minWidth: 44, minHeight: 20),
        constraints: const BoxConstraints(minHeight: 44, maxHeight: 44),
        filled: true,
        fillColor: c.bgSurface,
        contentPadding: const EdgeInsets.fromLTRB(0, 10, 16, 10),
        enabledBorder: border(c.borderStrong),
        focusedBorder: border(c.borderFocus, 2),
      ),
    );
  }
}

/// Регистрийн 2 үсэг сонгох sheet (Figma: 3.8b). Хоёр үсгийг дарааллаар сонгуулна.
Future<List<String>?> pickRegisterLetters(
  BuildContext context, {
  required String title,
  required List<String> labels,
  required String hint,
  required String doneLabel,
  List<String> current = const ['', ''],
}) {
  const alphabet = 'АБВГДЕЁЖЗИЙКЛМНОӨПРСТУҮФХЦЧШЩЪЫЬЭЮЯ';
  final picked = [...current];
  var index = 0;
  return showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    showDragHandle: false,
    useSafeArea: true,
    backgroundColor: context.colors.bgSurface,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        final c = context.colors;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SheetHandle(),
              Text(title, style: TeadText.headingH4.copyWith(color: c.textPrimary)),
              const SizedBox(height: 16),
              Row(
                children: [
                  for (var i = 0; i < 2; i++) ...[
                    if (i > 0) const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => setState(() => index = i),
                      child: Container(
                        width: 64,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(TeadSize.radiusInput),
                          border: Border.all(color: i == index ? c.borderFocus : c.borderDefault, width: i == index ? 2 : 1),
                        ),
                        child: Text(picked[i].isEmpty ? '–' : picked[i], style: TeadText.bodyLargeSemibold.copyWith(color: c.textPrimary)),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              Text(labels[index], style: TeadText.labelMedium.copyWith(color: c.textSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final l in alphabet.split(''))
                    SizedBox(
                      width: 44,
                      height: 44,
                      child: OutlinedButton(
                        onPressed: () => setState(() {
                          picked[index] = l;
                          if (index == 0) index = 1;
                        }),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: picked[index] == l ? c.bgBrandSubtle : null,
                          side: BorderSide(color: picked[index] == l ? c.borderBrand : c.borderDefault),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(TeadSize.radiusButton)),
                        ),
                        child: Text(l, style: TeadText.labelLarge.copyWith(color: c.textPrimary)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Text(hint, style: TeadText.caption.copyWith(color: c.textSecondary)),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: picked.every((s) => s.isNotEmpty) ? () => Navigator.pop(context, picked) : null,
                style: FilledButton.styleFrom(
                  backgroundColor: c.bgBrand,
                  minimumSize: const Size.fromHeight(48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(TeadSize.radiusButton)),
                ),
                child: Text(doneLabel, style: TeadText.buttonMedium.copyWith(color: c.textOnBrand)),
              ),
            ],
          ),
        );
      },
    ),
  );
}
