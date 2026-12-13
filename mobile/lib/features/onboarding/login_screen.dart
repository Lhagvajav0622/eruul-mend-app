import '../../ui.dart';

/// Нэвтрэх (утасны дугаар) — base (Лхагважав). OB.5b sheet-ийн загвараар бүтэн дэлгэц.
/// Код авсны дараа /verify руу шилжинэ. Нэвтрэх шаардлагатай хуудас руу орох үед автоматаар нээгдэнэ.
///
/// Бусад дэлгэцийн ЖИШЭЭ: state, API дуудлага, алдаа, loading-ийг ингэж бичнэ.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, this.next = '/home'});

  /// Нэвтэрсний дараа очих хуудас
  final String next;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _getCode() async {
    if (_phone.text.length != 8) {
      setState(() => _error = context.t('enter_your_phone_number_to_continue'));
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AppScope.read(context).api.requestOtp(_phone.text);
      if (mounted) context.push('/verify?phone=${_phone.text}&next=${Uri.encodeComponent(widget.next)}');
    } on ApiException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } catch (_) {
      setState(() => _error = context.t('check_your_connection_and_try_again'));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TeadPage(
      title: context.t('sign_in'),
      children: [
        PageHeading(title: context.t('welcome'), subtitle: context.t('enter_your_phone_number_to_continue')),
        PhoneInput(
          label: context.t('phone_number'),
          controller: _phone,
          helper: context.t('we_ll_send_a_verification_code'),
          error: _error,
          autofocus: true,
          onSubmitted: (_) => _getCode(),
        ),
        NoteRow(text: context.t('by_continuing_you_agree_to_the_terms_of_')),
      ],
      bottom: [
        TeadButton(label: context.t('get_code'), loading: _loading, onPressed: _getCode),
        EmergencyBanner(text: context.t('if_life_threatening_call_103'), onCall: call103),
      ],
    );
  }
}
