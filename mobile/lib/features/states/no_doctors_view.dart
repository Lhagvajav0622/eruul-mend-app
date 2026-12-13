import '../../ui.dart';

/// 6.2 Тохирох эмч алга — хийх: Dashka
/// Бусад дэлгэцийн дотор харагддаг хэсэг (Scaffold-гүй). Constructor-ийг өөрчлөхгүй.
class NoDoctorsView extends StatelessWidget {
  const NoDoctorsView({super.key});

  @override
  Widget build(BuildContext context) => const TodoBox(code: '6.2', title: 'Тохирох эмч алга', owner: 'Dashka');
}
