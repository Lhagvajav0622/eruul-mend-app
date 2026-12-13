import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/api/api_client.dart';
import '../../core/i18n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/tead_button.dart';
import '../../widgets/tead_input.dart';
import '../../widgets/top_bar.dart';

/// OB.6 Утас баталгаажуулах + 0.2 Код. Бүрэн ажилладаг ЖИШЭЭ дэлгэц:
/// бусад дэлгэцээ хийхдээ энэ бүтцийг (state, API дуудлага, алдаа, loading) хуулж ашиглана.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.next = '/home'});

  /// Нэвтэрсний дараа очих хуудас
  final String next;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false;
  bool _loading = false;
  String? _error;
  String? _devCode;

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await action();
    } on ApiException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } catch (_) {
      setState(() => _error = context.t('check_your_connection_and_try_again'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _requestCode() => _run(() async {
        final res = await AppScope.read(context).api.requestOtp(_phone.text);
        setState(() {
          _codeSent = true;
          _devCode = res['devCode'] as String?;
        });
      });

  Future<void> _verify() => _run(() async {
        final app = AppScope.read(context);
        final res = await app.api.verifyOtp(_phone.text, _code.text);
        app.signIn(res.token);
        if (mounted) context.go(widget.next);
      });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: TopBar(title: context.t(_codeSent ? 'verify' : 'sign_in')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(TeadSize.spaceScreenX),
          children: [
            Text(context.t(_codeSent ? 'enter_your_code' : 'welcome'), style: TeadText.headingH2.copyWith(color: c.textPrimary)),
            const SizedBox(height: 8),
            Text(
              context.t(_codeSent ? 'we_sent_a_6_digit_code_to_976_8811_2233' : 'enter_your_phone_number_to_continue'),
              style: TeadText.bodyMedium.copyWith(color: c.textSecondary),
            ),
            const SizedBox(height: TeadSize.spaceSection),
            if (!_codeSent)
              TeadInput(
                label: context.t('phone_number'),
                controller: _phone,
                prefixText: '+976  ',
                hint: '8811 2233',
                keyboardType: TextInputType.phone,
                helper: context.t('we_ll_send_a_verification_code'),
                error: _error,
                autofocus: true,
              )
            else
              TeadInput(
                label: context.t('enter_code'),
                controller: _code,
                hint: '000000',
                keyboardType: TextInputType.number,
                maxLength: 6,
                helper: _devCode != null ? 'DEV: $_devCode' : null,
                error: _error,
                autofocus: true,
              ),
            const SizedBox(height: TeadSize.spaceSection),
            TeadButton(
              label: context.t(_codeSent ? 'verify' : 'get_code'),
              loading: _loading,
              onPressed: _codeSent ? _verify : _requestCode,
            ),
            if (_codeSent)
              TeadButton(
                label: context.t('change_number'),
                type: TeadButtonType.tertiary,
                onPressed: () => setState(() {
                  _codeSent = false;
                  _code.clear();
                  _error = null;
                }),
              ),
          ],
        ),
      ),
    );
  }
}
