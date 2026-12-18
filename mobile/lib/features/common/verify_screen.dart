import 'dart:async';

import '../../ui.dart';

/// OB.6 / 0.2 / 2.3c / 2.3d / 2.11c / 3.7 Код оруулах + 6.4 Код буруу - base (Лхагважав).
/// Утасны дугаар руу ирсэн 6 оронтой кодыг шалгаад нэвтэрнэ, дараа нь [next] руу шилжинэ.
class VerifyScreen extends StatefulWidget {
  const VerifyScreen({super.key, required this.phone, this.next = '/home'});

  final String phone;
  final String next;

  @override
  State<VerifyScreen> createState() => _VerifyScreenState();
}

class _VerifyScreenState extends State<VerifyScreen> {
  final _code = TextEditingController();
  Timer? _timer;
  int _seconds = 42;
  bool _loading = false;
  String? _error;
  String? _devCode;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _devCode ??= AppScope.read(context).api.lastDevCode);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _seconds = 42);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_seconds <= 1) t.cancel();
      if (mounted) setState(() => _seconds--);
    });
  }

  String get _phoneLabel {
    final p = widget.phone;
    return p.length == 8 ? '${p.substring(0, 4)} ${p.substring(4)}' : p;
  }

  Future<void> _resend() async {
    try {
      final res = await AppScope.read(context).api.requestOtp(widget.phone);
      setState(() => _devCode = res['devCode'] as String?);
      _startTimer();
    } on ApiException catch (e) {
      setState(() => _error = e.message ?? e.code);
    }
  }

  Future<void> _verify() async {
    if (_code.text.length < 6) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final app = AppScope.read(context);
    try {
      final res = await app.api.verifyOtp(widget.phone, _code.text);
      app.signIn(res.token);
      app.setUserName(res.user.name);
      if (!mounted) return;
      // Шинэ хэрэглэгч: нэрээ нэг удаа асууна
      final named = (res.user.name ?? '').trim().isNotEmpty;
      context.go(named ? widget.next : '/name?next=${Uri.encodeComponent(widget.next)}');
    } on ApiException catch (e) {
      setState(() => _error = e.message ?? context.t('wrong_code_2_attempts_left'));
      _code.clear();
    } catch (_) {
      setState(() => _error = context.t('check_your_connection_and_try_again'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final sec = _seconds.toString().padLeft(2, '0');
    return TeadPage(
      gap: 24,
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      children: [
        PageHeading(
          title: context.t('enter_your_code'),
          subtitle: context.tr('we_sent_a_6_digit_code_to_976_8811_2233', {'8811 2233': _phoneLabel}),
        ),
        OtpInput(controller: _code, error: _error, onCompleted: (_) => _verify()),
        if (_devCode != null || demoMode)
          NoteRow(text: '${context.t('test_code')}: ${_devCode ?? '472910'}'),
        Row(
          children: [
            Expanded(
              child: _seconds > 0
                  ? Text(context.tr('resend_in_0_42', {'0:42': '0:$sec'}), style: TeadText.labelMedium.copyWith(color: c.textBrand))
                  : TextButton(
                      onPressed: _resend,
                      style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
                      child: Text(context.t('resend'), style: TeadText.labelMedium.copyWith(color: c.textBrand)),
                    ),
            ),
            TextButton(
              onPressed: () => context.pop(),
              child: Text(context.t('change_number'), style: TeadText.labelMedium.copyWith(color: c.textBrand)),
            ),
          ],
        ),
      ],
      bottom: [
        ListenableBuilder(
          listenable: _code,
          builder: (context, _) => TeadButton(
            label: context.t('verify'),
            loading: _loading,
            onPressed: _code.text.length == 6 ? _verify : null,
          ),
        ),
      ],
    );
  }
}
