import '../../ui.dart';

/// 5.7 Хүртээмж - Dashka
/// Үсгийн хэмжээ, өндөр ялгарал, дуугаар уншуулах - апп даяар шууд хэрэгжинэ (AppState).
class AccessibilityScreen extends StatefulWidget {
  const AccessibilityScreen({super.key});

  @override
  State<AccessibilityScreen> createState() => _AccessibilityScreenState();
}

class _AccessibilityScreenState extends State<AccessibilityScreen> {
  bool _speakForMe = true;
  bool _reduceMotion = false;
  bool _vibration = true;

  void _sync(Map<String, dynamic> patch) {
    final app = AppScope.read(context);
    if (app.isSignedIn) app.api.updateMe(patch).ignore();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final app = AppScope.of(context);
    return TeadPage(
      title: context.t('accessibility'),
      gap: 12,
      children: [
        Text(context.t('text_size'), style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary)),
        Row(
          children: [
            Text('Aa', style: TeadText.bodySmall.copyWith(color: c.textSecondary)),
            Expanded(
              child: Slider(
                value: app.textSize.index.toDouble(),
                max: 2,
                divisions: 2,
                activeColor: c.bgBrand,
                label: context.t(['aa_default', 'aa_large', 'aa_extra_large'][app.textSize.index]),
                onChanged: (v) {
                  app.setTextSize(TextSizeOption.values[v.round()]);
                  _sync({'textSize': ['DEFAULT', 'LARGE', 'XLARGE'][v.round()]});
                },
              ),
            ),
            Text('Aa', style: TeadText.headingH2.copyWith(color: c.textPrimary)),
          ],
        ),
        TeadCard(child: Text(context.t('tomorrow_14_00_dr_bat_erdene'), style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary))),
        TeadCard(
          child: ToggleItem(
            title: context.t('simple_mode'),
            subtitle: context.t('simple_mode_hint'),
            value: app.simpleMode,
            onChanged: app.setSimpleMode,
          ),
        ),
        TeadCard(
          child: ToggleItem(
            title: context.t('high_contrast'),
            subtitle: context.t('dark_background_bold_outlines'),
            value: app.highContrast,
            onChanged: (v) {
              app.setHighContrast(v);
              _sync({'highContrast': v});
            },
          ),
        ),
        TeadCard(
          child: ToggleItem(
            title: context.t('read_aloud'),
            subtitle: context.t('reads_ai_replies_and_alerts_aloud'),
            value: app.readAloud,
            onChanged: (v) {
              app.setReadAloud(v);
              _sync({'readAloud': v});
            },
          ),
        ),
        TeadCard(
          child: ToggleItem(
            title: context.t('speak_for_me'),
            subtitle: context.t('reads_phrases_to_103_for_you'),
            value: _speakForMe,
            onChanged: (v) {
              setState(() => _speakForMe = v);
              _sync({'speakForMe': v});
            },
          ),
        ),
        TeadCard(
          child: ToggleItem(
            title: context.t('reduce_motion'),
            subtitle: context.t('turn_off_animations'),
            value: _reduceMotion,
            onChanged: (v) {
              setState(() => _reduceMotion = v);
              _sync({'reduceMotion': v});
            },
          ),
        ),
        TeadCard(
          child: ToggleItem(
            title: context.t('vibration'),
            subtitle: context.t('on_button_tap'),
            value: _vibration,
            onChanged: (v) {
              setState(() => _vibration = v);
              _sync({'haptics': v});
            },
          ),
        ),
        Text(context.t('works_fully_with_voiceover_talkback'), style: TeadText.bodySmall.copyWith(color: c.textSecondary)),
      ],
    );
  }
}
