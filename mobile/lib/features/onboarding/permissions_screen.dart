import '../../ui.dart';

/// OB.5 Зөвшөөрөл + OB.5b Бүртгэл (sheet) - Namjilmaa
/// "Зөвшөөрөх" эсвэл "Дараа" дарахад утасны дугаар асуух sheet гарна.
class PermissionsScreen extends StatelessWidget {
  const PermissionsScreen({super.key});

  void _skip(BuildContext context) {
    AppScope.read(context).finishOnboarding();
    context.go('/home');
  }

  Future<void> _openSignUp(BuildContext context) => showTeadSheet<void>(
        context,
        title: context.t('you_re_all_set'),
        children: const [_SignUpForm()],
      );

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget bigIcon(IconData icon) => Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(color: c.bgSurface, shape: BoxShape.circle),
          child: Icon(icon, size: 36, color: c.iconBrand),
        );
    return TeadPage(
      title: '',
      header: ProgressHeader(value: 1, skipLabel: context.t('skip'), onSkip: () => _skip(context)),
      gap: 20,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        ExcludeSemantics(
          child: Container(
            height: 200,
            decoration: BoxDecoration(color: c.bgBrandSubtle, borderRadius: BorderRadius.circular(24)),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [bigIcon(TeadIcons.mapPin), const SizedBox(width: 24), bigIcon(TeadIcons.bell)],
            ),
          ),
        ),
        Semantics(header: true, child: Text(context.t('we_need_two_permissions'), style: TeadText.headingH2.copyWith(color: c.textPrimary))),
        FeatureRow(icon: TeadIcons.mapPin, title: context.t('location'), subtitle: context.t('send_your_address_to_103_automatically')),
        FeatureRow(icon: TeadIcons.bell, title: context.t('notifications'), subtitle: context.t('get_visit_and_medication_reminders')),
        NoteRow(icon: TeadIcons.shieldCheck, text: context.t('we_never_share_your_data')),
      ],
      bottom: [
        // Утасны байршил, мэдэгдлийн зөвшөөрлийг хөтчөөр асууна (iPhone: Safari-ийн цонх гарна)
        TeadButton(
          label: context.t('allow'),
          onPressed: () async {
            await Device.location();
            await Device.requestNotifications();
            if (context.mounted) _openSignUp(context);
          },
        ),
        TeadButton(label: context.t('later'), type: TeadButtonType.tertiary, onPressed: () => _openSignUp(context)),
      ],
    );
  }
}

/// OB.5b: утасны дугаар -> код авах
class _SignUpForm extends StatefulWidget {
  const _SignUpForm();

  @override
  State<_SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<_SignUpForm> {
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
    final app = AppScope.read(context);
    final router = GoRouter.of(context);
    try {
      await app.api.requestOtp(_phone.text);
      app.finishOnboarding();
      if (!mounted) return;
      Navigator.pop(context);
      router.go('/coach');
      router.push('/verify?phone=${_phone.text}&next=/coach');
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.t('enter_your_phone_number_to_continue'), style: TeadText.bodyMedium.copyWith(color: c.textSecondary)),
        const SizedBox(height: 16),
        PhoneInput(label: context.t('phone_number'), controller: _phone, error: _error, autofocus: true, onSubmitted: (_) => _getCode()),
        const SizedBox(height: 16),
        NoteRow(text: context.t('if_the_number_is_registered_you_ll_be_si')),
        const SizedBox(height: 16),
        TeadButton(label: context.t('get_code'), loading: _loading, onPressed: _getCode),
        const SizedBox(height: 10),
        TeadButton(
          label: context.t('later'),
          type: TeadButtonType.tertiary,
          onPressed: () {
            AppScope.read(context).finishOnboarding();
            Navigator.pop(context);
            context.go('/coach');
          },
        ),
      ],
    );
  }
}