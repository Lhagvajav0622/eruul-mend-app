import '../../ui.dart';

/// 4.5 Үзлэгийн дэлгэрэнгүй — Dashka
class VisitScreen extends StatelessWidget {
  const VisitScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget title(String key) => Semantics(header: true, child: Text(context.t(key), style: TeadText.bodyMediumSemibold.copyWith(color: c.textPrimary)));
    return TeadPage(
      title: context.t('visit_11_05'),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      gap: 24,
      children: [
        TeadListItem(avatar: initialsOf(context.t('dr_bat_erdene')), title: context.t('dr_bat_erdene'), subtitle: context.t('internal_medicine_nch')),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            title('doctor_s_notes'),
            const SizedBox(height: 12),
            Text(context.t('upper_respiratory_infection_5_days_of_tr'), style: TeadText.bodyMedium.copyWith(color: c.textTertiary)),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            title('prescription'),
            const SizedBox(height: 12),
            MedicationCard(
              name: context.t('paracetamol'),
              dosage: context.t('500_mg_1_tablet'),
              time: '08:00, 20:00',
              state: MedState.upcoming,
              statusLabel: context.tr('reminder_20_00', {'20:00': '20:00'}),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            title('related_ai_assessment'),
            const SizedBox(height: 12),
            TeadListItem(
              icon: TeadIcons.heartPulse,
              title: context.t('headache_today'),
              subtitle: context.t('11_05_ai_assessment'),
              onTap: () => context.push('/ai/result'),
            ),
          ],
        ),
      ],
      bottom: [
        TeadButton(label: context.t('set_reminders_from_prescription'), onPressed: () => context.push('/health/meds/add')),
      ],
    );
  }
}
