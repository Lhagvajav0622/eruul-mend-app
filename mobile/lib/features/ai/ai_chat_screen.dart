import '../../ui.dart';

/// 2.3 Шинж тэмдэг (AI чат) + 2.3b Нэвтэрч үргэлжлүүлэх - Namjilmaa
/// Эхний асуулт (шинж тэмдгээ бичих) чатаар, дараагийнх нь 2.4 дэлгэц дээр.
class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _input = TextEditingController();
  final _messages = <(String, bool)>[]; // (текст, хэрэглэгчийнх эсэх)
  bool _loading = true;
  bool _playing = false;
  String? _error;

  TriageSession get _s => TriageSession.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    try {
      final res = await AppScope.read(context).api.startTriage();
      _s
        ..reset()
        ..id = res['id'] as String
        ..guestToken = res['guestToken'] as String?
        ..question = TriageQuestion.fromJson(res['question'] as Map<String, dynamic>)
        ..progress = TriageProgress.fromJson(res['progress'] as Map<String, dynamic>);
    } on ApiException catch (e) {
      _error = e.message ?? e.code;
    } catch (_) {
      if (mounted) _error = context.t('check_your_connection_and_try_again');
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    final q = _s.question;
    if (text.isEmpty || q == null || _s.id == null) return;
    _input.clear();
    setState(() {
      _messages.add((text, true));
      _loading = true;
    });
    try {
      final res = await AppScope.read(context).api.answerTriage(_s.id!, q.id, text, guestToken: _s.guestToken);
      _s.answers[q.id] = text;
      _s.progress = TriageProgress.fromJson(res['progress'] as Map<String, dynamic>);
      if (!mounted) return;
      if (res['result'] != null) {
        _s.result = TriageResult.fromJson(res['result'] as Map<String, dynamic>);
        context.pushReplacement('/ai/result');
        return;
      }
      _s.question = TriageQuestion.fromJson(res['question'] as Map<String, dynamic>);
      // 2.3b: зочин удаан ярилцвал нэвтрэхийг санал болгоно
      if (!AppScope.read(context).isSignedIn && _messages.length >= 3) await _askSignIn();
      if (mounted) context.push('/ai/question');
    } on ApiException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _askSignIn() => showTeadSheet<void>(
        context,
        title: context.t('sign_in_to_continue'),
        children: [
          Text(context.t('the_conversation_is_getting_long_so_plea').replaceAll('\n', ''),
              style: TeadText.bodyMedium.copyWith(color: context.colors.textSecondary)),
          TeadButton(label: context.t('sign_in_with_phone'), onPressed: () => context.push('/login?next=/ai/question')),
          TeadButton(label: context.t('not_now'), type: TeadButtonType.tertiary, onPressed: () => Navigator.pop(context)),
          EmergencyBanner(text: context.t('if_life_threatening_call_103'), onCall: call103),
          NoteRow(text: context.t('by_continuing_you_agree_to_the_terms_of_')),
        ],
      );

  @override
  Widget build(BuildContext context) {
    final p = _s.progress;
    final lang = AppScope.of(context).locale.languageCode;
    final first = _s.question?.text[lang] ?? '';
    return Scaffold(
      appBar: TopBar(title: context.t('check_symptoms')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            if (p != null)
              AiQuestionProgress(
                label: context.tr('question_3_7', {'3/7': '${p.current}/${p.total}'}),
                hint: context.tr('4_questions_to_result', {'4': '${p.remaining}'}),
                current: p.current,
                total: p.total,
              ),
            const SizedBox(height: 16),
            AiMessage(text: context.t('hello_i_ll_listen_to_your_symptoms_and_g'), time: TimeOfDay.now().format(context)),
            const SizedBox(height: 16),
            ListenButton(
              label: context.t('listen'),
              playing: _playing,
              // Дуугаар уншуулах (TTS)-д flutter_tts package хэрэгтэй - дараа нэмнэ.
              onTap: () => setState(() => _playing = !_playing),
            ),
            for (final (text, mine) in _messages) ...[const SizedBox(height: 16), AiMessage(text: text, fromUser: mine)],
            if (_messages.isNotEmpty && first.isNotEmpty && !_loading) ...[const SizedBox(height: 16), AiMessage(text: first)],
            if (_loading) ...[const SizedBox(height: 16), AiMessage(typingLabel: context.t('ai_is_typing'))],
            if (_error != null) ...[const SizedBox(height: 16), TeadAlert(type: AlertType.error, title: _error!)],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: ChatInput(
            controller: _input,
            hint: context.t('describe_your_symptoms'),
            onSend: _send,
            onMic: () => context.push('/ai/voice'),
          ),
        ),
      ),
    );
  }
}
