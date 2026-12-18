import '../../ui.dart';

/// 5.3b Гишүүн нэмэх - Dashka
/// Хадгалсны дараа шинэ гишүүнийг буцааж өгнө (5.3 дээр харагдана).
class AddMemberScreen extends StatefulWidget {
  const AddMemberScreen({super.key, this.member});

  /// Байгаа гишүүнийг засах бол
  final FamilyMember? member;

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
  bool _filled = false;

  static const _relations = ['child', 'parent', 'spouse', 'other'];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final m = widget.member;
    if (_filled || m == null) return;
    _filled = true;
    _name.text = m.name;
    // Харилцаа нь орчуулсан текстээр хадгалагддаг
    _relation = _relations.firstWhere((r) => context.t(r) == m.relation, orElse: () => 'other');
    final reg = m.registerNo ?? '';
    if (reg.length == 10) {
      _letters = [reg[0], reg[1]];
      _digits.text = reg.substring(2);
    }
  }

  Future<void> _delete() async {
    final m = widget.member!;
    final yes = await showTeadSheet<bool>(
      context,
      title: context.tr('remove_member_q', {'{name}': m.name}),
      children: [
        Text(context.t('remove_member_body'), style: TeadText.bodyMedium.copyWith(color: context.colors.textSecondary)),
        const SizedBox(height: 16),
        Builder(builder: (c) => TeadButton(label: c.t('remove'), type: TeadButtonType.destructive, onPressed: () => Navigator.pop(c, true))),
        const SizedBox(height: 8),
        Builder(builder: (c) => TeadButton(label: c.t('not_now'), type: TeadButtonType.secondary, onPressed: () => Navigator.pop(c, false))),
      ],
    );
    if (yes != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await AppScope.read(context).api.deleteFamilyMember(m.id);
      if (mounted) context.pop('deleted');
    } on ApiException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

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
      final api = AppScope.read(context).api;
      final rel = context.t(_relation);
      final m = widget.member == null
          ? await api.addFamilyMember(name: _name.text.trim(), relation: rel, registerNo: reg)
          : await api.updateFamilyMember(widget.member!.id, name: _name.text.trim(), relation: rel, registerNo: reg);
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
      title: context.t(widget.member == null ? 'add_member_2' : 'edit_member'),
      children: [
        if (widget.member == null) PageHeading(title: context.t('new_family_member'), subtitle: context.t('enter_the_member_s_name_and_registration')),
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
            for (final r in _relations)
              TeadTag(label: context.t(r), large: true, selected: _relation == r, onTap: () => setState(() => _relation = r)),
          ],
        ),
      ],
      bottom: [
        TeadButton(label: context.t('save_member'), loading: _saving, onPressed: _save),
        if (widget.member != null) TeadButton(label: context.t('remove_member'), type: TeadButtonType.tertiary, onPressed: _saving ? null : _delete),
      ],
    );
  }
}
