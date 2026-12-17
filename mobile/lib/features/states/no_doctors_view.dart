import '../../ui.dart';

/// 6.2 Тохирох эмч алга - Dashka
/// Бусад дэлгэцийн дотор харагддаг хэсэг (Scaffold-гүй). Constructor-ийг өөрчлөхгүй.
class NoDoctorsView extends StatelessWidget {
  const NoDoctorsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        EmptyState(
          icon: TeadIcons.calendarX,
          title: context.t('no_doctors_in_this_specialty_right_now'),
          body: context.t('please_contact_your_family_clinic_for_ad'),
        ),
        // Өрхийн эмнэлгийн дугаарыг профайлаас авна (дараа нэмнэ)
        TeadButton(label: context.t('call_family_clinic'), icon: TeadIcons.phone, onPressed: () {}),
        const SizedBox(height: 8),
        TeadButton(label: context.t('back_to_home'), type: TeadButtonType.tertiary, onPressed: () => context.go('/home')),
      ],
    );
  }
}
