import '../../ui.dart';

/// 6.1 Сул цаг алга — хийх: Dashka
/// Бусад дэлгэцийн дотор харагддаг хэсэг (Scaffold-гүй). Constructor-ийг өөрчлөхгүй.
class NoSlotsView extends StatelessWidget {
  const NoSlotsView({super.key, this.onTomorrow, this.onOtherDoctors});

  /// «Маргааш» сул цаг руу
  final VoidCallback? onTomorrow;

  /// Өнөөдөр сул өөр эмч рүү
  final VoidCallback? onOtherDoctors;

  @override
  Widget build(BuildContext context) => const TodoBox(code: '6.1', title: 'Сул цаг алга', owner: 'Dashka');
}
