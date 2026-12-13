import '../../ui.dart';

/// 3.8 Анх удаа · мэдээлэл + 3.8b Регистр үсэг сонгох — Khuyagaa
/// Анх удаа цаг авч буй хүний нэр, регистрийг хадгалаад 3.9 руу.
class DetailsScreen extends StatefulWidget {
  const DetailsScreen({super.key});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  final _name = TextEditingController();
  final _digits = TextEditingController();
  List<String> _letters = ['', ''];
  bool _agree = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _digits.dispose();
    super.dispose();
  }

  bool get _valid => _name.text.trim().length >= 2 && _letters.every((l) => l.isNotEmpty) && _digits.text.length == 8 && _agree;

  Future<void> _pickLetters() async {
    final res = await pickRegisterLetters(
      context,
      title: context.t('first_2_letters_of_registration_no'),
      labels: [context.t('1st_letter'), context.t('second_letter')],
      hint: context.t('picking_a_letter_moves_to_the_next_box_a'),
      doneLabel: context.t('done'),
      current: _letters,
    );
    if (res != null) setState(() => _letters = res);
  }

  Future<void> _save() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AppScope.read(context).api.updateMe({'name': _name.text.trim(), 'registerNo': '${_letters.join()}${_digits.text}'});
      if (mounted) context.pushReplacement('/book/confirm');
    } on ApiException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TeadPage(
      title: context.t('your_details'),
      children: [
        PageHeading(title: context.t('welcome'), subtitle: context.t('this_is_your_first_booking_enter_the_det')),
        TeadInput(
          label: context.t('full_name'),
          controller: _name,
          hint: context.t('enter_your_full_name'),
          helper: context.t('same_as_on_your_id_card'),
          onChanged: (_) => setState(() {}),
        ),
        RegisterInput(
          label: context.t('registration_number'),
          letters: _letters,
          digits: _digits,
          onPickLetter: (_) => _pickLetters(),
          helper: context.t('tap_to_pick_the_first_2_letters_then_8_d'),
          error: _error,
        ),
        NoteRow(text: context.t('birth_date_and_sex_are_filled_in_from_yo')),
        TeadCard(
          onTap: () => setState(() => _agree = !_agree),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(value: _agree, onChanged: (v) => setState(() => _agree = v ?? false), activeColor: c.bgBrand),
              const SizedBox(width: 4),
              Expanded(child: Text(context.t('i_agree_to_the_terms_of_service_and_priv'), style: TeadText.bodySmall.copyWith(color: c.textSecondary))),
            ],
          ),
        ),
      ],
      bottom: [
        ListenableBuilder(
          listenable: _digits,
          builder: (context, _) => TeadButton(label: context.t('continue'), loading: _loading, onPressed: _valid ? _save : null),
        ),
      ],
    );
  }
}
