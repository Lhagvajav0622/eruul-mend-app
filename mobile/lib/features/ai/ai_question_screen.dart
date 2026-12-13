import '../../ui.dart';

/// 2.4 Нэмэлт асуулт — Namjilmaa
/// Асуултын төрлөөр харуулна: single (badge), multi (карт), scale (0–10), text (талбар).
/// Хариулахад дараагийн асуулт энэ дэлгэц дээр солигдоно; дүн гарвал 2.5–2.9.
class AiQuestionScreen extends StatefulWidget {
  const AiQuestionScreen({super.key});

  @override
  State<AiQuestionScreen> createState() => _AiQuestionScreenState();
}

class _AiQuestionScreenState extends State<AiQuestionScreen> {
  final _text = TextEditingController();
  Object? _value;
  final _multi = <String>{};
  bool _loading = false;
  String? _error;

  TriageSession get _s => TriageSession.instance;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  bool get _ready => switch (_s.question?.type) {
        'multi' => _multi.isNotEmpty,
        'text' => _text.text.trim().isNotEmpty,
        _ => _value != null,
      };

  Future<void> _next() async {
    final q = _s.question!;
    final Object value = switch (q.type) {
      'multi' => _multi.toList(),
      'text' => _text.text.trim(),
      _ => _value!,
    };
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = await AppScope.read(context).api.answerTriage(_s.id!, q.id, value, guestToken: _s.guestToken);
      _s.answers[q.id] = value;
      _s.progress = TriageProgress.fromJson(res['progress'] as Map<String, dynamic>);
      if (!mounted) return;
      if (res['result'] != null) {
        _s.result = TriageResult.fromJson(res['result'] as Map<String, dynamic>);
        context.pushReplacement('/ai/result');
        return;
      }
      setState(() {
        _s.question = TriageQuestion.fromJson(res['question'] as Map<String, dynamic>);
        _value = null;
        _multi.clear();
        _text.clear();
      });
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
    final q = _s.question;
    final p = _s.progress;
    final lang = AppScope.of(context).locale.languageCode;
    if (q == null) {
      // Шууд энэ хаягаар орсон бол эхнээс нь эхлүүлнэ
      return TeadPage(
        title: context.t('check_symptoms'),
        children: [TeadButton(label: context.t('start_assessment'), onPressed: () => context.go('/ai/chat'))],
      );
    }
    String label(Map<String, dynamic> o) => (o[lang] ?? o['mn']) as String;

    return TeadPage(
      title: context.t('check_symptoms'),
      children: [
        if (p != null)
          AiQuestionProgress(
            label: context.tr('question_3_7', {'3/7': '${p.current}/${p.total}'}),
            hint: context.tr('4_questions_to_result', {'4': '${p.remaining}'}),
            current: p.current,
            total: p.total,
          ),
        Semantics(header: true, child: Text(q.text[lang] ?? q.text['mn'] ?? '', style: TeadText.headingH2.copyWith(color: c.textPrimary))),
        if (q.id == 'location') _BodyMap(selected: _value as String?, onTap: (v) => setState(() => _value = v)),
        switch (q.type) {
          'single' => Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final o in q.options)
                  TeadBadge(
                    label: label(o),
                    large: true,
                    color: _value == o['value'] ? BadgeColor.brand : BadgeColor.gray,
                    icon: _value == o['value'] ? TeadIcons.check : null,
                    onTap: () => setState(() => _value = o['value']),
                  ),
              ],
            ),
          'multi' => Column(
              children: [
                for (final o in q.options) ...[
                  OptionCard(
                    title: label(o),
                    multi: true,
                    selected: _multi.contains(o['value']),
                    onTap: () => setState(() {
                      final v = o['value'] as String;
                      if (v == 'none') {
                        _multi
                          ..clear()
                          ..add(v);
                      } else {
                        _multi
                          ..remove('none')
                          ..toggle(v);
                      }
                    }),
                  ),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          'scale' => PainScale(
              title: context.t('how_bad_is_the_pain'),
              value: _value as int?,
              onChanged: (v) => setState(() => _value = v),
              minLabel: context.t('0_no_pain'),
              maxLabel: context.t('10_unbearable'),
            ),
          _ => TeadInput(label: q.text[lang] ?? '', controller: _text, onChanged: (_) => setState(() {})),
        },
        if (_error != null) TeadAlert(type: AlertType.error, title: _error!),
      ],
      bottom: [TeadButton(label: context.t('continue'), loading: _loading, onPressed: _ready ? _next : null)],
    );
  }
}

extension on Set<String> {
  void toggle(String v) => contains(v) ? remove(v) : add(v);
}

/// Биеийн зураг: дарсан хэсэг brand өнгөөр (Figma: Body map)
class _BodyMap extends StatelessWidget {
  const _BodyMap({required this.selected, required this.onTap});

  final String? selected;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget part(String id, double w, double h, {bool round = false}) => GestureDetector(
          onTap: () => onTap(id),
          child: Container(
            width: w,
            height: h,
            decoration: BoxDecoration(
              color: selected == id ? c.bgBrand : c.textSecondary.withValues(alpha: 0.35),
              shape: round ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: round ? null : BorderRadius.circular(8),
            ),
          ),
        );
    return ExcludeSemantics(
      child: Container(
        height: 170,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(TeadSize.radiusLg)),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  part('head', 40, 40, round: true),
                  const SizedBox(height: 4),
                  part('throat', 16, 10),
                  const SizedBox(height: 2),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      part('other', 14, 52),
                      const SizedBox(width: 4),
                      Column(children: [part('chest', 56, 30), const SizedBox(height: 2), part('stomach', 56, 26)]),
                      const SizedBox(width: 4),
                      part('other', 14, 52),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 120,
              child: Text(context.t('tap_where_it_hurts'), style: TeadText.caption.copyWith(color: c.textSecondary)),
            ),
          ],
        ),
      ),
    );
  }
}
