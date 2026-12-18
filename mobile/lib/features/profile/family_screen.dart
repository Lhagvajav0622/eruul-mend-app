import '../../ui.dart';

/// 5.3 Гэр бүлийн гишүүд · 5.3c Гишүүн нэмэгдлээ - Dashka
class FamilyScreen extends StatefulWidget {
  const FamilyScreen({super.key});

  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  Future<(User, List<FamilyMember>)>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Future<(User, List<FamilyMember>)> _load() async {
    final api = AppScope.read(context).api;
    return (await api.me(), await api.family());
  }

  Future<void> _add() async {
    final added = await context.push<FamilyMember>('/profile/family/add');
    setState(() => _data = _load());
    if (added != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${added.name} ✓')));
    }
  }

  Future<void> _edit(FamilyMember m) async {
    final res = await context.push<Object?>('/profile/family/edit', extra: m);
    if (!mounted) return;
    setState(() => _data = _load());
    if (res != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(behavior: SnackBarBehavior.floating, content: Text(context.t(res == 'deleted' ? 'member_removed' : 'changes_saved'))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TeadPage(
      title: context.t('family_members'),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
      gap: 12,
      children: [
        FutureBuilder(
          future: _data,
          builder: (context, snap) {
            if (snap.hasError) return TeadAlert(type: AlertType.error, title: context.t('check_your_connection_and_try_again'));
            if (!snap.hasData) return const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
            final (me, family) = snap.data!;
            return Column(
              children: [
                TeadListItem(avatar: initialsOf(me.name ?? ''), title: '${me.name ?? ''} (${context.t('me')})'.trim(), subtitle: me.phone),
                for (final m in family) ...[
                  const SizedBox(height: 12),
                  TeadListItem(avatar: m.initials, title: m.name, subtitle: m.relation, onTap: () => _edit(m)),
                ],
              ],
            );
          },
        ),
        Text(context.t('you_can_check_symptoms_and_book_visits_o').replaceAll('\n', ' '), style: TeadText.bodyMedium.copyWith(color: c.textSecondary)),
      ],
      bottom: [TeadButton(label: context.t('add_member'), type: TeadButtonType.secondary, onPressed: _add)],
    );
  }
}
