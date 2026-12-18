import '../../ui.dart';

/// 5.2 Хувийн мэдээлэл - Dashka
class PersonalScreen extends StatefulWidget {
  const PersonalScreen({super.key});

  @override
  State<PersonalScreen> createState() => _PersonalScreenState();
}

class _PersonalScreenState extends State<PersonalScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _digits = TextEditingController();
  List<String> _letters = ['', ''];
  String? _sex;
  String? _blood;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  static const _bloodTypes = ['O+', 'O-', 'A+', 'A-', 'B+', 'B-', 'AB+', 'AB-'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _digits]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final u = await AppScope.read(context).api.me();
      _name.text = u.name ?? '';
      _phone.text = u.phone.replaceFirst(RegExp(r'^\+?976'), '');
      _email.text = u.email ?? '';
      final reg = u.registerNo ?? '';
      if (reg.length == 10) {
        _letters = [reg[0], reg[1]];
        _digits.text = reg.substring(2);
      }
      _sex = u.sex;
      _blood = _bloodTypes.contains(u.bloodType) ? u.bloodType : null;
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _pickBlood() async {
    final v = await showTeadSheet<String>(
      context,
      title: context.t('blood_type'),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [for (final b in _bloodTypes) TeadTag(label: b, large: true, selected: _blood == b, onTap: () => Navigator.pop(context, b))],
        ),
      ],
    );
    if (v != null) setState(() => _blood = v);
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final app = AppScope.read(context);
      final saved = await app.api.updateMe({
        if (_name.text.trim().length >= 2) 'name': _name.text.trim(),
        'email': _email.text.trim(),
        if (_letters.every((l) => l.isNotEmpty) && _digits.text.length == 8) 'registerNo': '${_letters.join()}${_digits.text}',
        if (_sex != null) 'sex': _sex,
        if (_blood != null) 'bloodType': _blood,
      });
      app.setUserName(saved.name);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(context.t('changes_saved'))),
            ],
          ),
        ),
      );
      context.pop(true);
    } on ApiException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    if (_loading) return TeadPage(title: context.t('personal_info'), children: const [Center(child: CircularProgressIndicator())]);
    return TeadPage(
      title: context.t('personal_info'),
      padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
      children: [
        TeadInput(label: context.t('full_name'), controller: _name, helper: context.t('same_as_on_your_id_card')),
        PhoneInput(label: context.t('phone_number'), controller: _phone),
        TeadInput(label: context.t('email_optional'), controller: _email, keyboardType: TextInputType.emailAddress, hint: 'name@example.com', helper: context.t('optional')),
        RegisterInput(
          label: context.t('registration_number'),
          letters: _letters,
          digits: _digits,
          helper: context.t('tap_to_pick_the_first_2_letters_then_8_d'),
          onPickLetter: (_) async {
            final res = await pickRegisterLetters(
              context,
              title: context.t('first_2_letters_of_registration_no'),
              labels: [context.t('1st_letter'), context.t('second_letter')],
              hint: context.t('picking_a_letter_moves_to_the_next_box_a'),
              doneLabel: context.t('done'),
              current: _letters,
            );
            if (res != null) setState(() => _letters = res);
          },
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.t('sex'), style: TeadText.labelMedium.copyWith(color: c.textPrimary)),
            const SizedBox(height: 8),
            Row(
              children: [
                TeadTag(label: context.t('female'), large: true, selected: _sex == 'female', onTap: () => setState(() => _sex = 'female')),
                const SizedBox(width: 8),
                TeadTag(label: context.t('male'), large: true, selected: _sex == 'male', onTap: () => setState(() => _sex = 'male')),
              ],
            ),
          ],
        ),
        TeadSelect(label: context.t('blood_type'), value: _blood, placeholder: context.t('select'), onTap: _pickBlood),
        if (_error != null) TeadAlert(type: AlertType.error, title: _error!),
      ],
      bottom: [TeadButton(label: context.t('save_changes'), loading: _saving, onPressed: _save)],
    );
  }
}
