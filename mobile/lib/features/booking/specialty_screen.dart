import '../../ui.dart';
import '../states/no_results_view.dart';

/// 3.2 Чиглэл сонгох - Khuyagaa
class SpecialtyScreen extends StatefulWidget {
  const SpecialtyScreen({super.key});

  @override
  State<SpecialtyScreen> createState() => _SpecialtyScreenState();
}

class _SpecialtyScreenState extends State<SpecialtyScreen> {
  Future<List<Department>>? _deps;
  String _q = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = AppScope.read(context);
    _deps ??= app.api.departments(app.locale.languageCode);
  }

  @override
  Widget build(BuildContext context) {
    return TeadPage(
      title: context.t('choose_specialty'),
      gap: 12,
      children: [
        TeadSearchField(hint: context.t('search_by_specialty_or_symptom'), onChanged: (v) => setState(() => _q = v.trim().toLowerCase())),
        FutureBuilder<List<Department>>(
          future: _deps,
          builder: (context, snap) {
            if (snap.hasError) return TeadAlert(type: AlertType.error, title: context.t('check_your_connection_and_try_again'));
            if (!snap.hasData) return const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
            final list = snap.data!.where((d) => _q.isEmpty || d.name.toLowerCase().contains(_q)).toList();
            if (list.isEmpty) return NoResultsView(query: _q, onAskAi: () => context.push('/ai/chat'));
            return Column(
              children: [
                for (final d in list) ...[
                  TeadListItem(
                    icon: TeadIcons.stethoscope,
                    title: d.name,
                    subtitle: context.tr('3_doctors', {'3': '${d.doctorCount}'}),
                    meta: context.t(d.doctorCount > 0 ? 'free_today' : 'from_tomorrow'),
                    onTap: () {
                      BookingDraft.instance
                        ..reset()
                        ..department = d;
                      context.push('/book/doctors');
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
