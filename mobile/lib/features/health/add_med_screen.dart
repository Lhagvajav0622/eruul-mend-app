import '../../ui.dart';

/// 4.3 Эм нэмэх (4 алхам: 4.3 нэр · 4.3b тун · 4.3c дүрс · 4.3d шалгах) - Лхагважав
class AddMedScreen extends StatefulWidget {
  const AddMedScreen({super.key});

  @override
  State<AddMedScreen> createState() => _AddMedScreenState();
}

/// Эмийн өнгө (Figma: Pill colours). Эмийн өөрийн өнгө тул theme-ээс биш.
const _pillColours = {
  'white': Color(0xFFFFFFFF),
  'yellow': Color(0xFFFCE38A),
  'pink': Color(0xFFF6B5C8),
  'blue': Color(0xFFA9CCF5),
  'green': Color(0xFFB4E3B5),
  'grey': Color(0xFFC9CDD2),
};

class _AddMedScreenState extends State<AddMedScreen> {
  int _step = 0;
  final _name = TextEditingController();
  final _strength = TextEditingController();
  final _note = TextEditingController();
  String _form = 'CAPSULE';
  String _often = 'every_day';
  final _times = <TimeOfDay>[const TimeOfDay(hour: 8, minute: 0), const TimeOfDay(hour: 13, minute: 0)];
  String _duration = '5_days';
  String _shape = 'capsule';
  String _colour = 'yellow';
  bool _reminder = true;
  bool _saving = false;
  bool _scanning = false;
  /// null: уншаагүй, true: AI бөглөсөн, false: зургаас эм олдсонгүй
  bool? _scanned;
  String? _error;

  static const _forms = {'TABLET': 'tablet', 'CAPSULE': 'capsule', 'LIQUID': 'liquid', 'INJECTION': 'injection', 'DROPS': 'drops', 'OINTMENT': 'ointment'};

  @override
  void dispose() {
    _name.dispose();
    _strength.dispose();
    _note.dispose();
    super.dispose();
  }

  String _t(TimeOfDay t) => '${two(t.hour)}:${two(t.minute)}';

  bool get _canNext => switch (_step) {
        0 => _name.text.trim().length >= 2,
        1 => _often == 'as_needed' || _times.isNotEmpty,
        _ => true,
      };

  Future<void> _pickTime(int? i) async {
    final t = await showTimePicker(context: context, initialTime: i == null ? const TimeOfDay(hour: 20, minute: 0) : _times[i]);
    if (t == null) return;
    setState(() {
      if (i == null) {
        _times.add(t);
      } else {
        _times[i] = t;
      }
    });
  }

  /// Эмийн хайрцаг, шошгоны зураг дарж AI-аар нэр, тун, хэлбэрийг бөглүүлнэ
  Future<void> _scan() async {
    final img = await Device.pickImage();
    if (img == null || !mounted) return;
    setState(() {
      _scanning = true;
      _scanned = null;
      _error = null;
    });
    try {
      final r = await AppScope.read(context).api.scanMedication(img.base64, img.mimeType);
      final name = (r['name'] as String?)?.trim() ?? '';
      if (!mounted) return;
      setState(() {
        _scanned = name.isNotEmpty;
        if (name.isEmpty) return;
        _name.text = name;
        final strength = (r['strength'] as String?)?.trim() ?? '';
        if (strength.isNotEmpty) _strength.text = strength;
        final form = r['form'] as String?;
        if (form != null && _forms.containsKey(form)) {
          _form = form;
          _shape = switch (form) { 'TABLET' => 'round', 'LIQUID' || 'DROPS' || 'INJECTION' => 'liquid', _ => 'capsule' };
        }
        final n = (r['timesPerDay'] as num?)?.toInt() ?? 0;
        if (n > 0) {
          const slots = [8, 13, 20, 22, 6, 10, 16, 18];
          final hours = slots.take(n.clamp(1, slots.length)).toList()..sort();
          _times
            ..clear()
            ..addAll(hours.map((h) => TimeOfDay(hour: h, minute: 0)));
        }
      });
    } on ApiException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } catch (_) {
      setState(() => _error = context.t('check_your_connection_and_try_again'));
    } finally {
      if (mounted) setState(() => _scanning = false);
    }
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    final days = switch (_duration) { '5_days' => 5, '7_days' => 7, _ => 0 };
    try {
      await AppScope.read(context).api.addMedication({
        'name': _name.text.trim(),
        'form': _form,
        if (_strength.text.trim().isNotEmpty) 'strength': _strength.text.trim(),
        'times': _often == 'as_needed' ? <String>[] : _times.map(_t).toList(),
        'asNeeded': _often == 'as_needed',
        if (days > 0) 'endDate': DateTime.now().add(Duration(days: days)).toUtc().toIso8601String(),
        'shape': _shape,
        'color': _colour,
        if (_note.text.trim().isNotEmpty) 'note': _note.text.trim(),
        'reminder': _reminder,
      });
      if (mounted) context.pushReplacement('/health/meds/all');
    } on ApiException catch (e) {
      setState(() => _error = e.message ?? e.code);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _tags(List<String> keys, String selected, ValueChanged<String> onTap) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [for (final k in keys) TeadTag(label: context.t(k), large: true, selected: selected == k, onTap: () => onTap(k))],
      );

  Widget _label(String key) => Text(context.t(key), style: TeadText.labelMedium.copyWith(color: context.colors.textPrimary));

  Widget _heading(String key) =>
      Semantics(header: true, child: Text(context.t(key), style: TeadText.headingH3.copyWith(color: context.colors.textPrimary)));

