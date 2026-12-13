import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/i18n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models.dart';
import '../../widgets/section_header.dart';
import '../../widgets/tead_button.dart';

/// 1.1 / 1.2 Нүүр — Anujin.
/// Энэ нь эхлэл: Symptom check card + 2 widget (дараагийн үзлэг, өнөөдрийн эм) API-аас уншдаг.
/// TODO(Anujin): Figma 1.2-ийн дагуу Profile button, мэдэгдэл, Багцууд нэмэх.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<(Appointment?, int, int)>? _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final app = AppScope.of(context);
    _data ??= app.isSignedIn ? _load(app) : null;
  }

  Future<(Appointment?, int, int)> _load(AppState app) async {
    final appts = await app.api.myAppointments();
    final meds = await app.api.medsToday();
    return (appts.isEmpty ? null : appts.first, meds.taken, meds.total);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ListView(
      // Доод 160 — floating tab bar-ын доор контент далдлагдахгүйн тулд
      padding: const EdgeInsets.fromLTRB(TeadSize.spaceScreenX, TeadSize.spaceScreenX, TeadSize.spaceScreenX, 160),
      children: [
        // Symptom check card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: c.bgBrandSubtle,
            borderRadius: BorderRadius.circular(TeadSize.radiusCard),
            border: Border.all(color: c.borderBrand.withValues(alpha: 0.2)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(context.t('not_feeling_well'), style: TeadText.headingH4.copyWith(color: c.textPrimary)),
              const SizedBox(height: 12),
              TeadButton(label: context.t('check_symptoms'), icon: Icons.mic_none, onPressed: () => context.go('/ai')),
            ],
          ),
        ),
        const SizedBox(height: TeadSize.spaceStackLg),
        FutureBuilder(
          future: _data,
          builder: (context, snap) {
            final d = snap.data;
            return Row(
              children: [
                Expanded(
                  child: _Widget(
                    icon: Icons.calendar_month_outlined,
                    label: context.t('next_visit'),
                    value: d?.$1 == null ? '—' : TimeOfDay.fromDateTime(d!.$1!.startsAt).format(context),
                    detail: d?.$1?.doctorName ?? '',
                  ),
                ),
                const SizedBox(width: TeadSize.spaceStackLg),
                Expanded(
                  child: _Widget(
                    icon: Icons.medication_outlined,
                    label: context.t('today_s_meds'),
                    value: d == null ? '—' : '${d.$2}/${d.$3}',
                    detail: '',
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: TeadSize.spaceSection),
        SectionHeader(title: context.t('packages')),
      ],
    );
  }
}

/// Home widget (Figma: Medication → Home widget)
class _Widget extends StatelessWidget {
  const _Widget({required this.icon, required this.label, required this.value, required this.detail});

  final IconData icon;
  final String label;
  final String value;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Semantics(
      label: '$label $value $detail',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: c.bgSurface,
          borderRadius: BorderRadius.circular(TeadSize.radiusCard),
          border: Border.all(color: c.borderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: c.iconBrand),
            const SizedBox(height: 6),
            Text(label, style: TeadText.labelSmall.copyWith(color: c.textSecondary)),
            Text(value, style: TeadText.headingH2.copyWith(color: c.textPrimary)),
            if (detail.isNotEmpty) Text(detail, style: TeadText.caption.copyWith(color: c.textSecondary)),
          ],
        ),
      ),
    );
  }
}
