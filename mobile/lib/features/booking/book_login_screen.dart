import '../../ui.dart';

/// 3.0 Нэвтрэх (цаг захиалахын өмнө) - Khuyagaa
/// Нэвтэрсний дараа `?next=` хаяг руу (ихэвчлэн /book/confirm).
class BookLoginScreen extends StatefulWidget {
  const BookLoginScreen({super.key});

  @override
  State<BookLoginScreen> createState() => _BookLoginScreenState();
}

class _BookLoginScreenState extends State<BookLoginScreen> {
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
    final next = GoRouterState.of(context).uri.queryParameters['next'] ?? '/book/confirm';
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AppScope.read(context).api.requestOtp(_phone.text);
      if (mounted) context.push('/verify?phone=${_phone.text}&next=${Uri.encodeComponent(next)}');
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
    final c = context.colors;
    Widget check(String key) => Padding(
          padding: const EdgeInsets.only(top: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(TeadIcons.check, size: 20, color: c.iconSuccess),
              const SizedBox(width: 10),
              Expanded(child: Text(context.t(key), style: TeadText.bodyMedium.copyWith(color: c.textPrimary))),
            ],
          ),
        );
    return TeadPage(
      title: context.t('sign_in'),
      children: [
        Align(alignment: Alignment.centerLeft, child: IconCircle(TeadIcons.calendarCheck, size: 64, iconSize: 30)),
        PageHeading(title: context.t('sign_in_to_book_a_visit'), subtitle: context.t('sign_in_with_your_phone_in_1_minute_no_p')),
        TeadCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.t('after_signing_in'), style: TeadText.labelMedium.copyWith(color: c.textSecondary)),
              check('book_a_doctor_and_pay'),
              check('track_cancel_or_reschedule_bookings'),
              check('get_reminders_before_visits'),
              check('book_for_your_family'),
            ],
          ),
        ),
        PhoneInput(
          label: context.t('phone_number'),
          controller: _phone,
          helper: context.t('we_ll_send_a_verification_code'),
          error: _error,
          onSubmitted: (_) => _getCode(),
        ),
      ],
      bottom: [
        TeadButton(label: context.t('get_code'), loading: _loading, onPressed: _getCode),
        EmergencyBanner(text: context.t('if_life_threatening_call_103'), onCall: call103),
      ],
    );
  }
}
