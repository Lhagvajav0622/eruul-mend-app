import '../../ui.dart';

/// OB.4 Уншихад тохируулах - Namjilmaa
/// Үсгийн хэмжээ, дуугаар уншуулах, өндөр ялгарал. Сонгоход апп даяар шууд өөрчлөгдөнө (урьдчилан харах карт).
class ReadingScreen extends StatelessWidget {
  const ReadingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = AppScope.of(context);
    final sizes = [
      (TextSizeOption.normal, 'aa_default'),
      (TextSizeOption.large, 'aa_large'),
      (TextSizeOption.xlarge, 'aa_extra_large'),
    ];
    return TeadPage(
      title: '',
      header: ProgressHeader(
        value: 0.75,
        skipLabel: context.t('skip'),
        onSkip: () {
          app.finishOnboarding();
          context.go('/home');
        },
      ),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      children: [
        Semantics(header: true, child: Text(context.t('let_s_make_it_easy_to_read'), style: TeadText.headingH2.copyWith(color: c.textPrimary))),
        // Урьдчилан харах
        TeadCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.t('preview'), style: TeadText.caption.copyWith(color: c.textSecondary)),
              const SizedBox(height: 4),
              Text(context.t('tomorrow_14_00'), style: TeadText.headingH1.copyWith(color: c.textPrimary)),
              const SizedBox(height: 4),
              Text(context.t('dr_bat_erdene_internal_medicine_visit'), style: TeadText.bodyLargeSemibold.copyWith(color: c.textPrimary)),
            ],
          ),
        ),
        Text(context.t('text_size'), style: TeadText.labelMedium.copyWith(color: c.textSecondary)),
        Row(
          children: [
            for (var i = 0; i < sizes.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: TeadTag(
                  label: context.t(sizes[i].$2),
                  large: true,
                  expand: true,
                  selected: app.textSize == sizes[i].$1,
                  onTap: () => app.setTextSize(sizes[i].$1),
                ),
              ),
            ],
          ],
        ),
        TeadCard(
          child: Column(
            children: [
              ToggleItem(
                title: context.t('read_aloud'),
                subtitle: context.t('reads_ai_replies_and_buttons_aloud'),
                value: app.readAloud,
                onChanged: app.setReadAloud,
              ),
              Divider(height: 28, color: c.borderSubtle),
              ToggleItem(
                title: context.t('high_contrast'),
                subtitle: context.t('black_white_bold_outlines'),
                value: app.highContrast,
                onChanged: app.setHighContrast,
              ),
              Divider(height: 28, color: c.borderSubtle),
              ToggleItem(
                title: context.t('simple_mode'),
                subtitle: context.t('simple_mode_hint'),
                value: app.simpleMode,
                onChanged: app.setSimpleMode,
              ),
            ],
          ),
        ),
      ],
      bottom: [
        TeadButton(label: context.t('continue'), onPressed: () => context.push('/onboarding/permissions')),
      ],
    );
  }
}