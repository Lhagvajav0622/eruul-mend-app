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
        if (onTomorrow != null) TeadButton(label: context.t('see_tomorrow'), icon: TeadIcons.calendar, onPressed: onTomorrow),
        const SizedBox(height: 8),
        TeadButton(
          label: context.t('other_doctors_free_today'),
          type: TeadButtonType.secondary,
          onPressed: onOtherDoctors ?? () => context.pop(),
        ),
      ],
    );
  }
}
