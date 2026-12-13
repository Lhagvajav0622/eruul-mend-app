import '../../ui.dart';

/// 6.6 Хайлт олдсонгүй - хийх: Dashka
/// Бусад дэлгэцийн дотор харагддаг хэсэг (Scaffold-гүй). Constructor-ийг өөрчлөхгүй.
class NoResultsView extends StatelessWidget {
  const NoResultsView({super.key, required this.query, this.onAskAi});

  /// Хайсан үг
  final String query;
  final VoidCallback? onAskAi;

  @override
  Widget build(BuildContext context) => const TodoBox(code: '6.6', title: 'Хайлт олдсонгүй', owner: 'Dashka');
}
