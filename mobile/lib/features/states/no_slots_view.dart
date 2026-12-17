import '../../ui.dart';

/// 6.1 Сул цаг алга - Dashka
/// Бусад дэлгэцийн дотор харагддаг хэсэг (Scaffold-гүй). Constructor-ийг өөрчлөхгүй.
class NoSlotsView extends StatelessWidget {
  const NoSlotsView({super.key, this.onTomorrow, this.onOtherDoctors});

  /// "Маргааш" сул цаг руу
  final VoidCallback? onTomorrow;

  /// Өнөөдөр сул өөр эмч рүү
  final VoidCallback? onOtherDoctors;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TeadAlert(type: AlertType.warning, title: context.t('no_free_slots_today')),
        const SizedBox(height: 12),
        if (onTomorrow != null) ...[
          SectionHeader(title: context.t('next_free_slots')),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: TimeSlot(time: context.t('tomorrow_09_00'), onTap: onTomorrow)),
              const SizedBox(width: 8),
              Expanded(child: TimeSlot(time: context.t('tomorrow_11_30'), onTap: onTomorrow)),
            ],
          ),
          const SizedBox(height: 12),
        ],
        SectionHeader(title: context.t('other_doctors_free_today')),
        const SizedBox(height: 8),
        TeadListItem(
          avatar: initialsOf(context.t('dr_ganbat_internal')),
          title: context.t('dr_ganbat_internal'),
          subtitle: context.t('today_16_30'),
          onTap: onOtherDoctors ?? () => context.push('/book/doctors'),
        ),
      ],
    );
  }
}
