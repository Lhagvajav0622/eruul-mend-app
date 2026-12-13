import '../../ui.dart';

/// 3.9b Өөр хүнд цаг авах — Khuyagaa
/// Хадгалбал гэр бүлийн гишүүн болж нэмэгдэнэ, 3.9 руу буцна.
class OtherPersonScreen extends StatefulWidget {
  const OtherPersonScreen({super.key});

  @override
  State<OtherPersonScreen> createState() => _OtherPersonScreenState();
}

class _OtherPersonScreenState extends State<OtherPersonScreen> {
  final _name = TextEditingController();
  final _digits = TextEditingController();
  List<String> _letters = ['', ''];
  String _relation = 'child';
  bool _save = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _digits.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_name.text.trim().length < 2) {
      setState(() => _error = context.t('enter_your_full_name'));
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final reg = _letters.every((l) => l.isNotEmpty) && _digits.text.length == 8 ? '${_letters.join()}${_digits.text}' : null;
      final member = await AppScope.read(context).api.addFamilyMember(name: _name.text.trim(), relation: context.t(_relation), registerNo: reg);
      BookingDraft.instance.member = member;
      if (mounted) context.pop();
    } on ApiException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return TeadPage(
      title: context.t('for'),
      children: [
        PageHeading(title: context.t('patient_details'), subtitle: context.t('the_clinic_needs_a_registration_number')),
        TeadInput(label: context.t('full_name'), controller: _name, hint: context.t('enter_your_full_name'), helper: context.t('same_as_on_your_id_card'), error: _error),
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
        TeadCard(
          child: ToggleItem(
            title: context.t('save_as_family_member'),
            subtitle: context.t('no_need_to_fill_in_again'),
            value: _save,
            onChanged: (v) => setState(() => _save = v),
          ),
        ),
      ],
      bottom: [TeadButton(label: context.t('save_and_continue'), loading: _loading, onPressed: _submit)],
    );
  }
}
