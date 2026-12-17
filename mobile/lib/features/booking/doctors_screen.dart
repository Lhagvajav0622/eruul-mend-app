import '../../ui.dart';
import '../states/no_doctors_view.dart';

/// 3.3 Эмч сонгох - Khuyagaa
/// Тасаг `BookingDraft.department`-аас, эсвэл хайлт `?q=`-ээс.
class DoctorsScreen extends StatefulWidget {
  const DoctorsScreen({super.key});

  @override
  State<DoctorsScreen> createState() => _DoctorsScreenState();
}

class _DoctorsScreenState extends State<DoctorsScreen> {
  Future<List<Doctor>>? _docs;
  final _filters = <String>{'free_today'};

  BookingDraft get _draft => BookingDraft.instance;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final q = GoRouterState.of(context).uri.queryParameters['q'];
    _docs ??= AppScope.read(context).api.doctors(department: _draft.department?.slug, q: q);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final title = _draft.department != null && _draft.department!.name.isNotEmpty
        ? '${_draft.department!.name} ${context.t('doctor').toLowerCase()}'
        : context.t('choose_doctor');
    return TeadPage(
      title: title,
      children: [
        TeadStepper(
          steps: [context.t('doctor'), context.t('visits_2'), context.t('review'), context.t('payment')],
          current: 1,
        ),
        if (_draft.package != null)
          SelectedPackageBanner(
            name: _draft.package!.name,
            price: money(_draft.package!.price),
            selectedLabel: context.t('selected_package'),
            items: _draft.package!.items,
          ),
        if (_draft.aiSummary != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: c.bgInfoSubtle, borderRadius: BorderRadius.circular(TeadSize.radiusMd)),
            child: Row(
              children: [
                Icon(TeadIcons.assistant, color: c.textInfo),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_draft.aiSummary!, style: TeadText.bodySmallSemibold.copyWith(color: c.textPrimary)),
                      Text(context.t('headache_fever_38_5_2_days'), style: TeadText.caption.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final f in const ['free_today', 'nearby', 'female_doctor'])
              TeadTag(
                label: context.t(f),
                selected: _filters.contains(f),
                onTap: () => setState(() => _filters.contains(f) ? _filters.remove(f) : _filters.add(f)),
              ),
          ],
        ),
        FutureBuilder<List<Doctor>>(
          future: _docs,
          builder: (context, snap) {
            if (snap.hasError) return TeadAlert(type: AlertType.error, title: context.t('check_your_connection_and_try_again'));
            if (!snap.hasData) return const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
            final docs = snap.data!;
            if (docs.isEmpty) return const NoDoctorsView();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(context.tr('3_doctors_by_next_free_slot', {'3': '${docs.length}'}), style: TeadText.caption.copyWith(color: c.textSecondary)),
                const SizedBox(height: 12),
                for (final d in docs) ...[
                  TeadListItem(
                    avatar: initialsOf(d.name),
                    title: d.name,
                    subtitle: '${d.hospital} · ★ ${d.rating.toStringAsFixed(1)}',
                    meta: money(_draft.package?.price ?? d.fee),
                    onTap: () {
                      _draft.doctor = d;
                      context.push('/book/doctor');
                    },
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