  /// Сонгосон дүрс, өнгөөр эмийн зураг
  Widget _pill(String shape, Color colour, {double scale = 1}) {
    final c = context.colors;
    final (w, h, r) = switch (shape) {
      'round' => (40.0, 40.0, 20.0),
      'oval' => (56.0, 36.0, 18.0),
      'liquid' => (32.0, 44.0, 8.0),
      _ => (96.0, 44.0, 22.0),
    };
    return Container(
      width: w * scale,
      height: h * scale,
      decoration: BoxDecoration(color: colour, borderRadius: BorderRadius.circular(r * scale), border: Border.all(color: c.borderDefault)),
    );
  }

  List<Widget> _content() {
    final c = context.colors;
    switch (_step) {
      case 0:
        return [
          _heading('which_medication'),
          if (Device.canPickImage) ...[
            TeadButton(
              label: context.t(_scanning ? 'reading_photo' : 'fill_from_photo'),
              icon: TeadIcons.camera,
              type: TeadButtonType.secondary,
              loading: _scanning,
              onPressed: _scanning ? null : _scan,
            ),
            if (_scanned == true) TeadAlert(type: AlertType.info, title: context.t('ai_filled_check')),
            if (_scanned == false) TeadAlert(type: AlertType.warning, title: context.t('no_med_in_photo')),
            if (_error != null && _step == 0) TeadAlert(type: AlertType.error, title: _error!),
          ],
          TeadInput(label: context.t('medication_name'), controller: _name, helper: context.t('type_the_name_from_the_label'), onChanged: (_) => setState(() {})),
          _label('form'),
          _tags(_forms.values.toList(), _forms[_form]!, (k) => setState(() => _form = _forms.entries.firstWhere((e) => e.value == k).key)),
        ];
      case 1:
        return [
          _heading('dose_schedule'),
          TeadInput(label: context.t('strength'), controller: _strength, hint: context.t('250_mg'), helper: context.t('dose_from_the_label')),
          _label('how_often'),
          _tags(const ['every_day', 'specific_days', 'as_needed'], _often, (k) => setState(() => _often = k)),
          if (_often != 'as_needed') ...[
            _label('times'),
            for (var i = 0; i < _times.length; i++)
              TeadSelect(label: '${i + 1}', value: '${_t(_times[i])} · ${_strength.text.isEmpty ? context.t(_forms[_form]!) : _strength.text}', onTap: () => _pickTime(i)),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _pickTime(null),
                icon: Icon(TeadIcons.plus, color: c.textBrand),
                label: Text(context.t('add_time'), style: TeadText.labelMedium.copyWith(color: c.textBrand)),
              ),
            ),
          ],
          _label('duration'),
          _tags(const ['5_days', '7_days', 'ongoing'], _duration, (k) => setState(() => _duration = k)),
        ];
      case 2:
        return [
          _heading('how_your_pill_looks'),
          Text(context.t('helps_you_tell_pills_apart_with_low_visi'), style: TeadText.bodyMedium.copyWith(color: c.textSecondary)),
          Container(
            height: 120,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(TeadSize.radiusLg)),
            child: _pill(_shape, _pillColours[_colour]!),
          ),
          _label('shape'),
          Row(
            children: [
              for (final s in const ['round', 'capsule', 'oval', 'liquid']) ...[
                Semantics(
                  button: true,
                  selected: _shape == s,
                  label: s,
                  child: InkWell(
                    onTap: () => setState(() => _shape = s),
                    borderRadius: BorderRadius.circular(TeadSize.radiusSm),
                    child: Container(
                      width: 56,
                      height: 56,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _shape == s ? c.bgBrandSubtle : c.bgSubtle,
                        borderRadius: BorderRadius.circular(TeadSize.radiusSm),
                        border: Border.all(color: _shape == s ? c.borderBrand : Colors.transparent, width: 2),
                      ),
                      child: s == 'liquid' ? Icon(TeadIcons.droplet, color: c.iconSecondary) : _pill(s, c.bgMuted, scale: 0.45),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
            ],
          ),
          _label('colour'),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final e in _pillColours.entries)
                Semantics(
                  button: true,
                  selected: _colour == e.key,
                  label: e.key,
                  child: GestureDetector(
                    onTap: () => setState(() => _colour = e.key),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: e.value,
                        shape: BoxShape.circle,
                        border: Border.all(color: _colour == e.key ? c.borderBrand : c.borderDefault, width: _colour == e.key ? 3 : 1),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ];
      default:
        return [
          _heading('review_save'),
          SummaryCard(rows: [
            (context.t('meds'), '${_name.text} · ${context.t(_forms[_form]!)}', null),
            (context.t('strength'), _strength.text.isEmpty ? '—' : _strength.text, null),
            (context.t('schedule'), _often == 'as_needed' ? context.t('as_needed') : '${context.t(_often)} ${_times.map(_t).join(', ')}', null),
            (context.t('duration'), context.t(_duration), null),
          ]),
          ToggleItem(
            title: context.t('get_reminders'),
            subtitle: context.t('notification_voice_reminder'),
            value: _reminder,
            onChanged: (v) => setState(() => _reminder = v),
          ),
          TeadInput(
            label: context.t('note_optional'),
            controller: _note,
            hint: context.t('take_after_meals'),
            helper: context.t('you_can_add_your_doctor_s_instructions'),
          ),
          if (_error != null) TeadAlert(type: AlertType.error, title: _error!),
        ];
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: TeadPage(
        title: context.t('add_medication'),
        children: [
          TeadStepper(steps: [context.t('name'), context.t('dose'), context.t('shape'), context.t('review')], current: _step + 1),
          ..._content(),
        ],
        bottom: [
          TeadButton(
            label: context.t(_step == 3 ? 'save' : 'continue'),
            loading: _saving,
            onPressed: !_canNext ? null : (_step == 3 ? _save : () => setState(() => _step++)),
          ),
        ],
      ),
    );
  }
}
