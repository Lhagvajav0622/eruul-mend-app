import '../../ui.dart';

/// 6.3 Төлбөр амжилтгүй — Dashka
/// Бусад дэлгэцийн дотор харагддаг хэсэг (Scaffold-гүй). Constructor-ийг өөрчлөхгүй.
class PaymentFailedView extends StatelessWidget {
  const PaymentFailedView({super.key, required this.onRetry, required this.onOtherBank});

  final VoidCallback onRetry;
  final VoidCallback onOtherBank;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TeadAlert(type: AlertType.error, title: context.t('error'), body: context.t('payment_failed_please_try_again')),
        const SizedBox(height: 24),
        TeadButton(label: context.t('try_again'), onPressed: onRetry),
        const SizedBox(height: 10),
        TeadButton(label: context.t('pay_with_another_bank'), type: TeadButtonType.secondary, onPressed: onOtherBank),
      ],
    );
  }
}
