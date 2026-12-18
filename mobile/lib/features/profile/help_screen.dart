import '../../ui.dart';

/// 5.5 Тусламж ба нууцлал - Dashka
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final rows = [
      ('faq', 'how_to_use_the_app', TeadIcons.info, 'faq'),
      ('contact_us', 'support_team', TeadIcons.phone, 'contact'),
      ('privacy_policy', 'how_we_use_your_data', TeadIcons.shieldCheck, 'privacy'),
      ('consent_settings', 'data_shared_with_doctors', TeadIcons.settings, 'sharing'),
      ('terms', 'terms_of_service', TeadIcons.fileText, 'terms'),
    ];
    return TeadPage(
      title: context.t('help_privacy'),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
      gap: 10,
      children: [
        for (final (title, sub, icon, topic) in rows)
          TeadListItem(icon: icon, title: context.t(title), subtitle: context.t(sub), onTap: () => context.push('/help/$topic')),
      ],
      bottom: app.isSignedIn
          ? [
              TeadButton(
                label: context.t('sign_out'),
                type: TeadButtonType.tertiary,
                onPressed: () {
                  app.signOut();
                  context.go('/home');
                },
              ),
            ]
          : null,
    );
  }
}
