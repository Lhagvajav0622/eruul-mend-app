import '../../ui.dart';

/// 1.1 Нүүр · зочин / 1.2 Нүүр · нэвтэрсэн - Anujin
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<List<Department>>? _deps;
  Future<(Appointment?, int, int, String?)>? _mine;
  Future<List<CarePackage>>? _packages;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = AppScope.of(context);
    _deps ??= app.api.departments(app.locale.languageCode);
    _packages ??= app.api.packages();
    if (app.isSignedIn) _mine ??= _loadMine(app);
  }

  Future<(Appointment?, int, int, String?)> _loadMine(AppState app) async {
    final appts = await app.api.myAppointments();
    final meds = await app.api.medsToday();
    final firstDose = meds.doses.where((d) => d.status == 'TO_TAKE').firstOrNull;
    return (appts.firstOrNull, meds.taken, meds.total, firstDose?.time);
  }

  /// Энгийн горим: цөөн, том товч. Доод цэс харагдахгүй.
  Widget _simple(BuildContext context, AppState app) {
    final c = context.colors;
    Widget big(IconData icon, String key, VoidCallback onTap, {bool danger = false}) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TeadCard(
            onTap: onTap,
            padding: const EdgeInsets.all(20),
            color: danger ? c.bgError : null,
            child: Row(
              children: [
                Icon(icon, size: 32, color: danger ? c.iconOnBrand : c.textBrand),
                const SizedBox(width: 16),
                Expanded(child: Text(context.t(key), style: TeadText.headingH4.copyWith(color: danger ? c.textOnBrand : c.textPrimary))),
                Icon(TeadIcons.chevronRight, color: danger ? c.iconOnBrand : c.textSecondary),
              ],
            ),
          ),
        );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
      children: [
        AppHeader(
          initials: app.isSignedIn ? initialsOf(app.userName ?? '') : '',
          onMenu: () => context.push('/home/menu'),
          onBell: () => context.push('/home/notifications'),
          signInLabel: app.isSignedIn ? null : context.t('sign_in'),
          onSignIn: () => context.push('/login'),
          unread: app.isSignedIn,
        ),
        const SizedBox(height: 16),
        big(TeadIcons.stethoscope, 'check_symptoms', () {
          TriageSession.instance.reset();
          context.push('/ai/chat');
        }),
        big(TeadIcons.calendar, 'book_tab', () => context.go('/book')),
        big(TeadIcons.pill, 'my_medications', () => context.push('/health/meds')),
        big(TeadIcons.calendarCheck, 'my_bookings', () => context.go('/book/mine')),
        big(TeadIcons.phone, 'call_103', () async {
          if (await confirmCall103(context) && context.mounted) context.push('/calling');
        }, danger: true),
        const SizedBox(height: 4),
        TeadButton(label: context.t('simple_mode_off'), type: TeadButtonType.link, onPressed: () => app.setSimpleMode(false)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = AppScope.of(context);
    final signedIn = app.isSignedIn;
    if (app.simpleMode) return _simple(context, app);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 140),
      children: [
        AppHeader(
          initials: signedIn ? initialsOf(app.userName ?? '') : '',
          onMenu: () => context.push('/home/menu'),
          onBell: () => context.push('/home/notifications'),
          signInLabel: signedIn ? null : context.t('sign_in'),
          onSignIn: () => context.push('/login'),
          unread: signedIn,
        ),
        const SizedBox(height: 16),
        if (!signedIn) ...[
          TeadSearchField(
            hint: context.t('search_clinics_doctors'),
            onSubmitted: (q) => context.push('/book/doctors?q=${Uri.encodeQueryComponent(q)}'),
          ),
          const SizedBox(height: 12),
        ],
        SymptomCheckCard(
          title: context.t('not_feeling_well'),
          description: signedIn ? null : context.t('describe_your_symptoms_and_learn_how_urg'),
          buttonLabel: context.t('check_symptoms'),
          onPressed: () {
            TriageSession.instance.reset();
            context.push('/ai/chat');
          },
        ),
        const SizedBox(height: 16),
        if (signedIn)
          FutureBuilder(
            future: _mine,
            builder: (context, snap) {
              final (appt, taken, total, nextTime) = snap.data ?? (null, 0, 0, null);
              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: HomeWidget(
                        icon: TeadIcons.calendar,
                        label: context.t('next_visit'),
                        value: appt == null ? '—' : hhmm(appt.startsAt),
                        caption: appt == null ? context.t('no_upcoming_bookings') : '${context.relativeDay(appt.startsAt)} · ${appt.doctorName ?? ''}',
                        onTap: () {
                          if (appt == null) {
                            context.go('/book');
                          } else {
                            context.push('/book/detail/${appt.id}');
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: HomeWidget(
                        icon: TeadIcons.pill,
                        label: context.t('morning_meds'),
                        value: nextTime ?? '✓',
                        caption: context.tr('2_4_meds_taken', {'2/4': '$taken/$total'}),
                        onTap: () => context.push('/health/meds'),
                      ),
                    ),
                  ],
                ),
              );
            },
          )
        else ...[
          Semantics(header: true, child: Text(context.t('departments'), style: TeadText.headingH4.copyWith(color: c.textPrimary))),
          const SizedBox(height: 12),
          FutureBuilder<List<Department>>(
            future: _deps,
            builder: (context, snap) => Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final d in snap.data ?? const <Department>[])
                  TeadTag(
                    label: d.name,
                    large: true,
                    onTap: () {
                      BookingDraft.instance
                        ..reset()
                        ..department = d;
                      context.push('/book/doctors');
                    },
                  ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        Semantics(header: true, child: Text(context.t('packages'), style: TeadText.headingH4.copyWith(color: c.textPrimary))),
        const SizedBox(height: 12),
        FutureBuilder<List<CarePackage>>(
          future: _packages,
          builder: (context, snap) => Column(
            children: [
              for (final p in snap.data ?? const <CarePackage>[]) ...[
                PackageCard(
                  title: p.name,
                  subtitle: '${money(p.price)} · ${p.description}',
                  onTap: () {
                    // Багцыг сонгоод тухайн тасгийн эмч сонгох алхам руу шууд
                    BookingDraft.instance
                      ..reset()
                      ..package = p
                      ..department = Department(id: '', slug: p.departmentSlug, name: '', doctorCount: 0);
                    context.push('/book/doctors');
                  },
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
