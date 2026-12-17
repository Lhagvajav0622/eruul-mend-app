import 'package:flutter/services.dart';

import '../../ui.dart';

/// 2.5 Өнөөдөр · 2.7 Ойрын өдрүүдэд · 2.8 Гэртээ · 2.9 Яаралтай (103) - Namjilmaa
/// + 2.11 / 2.11b "Үнэлгээ хадгалах?" sheet (зочин үед).
class AiResultScreen extends StatelessWidget {
  const AiResultScreen({super.key});

  /// AI-аас цаг захиалга руу: тасаг, үнэлгээг BookingDraft-д дамжуулна
  void _book(BuildContext context) {
    final s = TriageSession.instance;
    final specialty = s.result?.specialty ?? 'internal';
    BookingDraft.instance
      ..reset()
      ..assessmentId = s.id
      ..aiSummary = context.t('ai_assessment_see_a_doctor_today')
      ..department = Department(id: specialty, slug: specialty, name: context.t('internal_medicine'), doctorCount: 0);
    context.push('/book/doctors');
  }

  void _save(BuildContext context) {
    if (AppScope.read(context).isSignedIn) {
      context.go('/ai/saved');
      return;
    }
    // 2.11 Bottom sheet
    showTeadSheet<void>(
      context,
      title: context.t('save_assessment'),
      children: [
        Text(context.t('sign_in_with_your_phone_to_save_it_to_yo'), style: TeadText.bodySmall.copyWith(color: context.colors.textSecondary)),
        TeadButton(
          label: context.t('sign_in_with_phone'),
          onPressed: () {
            Navigator.pop(context);
            context.push('/login?next=/ai/saved');
          },
        ),
        TeadButton(label: context.t('not_now'), type: TeadButtonType.secondary, onPressed: () => Navigator.pop(context)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final override = GoRouterState.of(context).uri.queryParameters['urgency'];
    final session = TriageSession.instance.result;
    final urgency = override ?? session?.urgency ?? 'TODAY';
    // Энэ үнэлгээний AI тайлбар (түүхээс нээсэн хуучин үр дүнд хэрэглэхгүй)
    final ai = override == null || override == session?.urgency ? session?.ai : null;
    final disclaimer = Text(
      context.t('this_isn_t_a_diagnosis_and_doesn_t_repla'),
      textAlign: TextAlign.center,
      style: TeadText.caption.copyWith(color: context.colors.textSecondary),
    );

    final (card, extra, actions) = switch (urgency) {
      // 2.9 Яаралтай
      'EMERGENCY' => (
          UrgencyCard(
            level: UrgencyLevel.emergency,
            levelLabel: context.t('emergency'),
            title: context.t('emergency_care_needed'),
            // Цээж/амьсгалын шинж бол тодорхой текст, бусад (AI чатаар илэрсэн) үед ерөнхий текст
            body: (session?.reasons ?? const []).any((r) => r.contains('chest_pain') || r.contains('breathless')) || session == null
                ? context.t('chest_pain_and_shortness_of_breath_need_')
                : context.t('emergency_generic_body'),
            actionLabel: context.t('call_103'),
            onAction: call103,
            disclaimer: context.t('ai_first_assessment_not_a_diagnosis'),
          ),
          <Widget>[
            SectionHeader(title: context.t('until_the_ambulance_arrives')),
            BulletCard(items: [context.t('don_t_leave_them_alone'), context.t('don_t_give_food_or_water'), context.t('keep_the_door_unlocked')]),
            PackageCard(
              icon: TeadIcons.mapPin,
              title: context.t('your_location'),
              subtitle: context.t('bayanzurkh_26th_khoroo'),
              trailing: Icon(TeadIcons.copy, color: context.colors.iconSecondary),
              onTap: () {
                Clipboard.setData(ClipboardData(text: context.t('bayanzurkh_26th_khoroo')));
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.t('copied'))));
              },
            ),
          ],
          <Widget>[
            disclaimer,
            TeadButton(label: context.t('call_103'), type: TeadButtonType.destructive, icon: TeadIcons.phone, onPressed: call103),
            TeadButton(label: context.t('back_to_home'), type: TeadButtonType.secondary, onPressed: () => context.go('/home')),
          ],
        ),
      // 2.7 Ойрын өдрүүдэд
      'SOON' => (
          UrgencyCard(
            level: UrgencyLevel.soon,
            levelLabel: context.t('see_a_doctor_soon'),
            title: context.t('see_a_doctor_soon'),
            body: ai != null && ai.summary.isNotEmpty ? ai.summary : context.t('fever_above_38_5_for_2_days_we_recommend'),
            actionLabel: context.t('book'),
            onAction: () => _book(context),
            disclaimer: context.t('ai_first_assessment_not_a_diagnosis'),
          ),
          <Widget>[
            SectionHeader(title: context.t('until_then')),
            BulletCard(items: [context.t('drink_plenty_of_fluids'), context.t('rest'), context.t('call_103_if_it_gets_worse')]),
          ],
          <Widget>[
            disclaimer,
            TeadButton(label: context.t('book'), onPressed: () => _book(context)),
            TeadButton(label: context.t('get_reminders'), type: TeadButtonType.secondary, onPressed: () => _save(context)),
          ],
        ),
      // 2.8 Гэртээ
      'SELF_CARE' => (
          UrgencyCard(
            level: UrgencyLevel.selfCare,
            levelLabel: context.t('care_at_home'),
            title: context.t('care_at_home'),
            body: ai != null && ai.summary.isNotEmpty ? ai.summary : context.t('if_the_same_or_worse_we_ll_check_again'),
            disclaimer: context.t('ai_first_assessment_not_a_diagnosis'),
          ),
          <Widget>[
            SectionHeader(title: context.t('what_to_do_now')),
            PackageCard(icon: TeadIcons.droplet, title: context.t('drink_plenty_of_fluids_2'), subtitle: context.t('at_least_2_litres_a_day')),
            PackageCard(icon: TeadIcons.home, title: context.t('rest_2'), subtitle: context.t('take_1_2_days_off')),
          ],
          <Widget>[
            disclaimer,
            TeadButton(label: context.t('remind_me_in_3_days'), onPressed: () => _save(context)),
            TeadButton(label: context.t('see_a_doctor_anyway'), type: TeadButtonType.secondary, onPressed: () => _book(context)),
          ],
        ),
      // 2.5 Өнөөдөр
      _ => (
          UrgencyCard(
            level: UrgencyLevel.urgent,
            levelLabel: context.t('see_a_doctor_today'),
            title: context.t('see_a_doctor_today'),
            body: ai != null && ai.summary.isNotEmpty ? ai.summary : context.t('fever_above_38_5_for_2_days_we_recommend'),
            actionLabel: context.t('book_for_today'),
            onAction: () => _book(context),
            disclaimer: context.t('ai_first_assessment_not_a_diagnosis'),
          ),
          <Widget>[
            SectionHeader(title: context.t('call_103_if_you_notice')),
            BulletCard(items: [context.t('stiff_neck'), context.t('rash_that_doesn_t_fade'), context.t('confusion')]),
            PackageCard(icon: null, title: context.t('why_this_result'), onTap: () => context.push('/ai/why')),
          ],
          <Widget>[
            disclaimer,
            TeadButton(label: context.t('choose_a_doctor_and_book'), onPressed: () => _book(context)),
            TeadButton(label: context.t('save_result'), type: TeadButtonType.secondary, onPressed: () => _save(context)),
          ],
        ),
    };

    // AI зөвлөгөө ирсэн бол ерөнхий жишээ зөвлөгөөний оронд түүнийг харуулна
    final aiExtra = ai == null || urgency == 'EMERGENCY'
        ? null
        : <Widget>[
            if (ai.advice.isNotEmpty) ...[SectionHeader(title: context.t('what_to_do_now')), BulletCard(items: ai.advice)],
            if (ai.seeDoctorIf.isNotEmpty) ...[SectionHeader(title: context.t('see_a_doctor_if')), BulletCard(items: ai.seeDoctorIf)],
            PackageCard(icon: null, title: context.t('why_this_result'), onTap: () => context.push('/ai/why')),
          ];

    return TeadPage(
      title: context.t('assessment_result'),
      gap: 12,
      children: [card, ...(aiExtra ?? extra)],
      bottom: actions,
    );
  }
}