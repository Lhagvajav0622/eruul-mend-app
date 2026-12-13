import '../../ui.dart';

/// 5.3b Гишүүн нэмэх — Dashka
/// Хадгалсны дараа шинэ гишүүнийг буцааж өгнө (5.3 дээр харагдана).
class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key});

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final _name = TextEditingController();
  final _digits = TextEditingController();
  List<String> _letters = ['', ''];
  String _relation = 'child';
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _digits.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_name.text.trim().length < 2) {
      setState(() => _error = context.t('enter_your_full_name'));
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final reg = _letters.every((l) => l.isNotEmpty) && _digits.text.length == 8 ? '${_letters.join()}${_digits.text}' : null;
      final m = await AppScope.read(context).api.addFamilyMember(name: _name.text.trim(), relation: context.t(_relation), registerNo: reg);
      if (mounted) context.pop(m);
    } on ApiException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TeadPage(
      title: context.t('add_member_2'),
      children: [
        PageHeading(title: context.t('new_family_member'), subtitle: context.t('enter_the_member_s_name_and_registration')),
        TeadInput(label: context.t('full_name'), controller: _name, helper: context.t('same_as_on_your_id_card'), error: _error),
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
        SectionHeader(title: context.t('relationship_to_you')),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final r in const ['child', 'parent', 'spouse', 'other'])
              TeadTag(label: context.t(r), large: true, selected: _relation == r, onTap: () => setState(() => _relation = r)),
          ],
        ),
      ],
      bottom: [TeadButton(label: context.t('save_member'), loading: _saving, onPressed: _save)],
    );
  }
}
