import 'package:flutter/services.dart';

import '../../ui.dart';

/// 2.12 AI · дуут горим - Namjilmaa
/// Микрофон дарж ярина, дахин дарахад бичлэг зогсож текст болно (backend: Gemini).
/// Текстийг шалгаад "Илгээх" дарахад AI чат руу буцааж илгээнэ.
class AiVoiceScreen extends StatefulWidget {
  const AiVoiceScreen({super.key});

  @override
  State<AiVoiceScreen> createState() => _AiVoiceScreenState();
}

enum _Mode { idle, recording, transcribing, done }

class _AiVoiceScreenState extends State<AiVoiceScreen> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
  _Mode _mode = _Mode.idle;
  String _text = '';
  String? _error;

  @override
  void dispose() {
    _pulse.dispose();
    if (_mode == _Mode.recording) Speech.stopRecording();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_mode == _Mode.transcribing) return;
    if (_mode == _Mode.recording) return _finish();
    if (demoMode || !Speech.canRecord) {
      setState(() => _error = context.t('voice_not_supported'));
      return;
    }
    setState(() {
      _error = null;
      _text = '';
    });
    HapticFeedback.mediumImpact();
    final err = await Speech.startRecording();
    if (!mounted) return;
    if (err != null) {
      setState(() => _error = context.t('mic_permission_needed'));
      return;
    }
    setState(() => _mode = _Mode.recording);
    if (!MediaQuery.disableAnimationsOf(context)) _pulse.repeat(reverse: true);
  }

  Future<void> _finish() async {
    _pulse.stop();
    HapticFeedback.lightImpact();
    setState(() => _mode = _Mode.transcribing);
    final rec = await Speech.stopRecording();
    if (!mounted) return;
    if (rec.base64.isEmpty) {
      setState(() {
        _mode = _Mode.idle;
        _error = context.t('mic_permission_needed');
      });
      return;
    }
    try {
      final text = await AppScope.read(context).api.transcribe(rec.base64, rec.mimeType);
      if (!mounted) return;
      setState(() {
        _text = text;
        _mode = text.isEmpty ? _Mode.idle : _Mode.done;
        if (text.isEmpty) _error = context.t('could_not_hear_try_again');
      });
    } on ApiException catch (e) {
      setState(() {
        _mode = _Mode.idle;
        _error = e.message ?? context.t('could_not_hear_try_again');
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _mode = _Mode.idle;
          _error = context.t('check_your_connection_and_try_again');
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final recording = _mode == _Mode.recording;
    final label = switch (_mode) {
      _Mode.recording => context.t('listening_tap_to_stop'),
      _Mode.transcribing => context.t('turning_speech_into_text'),
      _Mode.done => context.t('is_this_right'),
      _Mode.idle => context.t('tap_the_mic_and_describe_your_symptoms'),
    };
    return TeadPage(
      title: context.t('voice_mode'),
      center: true,
      children: [
        const SizedBox(height: 24),
        Center(
          child: Semantics(
            button: true,
            label: label,
            child: GestureDetector(
              onTap: _toggle,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (context, child) => Container(
                  width: 160 + 28 * _pulse.value,
                  height: 160 + 28 * _pulse.value,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: recording ? c.bgErrorSubtle : c.bgBrandSubtle, shape: BoxShape.circle),
                  child: child,
                ),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(color: recording ? c.bgError : c.bgBrand, shape: BoxShape.circle),
                  child: _mode == _Mode.transcribing
                      ? Padding(padding: const EdgeInsets.all(40), child: CircularProgressIndicator(color: c.iconOnBrand, strokeWidth: 3))
                      : Icon(recording ? Icons.stop_rounded : TeadIcons.mic, size: 56, color: c.iconOnBrand),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Semantics(liveRegion: true, child: Text(label, textAlign: TextAlign.center, style: TeadText.headingH4.copyWith(color: c.textPrimary))),
        if (_text.isNotEmpty) ...[
          const SizedBox(height: 16),
          Appear(child: AiMessage(text: _text, fromUser: true)),
        ],
        if (_error != null) ...[const SizedBox(height: 16), TeadAlert(type: AlertType.error, title: _error!)],
      ],
      bottom: [
        if (_mode == _Mode.done) TeadButton(label: context.t('send'), icon: TeadIcons.send, onPressed: () => context.pop(_text)),
        TeadButton(
          label: context.t(_mode == _Mode.done ? 'record_again' : 'type_instead'),
          type: TeadButtonType.secondary,
          onPressed: () {
            if (_mode == _Mode.done) {
              setState(() {
                _mode = _Mode.idle;
                _text = '';
              });
            } else {
              context.pop();
            }
          },
        ),
      ],
    );
  }
}
