import 'dart:async';

import '../../ui.dart';

/// 1.6 103 · залгаж байна — Anujin
/// SOS handle-ээр залгасны дараа. «Ярьж чадахгүй» хэллэгүүдийг апп чангаар хэлнэ (TTS — дараа нэмнэ).
class CallingScreen extends StatefulWidget {
  const CallingScreen({super.key});

  @override
  State<CallingScreen> createState() => _CallingScreenState();
}

class _CallingScreenState extends State<CallingScreen> {
  Timer? _timer;
  int _sec = 0;
  bool _speaker = true;
  bool _mute = false;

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

  void _say(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('🔊 $text')));

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final white = c.textInverse;
    Widget control(IconData icon, String key, bool on, VoidCallback onTap) => Expanded(
          child: Semantics(
            button: true,
            toggled: on,
            label: context.t(key),
            child: GestureDetector(
              onTap: onTap,
              child: Column(
                children: [
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(color: on ? white : white.withValues(alpha: 0.15), shape: BoxShape.circle),
                    child: Icon(icon, color: on ? c.bgInverse : white),
                  ),
                  const SizedBox(height: 8),
                  Text(context.t(key), style: TeadText.labelSmall.copyWith(color: white)),
                ],
              ),
            ),
          ),
        );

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
                context.tr('connected_00_24', {'00:24': '${two(_sec ~/ 60)}:${two(_sec % 60)}'}),
                textAlign: TextAlign.center,
                style: TeadText.labelMedium.copyWith(color: white),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 14, 8),
                decoration: BoxDecoration(color: white.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(TeadSize.radiusFull)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(TeadIcons.mapPin, size: 16, color: white),
                    const SizedBox(width: 6),
                    Flexible(child: Text(context.t('location_sent_bayanzurkh_26th_khoroo_bld'), style: TeadText.labelSmall.copyWith(color: white))),
                  ],
                ),
              ),
            ),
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
              Row(
                children: [
                  control(TeadIcons.volume, 'speaker', _speaker, () => setState(() => _speaker = !_speaker)),
                  control(TeadIcons.mic, 'mute', _mute, () => setState(() => _mute = !_mute)),
                  control(TeadIcons.mapPin, 'location', false, () {}),
                ],
              ),
              const SizedBox(height: 20),
              TeadButton(label: context.t('end_call'), type: TeadButtonType.destructive, icon: TeadIcons.phone, onPressed: () => context.pop()),
            ],
          ),
        ),
      ),
    );
  }
}
