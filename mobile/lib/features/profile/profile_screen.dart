import '../../ui.dart';

/// 5.1 Профайл · 5.6 Профайл зочин - Dashka
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<User>? _me;
  Future<List<FamilyMember>>? _family;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = AppScope.of(context);
    if (app.isSignedIn) {
      _me ??= app.api.me();
      _family ??= app.api.family().catchError((_) => <FamilyMember>[]);
    }
  }

  /// Хувийн мэдээллээс буцаж ирэхэд шинэ нэрийг дахин ачаална
  Future<void> _editPersonal() async {
    await context.push('/profile/personal');
    if (!mounted) return;
    setState(() => _me = AppScope.read(context).api.me());
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = AppScope.of(context);

    // 5.6 Зочин
    if (!app.isSignedIn) {
      return TeadPage(
        title: context.t('profile'),
        showBack: false,
        center: true,
        children: [
          const Center(child: TeadAvatar(initials: '', size: 96, icon: TeadIcons.user)),
          PageHeading(
            title: context.t('you_re_not_signed_in'),
            subtitle: '${context.t('sign_in_to_keep_your_assessments_booking')} ${context.t('medication_reminders').toLowerCase()}',
            center: true,
          ),
        ],
        bottom: [
          TeadButton(label: context.t('sign_in_with_phone'), onPressed: () => context.push('/login?next=/profile')),
          TeadListItem(icon: TeadIcons.shieldCheck, title: context.t('help_privacy'), onTap: () => context.push('/profile/help')),
        ],
      );
    }

    Widget group(String title, List<Widget> items) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 26),
            SectionHeader(title: context.t(title)),
            const SizedBox(height: 10),
            for (final i in items) ...[i, const SizedBox(height: 10)],
          ],
        );

    return TeadPage(
      title: context.t('profile'),
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 20),
      gap: 0,
      children: [
        FutureBuilder<User>(
          future: _me,
          builder: (context, snap) {
            final u = snap.data;
            final hasName = (u?.name ?? app.userName ?? '').trim().isNotEmpty;
            final name = hasName ? (u?.name ?? app.userName)! : context.t('add_your_name');
            final phone = (u?.phone ?? '').replaceFirst(RegExp(r'^\+?976'), '');
            return TeadCard(
              borderColor: c.borderDefault,
              onTap: _editPersonal,
              child: Row(
                children: [
                  hasName ? TeadAvatar(initials: initialsOf(name), size: 56) : const TeadAvatar(initials: '', size: 56, icon: TeadIcons.user),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, style: TeadText.headingH4.copyWith(color: c.textPrimary)),
                        const SizedBox(height: 4),
                        Text(phone.isEmpty ? '' : '+976 $phone', style: TeadText.bodyMedium.copyWith(color: c.textTertiary)),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        group('my_records', [
          TeadListItem(icon: TeadIcons.user, title: context.t('personal_info'), onTap: _editPersonal),
          FutureBuilder<List<FamilyMember>>(
            future: _family,
            builder: (context, snap) {
              final names = (snap.data ?? const <FamilyMember>[]).map((m) => m.name).join(', ');
              return TeadListItem(
                icon: TeadIcons.users,
                title: context.t('family_members'),
                subtitle: names.isEmpty ? null : names,
                onTap: () => context.push('/profile/family'),
              );
            },
          ),
          TeadListItem(icon: TeadIcons.calendarCheck, title: context.t('my_bookings'), subtitle: context.t('visit_history'), onTap: () => context.go('/book/mine')),
        ]),
        group('settings', [
          TeadListItem(icon: TeadIcons.bell, title: context.t('notifications'), subtitle: context.t('reminders_alerts'), onTap: () => context.push('/profile/notifications')),
          TeadListItem(icon: TeadIcons.eye, title: context.t('accessibility'), onTap: () => context.push('/profile/accessibility')),
          TeadListItem(icon: TeadIcons.shieldCheck, title: context.t('help_privacy'), subtitle: context.t('faq_permissions'), onTap: () => context.push('/profile/help')),
        ]),
      ],
    );
  }
}
