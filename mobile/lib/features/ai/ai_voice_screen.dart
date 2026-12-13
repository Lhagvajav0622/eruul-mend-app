import '../../ui.dart';

/// 2.12 AI · дуут горим — Namjilmaa
/// Микрофон товч. Жинхэнэ яриа таних (speech_to_text) package-ийг дараа нэмнэ;
/// одоохондоо дарахад «Сонсож байна…» төлөвт орно.
class AiVoiceScreen extends StatefulWidget {
  const AiVoiceScreen({super.key});

  @override
  State<AiVoiceScreen> createState() => _AiVoiceScreenState();
}

class _AiVoiceScreenState extends State<AiVoiceScreen> with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200));
  bool _listening = false;

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  void _toggle() {
    setState(() => _listening = !_listening);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_listening && !reduceMotion) {
      _pulse.repeat(reverse: true);
    } else {
      _pulse.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = TriageSession.instance.progress;
    return TeadPage(
      title: context.t('voice_mode'),
      center: true,
      children: [
        if (p != null)
          AiQuestionProgress(
            label: context.tr('question_3_7', {'3/7': '${p.current}/${p.total}'}),
            hint: context.tr('4_questions_to_result', {'4': '${p.remaining}'}),
            current: p.current,
            total: p.total,
          ),
        const SizedBox(height: 40),
        Center(
          child: Semantics(
            button: true,
            label: context.t(_listening ? 'listening' : 'tap_the_mic_and_describe_your_symptoms'),
            child: GestureDetector(
              onTap: _toggle,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (context, child) => Container(
                  width: 160 + 24 * _pulse.value,
                  height: 160 + 24 * _pulse.value,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: c.bgBrandSubtle, shape: BoxShape.circle),
                  child: child,
                ),
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(color: _listening ? c.bgError : c.bgBrand, shape: BoxShape.circle),
                  child: Icon(_listening ? Icons.stop : TeadIcons.mic, size: 56, color: c.iconOnBrand),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          context.t(_listening ? 'listening' : 'tap_the_mic_and_describe_your_symptoms'),
          textAlign: TextAlign.center,
          style: TeadText.headingH4.copyWith(color: c.textPrimary),
        ),
      ],
      bottom: [
        TeadButton(label: context.t('type_instead'), type: TeadButtonType.secondary, onPressed: () => context.pushReplacement('/ai/chat')),
      ],
    );
  }
}
