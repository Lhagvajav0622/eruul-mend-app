import 'package:flutter/services.dart';

import '../../ui.dart';

/// 4.7c Сахар гараар оруулах — Лхагважав
class GlucoseManualScreen extends StatefulWidget {
  const GlucoseManualScreen({super.key});

  @override
  State<GlucoseManualScreen> createState() => _GlucoseManualScreenState();
}

class _GlucoseManualScreenState extends State<GlucoseManualScreen> {
  final _value = TextEditingController();
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  double? get _parsed => double.tryParse(_value.text.replaceAll(',', '.'));

  Future<void> _save() async {
    final v = _parsed;
    if (v == null || v < 1 || v > 35) {
      setState(() => _error = context.t('e_g_6_8'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await AppScope.read(context).api.addGlucose(v);
      if (mounted) context.pushReplacement('/health/glucose?fresh=1');
    } on ApiException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TeadPage(
      title: context.t('enter_glucose_manually'),
      gap: 20,
      children: [
        Text(context.t('blood_glucose_level'), textAlign: TextAlign.center, style: TeadText.headingH3.copyWith(color: c.textPrimary)),
        Text(context.t('enter_the_reading_in_mmol_l'), textAlign: TextAlign.center, style: TeadText.bodyMedium.copyWith(color: c.textSecondary)),
        TextField(
          controller: _value,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
          textAlign: TextAlign.center,
          style: TeadText.displayMedium.copyWith(color: c.textPrimary),
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: context.t('reading_mmol_l'),
            hintText: '6.8',
            helperText: context.t('e_g_6_8'),
            errorText: _error,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(TeadSize.radiusInput)),
          ),
        ),
      ],
      bottom: [TeadButton(label: context.t('save_reading'), loading: _saving, onPressed: _parsed == null ? null : _save)],
    );
  }
}
