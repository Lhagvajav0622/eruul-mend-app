import 'dart:async';

import '../../ui.dart';

/// 1.6 103 · залгаж байна - Anujin
/// SOS handle-ээр залгасны дараа (дуудлага өөрөө утасны апп-аар явна).
/// Ярьж чадахгүй бол хэллэгийг апп чанга яригчаар хэлнэ, байршлаа GPS-ээр харуулна.
class CallingScreen extends StatefulWidget {
  const CallingScreen({super.key});

  @override
  State<CallingScreen> createState() => _CallingScreenState();
}

class _CallingScreenState extends State<CallingScreen> {
  Timer? _timer;
  int _sec = 0;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() => _sec++));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _say(String text) {
    if (text.trim().isEmpty) return;
    Speech.speak(text, AppScope.read(context).locale.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final white = c.textInverse;
    return Scaffold(
      backgroundColor: c.bgInverse,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          children: [
            Center(
              child: Container(
                width: 128,
                height: 128,
                decoration: BoxDecoration(color: c.bgError.withValues(alpha: 0.3), shape: BoxShape.circle),
                alignment: Alignment.center,
                child: Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(color: c.bgError, shape: BoxShape.circle),
                  child: Icon(TeadIcons.phone, size: 40, color: c.iconOnBrand),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(context.t('103_ambulance'), textAlign: TextAlign.center, style: TeadText.headingH3.copyWith(color: white)),
            Semantics(
              liveRegion: true,
              child: Text(
                '${context.t('calling_103')} · ${two(_sec ~/ 60)}:${two(_sec % 60)}',
                textAlign: TextAlign.center,
                style: TeadText.labelMedium.copyWith(color: white),
              ),
            ),
            const SizedBox(height: 8),
            const LocationCard(dark: true),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: white.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(TeadSize.radiusCard)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(context.t('can_t_speak'), style: TeadText.headingH4.copyWith(color: white)),
                  const SizedBox(height: 4),
                  Text(context.t('tap_and_the_app_will_say_it_out_loud_for'), style: TeadText.bodySmall.copyWith(color: white)),
                  for (final k in const ['i_can_t_breathe_well', 'someone_has_fainted', 'i_can_t_speak_please_come_help']) ...[
                    const SizedBox(height: 12),
                    TeadButton(label: context.t(k), type: TeadButtonType.secondary, icon: TeadIcons.volume, onPressed: () => _say(context.t(k))),
                  ],
                  const SizedBox(height: 12),
                  TextField(
                    style: TeadText.bodyMedium.copyWith(color: c.textPrimary),
                    textInputAction: TextInputAction.send,
                    onSubmitted: _say,
                    decoration: InputDecoration(
                      hintText: context.t('type_your_own'),
                      filled: true,
                      fillColor: c.bgSurface,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(TeadSize.radiusInput)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TeadButton(label: context.t('call_103_again'), type: TeadButtonType.destructive, icon: TeadIcons.phone, onPressed: call103),
              const SizedBox(height: 8),
              TeadButton(label: context.t('close'), type: TeadButtonType.secondary, onPressed: () => context.pop()),
            ],
          ),
        ),
      ),
    );
  }
}