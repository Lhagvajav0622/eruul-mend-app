import '../../ui.dart';

/// 1.4 Цэс (зүүн талаас гарах side menu) - Anujin
class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  Future<User>? _me;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = AppScope.of(context);
    if (app.isSignedIn) _me ??= app.api.me();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = AppScope.of(context);

    Widget item(IconData icon, String key, String to) => ListTile(
          minTileHeight: 52,
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          leading: Icon(icon, size: 22, color: c.iconPrimary),
          title: Text(context.t(key), style: TeadText.bodyLarge.copyWith(color: c.textPrimary)),
          trailing: Icon(TeadIcons.chevronRight, size: 18, color: c.iconSecondary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(TeadSize.radiusButton)),
          // Tab-ын дэлгэц рүү go-оор очно: push хийвэл доод цэс буруу tab харуулж, tab солигдохгүй болдог
          onTap: () => to.startsWith('/book') ? context.go(to) : context.pushReplacement(to),
        );
    Widget gap() => const SizedBox(height: 16);

    Widget tile(IconData icon, String label, String value, Color bg) => Expanded(
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(TeadSize.radiusCard)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [Icon(icon, size: 16, color: c.iconSecondary), const SizedBox(width: 6), Expanded(child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: Text(label, maxLines: 1, style: TeadText.labelSmall.copyWith(color: c.textSecondary))))]),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(value, maxLines: 1, style: TeadText.bodyLargeSemibold.copyWith(color: c.textPrimary)),
                ),
              ],
            ),
          ),
        );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Row(
        children: [
          Container(
            width: 312,
            color: c.bgSurface,
            child: SafeArea(
              child: FutureBuilder<User>(
                future: _me,
                builder: (context, snap) {
                  final u = snap.data;
                  final name = u?.name ?? app.userName ?? '';
                  return ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      Row(
                        children: [
                          TeadAvatar(initials: app.isSignedIn ? initialsOf(name) : '', icon: app.isSignedIn ? null : TeadIcons.user),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(!app.isSignedIn ? context.t('you_re_not_signed_in') : name.trim().isEmpty ? context.t('add_your_name') : name, style: TeadText.headingH4.copyWith(color: c.textPrimary)),
                                TextButton(
                                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: const Size(0, 32), alignment: Alignment.centerLeft),
                                  onPressed: () => context.pushReplacement(!app.isSignedIn ? '/login' : name.trim().isEmpty ? '/profile/personal' : '/profile'),
                                  child: Text(context.t(app.isSignedIn ? 'view_profile' : 'sign_in'), style: TeadText.labelSmall.copyWith(color: c.textBrand)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      if (app.isSignedIn) ...[
                        const SizedBox(height: 16),
                         IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              tile(TeadIcons.droplet, context.t('blood_type'), u?.bloodType ?? '—', c.bgErrorSubtle),
                              const SizedBox(width: 10),
                              tile(TeadIcons.alertTriangle, context.t('allergy'), (u?.allergies.isNotEmpty ?? false) ? u!.allergies.join(', ') : '—', c.bgWarningSubtle),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      item(TeadIcons.users, 'family_members', '/profile/family'),
                      gap(),
                      item(TeadIcons.calendarCheck, 'my_bookings', '/book/mine'),
                      gap(),
                      item(TeadIcons.eye, 'accessibility', '/profile/accessibility'),
                      gap(),
                      item(TeadIcons.bell, 'notifications', '/profile/notifications'),
                      gap(),
                      item(TeadIcons.shieldCheck, 'help_privacy', '/profile/help'),
                      if (app.isSignedIn) ...[
                        const SizedBox(height: 40),
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                          leading: Icon(TeadIcons.logOut, color: c.iconError),
                          title: Text(context.t('sign_out'), style: TeadText.bodyLarge.copyWith(color: c.textError)),
                          onTap: () {
                            app.signOut();
                            context.pop();
                          },
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          ),
          // Scrim - дарахад хаагдана
          Expanded(
            child: Semantics(
              button: true,
              label: MaterialLocalizations.of(context).closeButtonTooltip,
              child: GestureDetector(onTap: () => context.pop(), behavior: HitTestBehavior.opaque),
            ),
          ),
        ],
      ),
    );
  }
}