import '../../ui.dart';

/// 4.6 Шинжилгээний хариу - Dashka
class LabsScreen extends StatefulWidget {
  const LabsScreen({super.key});

  @override
  State<LabsScreen> createState() => _LabsScreenState();
}

class _LabsScreenState extends State<LabsScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // (төрөл, нэр, огноо, хэвийн эсэх)
    // Шинжилгээний хариуг эмнэлгийн лабораторийн системээс авна (холбогдоогүй үед хоосон)
    final labs = demoMode
        ? [
            ('blood', 'complete_blood_count', '11_05_nch', true),
            ('blood', 'glucose', '11_05_nch', false),
            ('urine', 'urinalysis', '10_12_nch', true),
          ]
        : const <(String, String, String, bool)>[];
    if (labs.isEmpty) {
      return TeadPage(
        title: context.t('lab_results'),
        center: true,
        children: [
          EmptyState(icon: TeadIcons.fileText, title: context.t('no_lab_results_yet'), body: context.t('no_lab_results_yet_body')),
        ],
      );
    }
    return TeadPage(
      title: context.t('lab_results'),
      padding: const EdgeInsets.all(24),
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final f in const ['all', 'blood', 'urine'])
              TeadTag(label: context.t(f), large: true, selected: _filter == f, onTap: () => setState(() => _filter = f)),
          ],
        ),
        for (final (type, name, date, ok) in labs)
          if (_filter == 'all' || _filter == type)
            TeadListItem(
              icon: TeadIcons.fileText,
              title: context.t(name),
              subtitle: context.t(date),
              trailing: TeadBadge(label: context.t(ok ? 'normal' : 'attention'), color: ok ? BadgeColor.success : BadgeColor.warning),
              onTap: null,
            ),
        Text(context.t('ask_your_doctor_to_explain_the_values'), style: TeadText.bodySmall.copyWith(color: c.textPlaceholder)),
      ],
    );
  }
}
