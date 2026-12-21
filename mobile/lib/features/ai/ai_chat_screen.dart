import '../../ui.dart';

/// 2.3 Шинж тэмдэг (AI чат) + 2.3b Нэвтэрч үргэлжлүүлэх - Namjilmaa
/// Хэрэглэгч шинж тэмдгээ чөлөөтэй бичнэ, AI 1-3 тодруулах асуулт асууна.
/// Хангалттай болмогц үлдсэн асуултыг 2.4 дэлгэц дээр товчоор, эсвэл шууд дүн рүү.
class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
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
    Speech.stop();
    _input.dispose();
    _scroll.dispose();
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
    if (text.isEmpty || _s.id == null || _loading) return;
    _input.clear();
    setState(() {
      _messages.add((text, true));
      _loading = true;
      _error = null;
    });
    final history = [
      for (final (t, mine) in _messages) {'role': mine ? 'user' : 'assistant', 'content': t},
    ];
    try {
      final app = AppScope.read(context);
      // Хариу ирээгүй (сүлжээ тасалдсан, сервер удсан) бол нэг удаа чимээгүй дахин илгээнэ
      Map<String, dynamic> res;
      try {
        res = await app.api.chatTriage(_s.id!, history, guestToken: _s.guestToken);
      } on ApiException {
        rethrow;
      } catch (_) {
        await Future<void>.delayed(const Duration(milliseconds: 1200));
        res = await app.api.chatTriage(_s.id!, history, guestToken: _s.guestToken);
      }
      if (!mounted) return;
      _s.answers.putIfAbsent('symptom', () => history.first['content']!);
      final reply = res['reply'] as String?;
      if (reply != null && reply.isNotEmpty) setState(() => _messages.add((reply, false)));
      if (res['progress'] != null) _s.progress = TriageProgress.fromJson(res['progress'] as Map<String, dynamic>);

      if (res['result'] != null) {
        _s.result = TriageResult.fromJson(res['result'] as Map<String, dynamic>);
        await Future<void>.delayed(const Duration(milliseconds: 900));
        if (mounted) context.pushReplacement('/ai/result');
        return;
      }
      if (res['question'] != null) {
        _s.question = TriageQuestion.fromJson(res['question'] as Map<String, dynamic>);
        // Хариуг уншиж амжих хугацаа өгөөд дараагийн алхам руу
        await Future<void>.delayed(Duration(milliseconds: reply == null ? 0 : 1200));
        if (!mounted) return;
        // 2.3b: зочин удаан ярилцвал нэвтрэхийг санал болгоно
        if (!app.isSignedIn && _messages.length >= 5) await _askSignIn();
        if (mounted) context.push('/ai/question');
      }
    } on ApiException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } catch (_) {
      // Илгээгдээгүй бичвэрийг талбарт буцааж тавина: дахин бичих шаардлагагүй, давхардахгүй
      if (mounted) {
        setState(() {
          if (_messages.isNotEmpty && _messages.last.$2 && _messages.last.$1 == text) _messages.removeLast();
          _input.text = text;
          _error = context.t('no_reply_try_again');
        });
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  /// Сүүлийн AI мессежийг (эсвэл мэндчилгээг) чангаар уншина
  Future<void> _listen() async {
    if (_playing) {
      Speech.stop();
      setState(() => _playing = false);
      return;
    }
    if (!Speech.canSpeak) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.t('voice_not_supported'))));
      return;
    }
    final lastAi = _messages.lastWhere((m) => !m.$2, orElse: () => (context.t('hello_i_ll_listen_to_your_symptoms_and_g'), false)).$1;
    setState(() => _playing = true);
    await Speech.speak(lastAi, AppScope.read(context).locale.languageCode);
    if (mounted) setState(() => _playing = false);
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

  /// Шинэ мессеж ирэхэд доош нь гулсуулна
  @override
  void setState(VoidCallback fn) {
    super.setState(fn);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: TopBar(title: context.t('check_symptoms')),
      body: SafeArea(
        child: ListView(
          controller: _scroll,
          padding: const EdgeInsets.all(16),
          children: [
            AiMessage(text: context.t('hello_i_ll_listen_to_your_symptoms_and_g'), time: TimeOfDay.now().format(context)),
            const SizedBox(height: 16),
            ListenButton(
              label: context.t('listen'),
              playing: _playing,
              onTap: _listen,
            ),
            for (var i = 0; i < _messages.length; i++) ...[
              const SizedBox(height: 16),
              Appear(key: ValueKey(i), child: AiMessage(text: _messages[i].$1, fromUser: _messages[i].$2)),
            ],
            if (_loading && _s.id != null) ...[const SizedBox(height: 16), Appear(child: AiMessage(typingLabel: context.t('ai_is_typing')))],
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
            onMic: () async {
              final text = await context.push<String>('/ai/voice');
              if (text != null && text.trim().isNotEmpty && mounted) {
                _input.text = text.trim();
                _send();
              }
            },
          ),
        ),
      ),
    );
  }
}