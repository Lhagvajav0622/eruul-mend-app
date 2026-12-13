import '../../ui.dart';

/// 6.3 Төлбөр амжилтгүй - хийх: Dashka
/// Бусад дэлгэцийн дотор харагддаг хэсэг (Scaffold-гүй). Constructor-ийг өөрчлөхгүй.
class PaymentFailedView extends StatelessWidget {
  const PaymentFailedView({super.key, required this.onRetry, required this.onOtherBank});

  final VoidCallback onRetry;
  final VoidCallback onOtherBank;

  @override
  Widget build(BuildContext context) => const TodoBox(code: '6.3', title: 'Төлбөр амжилтгүй', owner: 'Dashka');
}
