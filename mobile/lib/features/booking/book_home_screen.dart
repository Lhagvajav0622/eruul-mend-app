import '../../ui.dart';
import 'my_bookings_screen.dart';

/// 3.1 Цаг авах (Цаг авах tab) - Khuyagaa
/// Segment: "Шинэ цаг" (энэ) | "Миний захиалгууд" (3.12).
class BookHomeScreen extends StatefulWidget {
  const BookHomeScreen({super.key, this.initialTab = 0});

  /// 0 Шинэ цаг, 1 Миний захиалгууд
  final int initialTab;

  @override
  State<BookHomeScreen> createState() => _BookHomeScreenState();
}

class _BookHomeScreenState extends State<BookHomeScreen> {
  Future<(List<Department>, List<Doctor>)>? _data;
  late int _tab = widget.initialTab;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data ??= _load();
  }

  Future<(List<Department>, List<Doctor>)> _load() async {
    final app = AppScope.read(context);
    final deps = await app.api.departments(app.locale.languageCode);
    final docs = await app.api.doctors();
    return (deps, docs);
  }

  void _openDepartment(Department d) {
    BookingDraft.instance
      ..reset()
      ..department = d;
    context.push('/book/doctors');
  }

  void _openDoctor(Doctor d) {
    BookingDraft.instance
      ..reset()
      ..doctor = d;
    context.push('/book/doctor');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      appBar: TopBar(title: context.t('book'), showBack: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 140),
        children: [
          TeadSegment(
            labels: [context.t('new_booking'), context.t('my_bookings')],
            index: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
          const SizedBox(height: 14),
          // Сегмент солиход хуудас бүтнээрээ биш, доорх агуулга л зөөлөн солигдоно
          AnimatedSwitcher(
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, children: [...previous, if (current != null) current]),
            transitionBuilder: (child, anim) {
              final fromRight = (child.key as ValueKey<int>).value == 1;
              return FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween(begin: Offset(fromRight ? 0.06 : -0.06, 0), end: Offset.zero).animate(anim),
                  child: child,
                ),
              );
            },
            child: _tab == 1 ? const MyBookingsView(key: ValueKey(1)) : _newBooking(context, c),
          ),
        ],
      ),
    );
  }

  Widget _newBooking(BuildContext context, TeadColors c) {
    return Column(
      key: const ValueKey(0),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
          TeadSearchField(
            hint: context.t('search_doctors_clinics_specialties'),
            onSubmitted: (q) {
              BookingDraft.instance.reset();
              context.push('/book/doctors?q=${Uri.encodeQueryComponent(q)}');
            },
          ),
          const SizedBox(height: 14),
          FutureBuilder(
            future: _data,
            builder: (context, snap) {
              if (snap.hasError) return TeadAlert(type: AlertType.error, title: context.t('check_your_connection_and_try_again'));
              if (!snap.hasData) return const Padding(padding: EdgeInsets.all(32), child: Center(child: CircularProgressIndicator()));
              final (deps, docs) = snap.data!;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionHeader(title: context.t('by_specialty'), action: context.t('all'), onAction: () => context.push('/book/specialty')),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [for (final d in deps) TeadTag(label: d.name, large: true, onTap: () => _openDepartment(d))],
                  ),
                  const SizedBox(height: 14),
                  SectionHeader(title: context.t('available_today')),
                  const SizedBox(height: 12),
                  for (final d in docs.take(2)) ...[
                    TeadListItem(
                      avatar: initialsOf(d.name),
                      title: d.name,
                      subtitle: '${d.department} · ${d.hospital}',
                      meta: context.t('free_today'),
                      onTap: () => _openDoctor(d),
                    ),
                    const SizedBox(height: 12),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 2),
          // AI карт
          TeadCard(
            color: c.bgBrandSubtle,
            borderColor: c.bgBrandSubtle,
            onTap: () => context.push('/ai/chat'),
            child: Row(
              children: [
                Icon(TeadIcons.assistant, color: c.iconBrand),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.t('not_sure_who_to_see'), style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary)),
                      const SizedBox(height: 2),
                      Text(context.t('check_your_symptoms_with_ai_and_find_the'), style: TeadText.bodySmall.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                Icon(TeadIcons.chevronRight, color: c.iconSecondary),
              ],
            ),
          ),
      ],
    );
  }
}
