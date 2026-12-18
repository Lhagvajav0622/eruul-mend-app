import '../../ui.dart';

/// 5.5 Тусламж ба нууцлалын хуудсууд: түгээмэл асуулт, холбоо барих, нууцлал, хуваалцах өгөгдөл, нөхцөл
class HelpArticleScreen extends StatefulWidget {
  const HelpArticleScreen({super.key, required this.topic});

  final String topic;

  @override
  State<HelpArticleScreen> createState() => _HelpArticleScreenState();
}

class _HelpArticleScreenState extends State<HelpArticleScreen> {
  Future<Map<String, dynamic>?>? _hospital;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.topic == 'contact') _hospital ??= AppScope.read(context).api.hospital().catchError((_) => null);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final en = AppScope.of(context).locale.languageCode == 'en';
    final titleKey = switch (widget.topic) {
      'faq' => 'faq',
      'contact' => 'contact_us',
      'privacy' => 'privacy_policy',
      'sharing' => 'consent_settings',
      _ => 'terms',
    };
    final sections = (_articles[widget.topic] ?? const <_Section>[]);
    return TeadPage(
      title: context.t(titleKey),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
      gap: 20,
      children: [
        if (widget.topic == 'contact')
          FutureBuilder<Map<String, dynamic>?>(
            future: _hospital,
            builder: (context, snap) {
              if (snap.connectionState != ConnectionState.done) return const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
              final h = snap.data;
              if (h == null) return TeadAlert(type: AlertType.error, title: context.t('check_your_connection_and_try_again'));
              final phone = h['phone'] as String?;
              final name = h['name'] as String? ?? '';
              final address = h['address'] as String? ?? '';
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(name, style: TeadText.headingH4.copyWith(color: c.textPrimary)),
                  const SizedBox(height: 4),
                  Text(address, style: TeadText.bodyMedium.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 16),
                  if (phone != null && phone.isNotEmpty) ...[
                    TeadButton(label: '${context.t('call')} $phone', icon: TeadIcons.phone, onPressed: () => callPhone(phone)),
                    const SizedBox(height: 8),
                  ],
                  TeadButton(label: context.t('get_directions'), type: TeadButtonType.secondary, onPressed: () => openMap(name, address)),
                ],
              );
            },
          ),
        for (final s in sections)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(en ? s.titleEn : s.title, style: TeadText.headingH4.copyWith(color: c.textPrimary)),
              const SizedBox(height: 6),
              Text(en ? s.bodyEn : s.body, style: TeadText.bodyMedium.copyWith(color: c.textSecondary, height: 1.5)),
            ],
          ),
      ],
    );
  }
}

class _Section {
  const _Section(this.title, this.body, this.titleEn, this.bodyEn);

  final String title;
  final String body;
  final String titleEn;
  final String bodyEn;
}

const _articles = <String, List<_Section>>{
  'faq': [
    _Section(
      'Цаг хэрхэн авах вэ?',
      '"Цаг авах" хэсэгт орж чиглэл эсвэл эмчээ сонгоод, сул цагаас сонгоно. Төлбөрөө төлсний дараа захиалга баталгаажна.',
      'How do I book a visit?',
      'Open "Book", choose a specialty or a doctor, then pick a free time. The booking is confirmed once payment is made.',
    ),
    _Section(
      'Захиалгаа цуцлах, шилжүүлэх',
      '"Цаг авах" хэсгийн "Миний захиалгууд" дотроос захиалгаа нээгээд цуцлах эсвэл цагаа шилжүүлнэ.',
      'Cancelling or rescheduling',
      'Open the booking under "Book" > "My bookings" to cancel it or move it to another time.',
    ),
    _Section(
      'AI зөвлөгөө гэж юу вэ?',
      'Шинж тэмдгээ бичих эсвэл дуугаар хэлэхэд AI хэдэн асуулт асуугаад, хэр яаралтай болох, аль чиглэлийн эмчид хандахыг зөвлөнө. Энэ нь онош биш. Эцсийн шийдвэрийг эмч гаргана.',
      'What is the AI advice?',
      'Describe your symptoms by text or voice. The AI asks a few questions, then suggests how urgent it is and which specialty to see. It is not a diagnosis. A doctor makes the final decision.',
    ),
    _Section(
      'Яаралтай үед',
      'Амь насанд аюултай шинж тэмдэг илэрвэл шууд 103 руу залгана уу. Дэлгэцийн баруун талын улаан товчийг зүүн тийш чирж залгаж болно.',
      'In an emergency',
      'If symptoms are life threatening, call 103 right away. You can drag the red button on the right edge of the screen to call.',
    ),
    _Section(
      'Гэр бүлийнхээ өмнөөс цаг авах',
      'Профайлын "Гэр бүлийн гишүүд" хэсэгт гишүүнээ нэмбэл цаг авахдаа хэнд зориулж байгаагаа сонгож болно.',
      'Booking for family',
      'Add a member under Profile > "Family members", then choose who the visit is for when booking.',
    ),
    _Section(
      'Үсэг жижиг, уншихад хэцүү байна',
      'Профайлын "Хүртээмж" хэсгээс үсгийн хэмжээ, өндөр тодосгогч, чангаар унших тохиргоог өөрчилнө.',
      'Text is hard to read',
      'Change text size, high contrast and read-aloud under Profile > "Accessibility".',
    ),
  ],
  'contact': [
    _Section(
      'Апп-тай холбоотой асуудал',
      'Нэвтрэх, төлбөр, захиалгатай холбоотой асуудал гарвал эмнэлгийн лавлах руу залгаж мэдэгдэнэ үү.',
      'Problems with the app',
      'For problems with sign-in, payment or bookings, please call the hospital front desk.',
    ),
  ],
  'privacy': [
    _Section(
      'Бид ямар мэдээлэл цуглуулдаг вэ?',
      'Утасны дугаар, нэр, регистрийн дугаар, хүйс, цусны бүлэг, харшил, таны оруулсан шинж тэмдэг ба AI үнэлгээ, цаг захиалга, эмийн бүртгэл, сахарын хэмжилт, гэр бүлийн гишүүдийн нэр.',
      'What we collect',
      'Phone number, name, registration number, sex, blood type, allergies, the symptoms you enter and AI assessments, bookings, medication records, glucose readings, and the names of family members you add.',
    ),
    _Section(
      'Яагаад цуглуулдаг вэ?',
      'Цаг захиалга хийх, эмчид үзлэгийн өмнө шаардлагатай мэдээллийг харуулах, эм уух болон үзлэгийн сануулга өгөх зорилгоор ашиглана. Зар сурталчилгаанд ашиглахгүй, гуравдагч этгээдэд худалдахгүй.',
      'Why we collect it',
      'To make bookings, show your doctor what they need before the visit, and remind you about medication and visits. We do not use it for advertising and do not sell it.',
    ),
    _Section(
      'Хэн харах вэ?',
      'Таны цаг авсан эмнэлгийн эмч, ресепшний ажилтан. Тэд зөвхөн тухайн эмнэлэгт цаг авсан өвчтөний мэдээллийг харна.',
      'Who can see it',
      'Doctors and front desk staff of the hospital where you booked. They only see patients who booked at that hospital.',
    ),
    _Section(
      'AI ба дуу бичлэг',
      'Шинж тэмдгийн текст болон дуугаар хэлсэн бичлэгийг хариу боловсруулахын тулд гадны AI үйлчилгээ рүү илгээдэг. Нэр, утас, регистрийн дугаарыг хамт илгээхгүй.',
      'AI and voice',
      'Symptom text and voice recordings are sent to an external AI service to produce a reply. Your name, phone and registration number are not sent with them.',
    ),
    _Section(
      'Байршил',
      'Байршлыг зөвхөн таны зөвшөөрлөөр, 103 руу залгах болон яаралтай үр дүнгийн дэлгэц дээр танд харуулах зорилгоор ашиглана. Сервер дээр хадгалахгүй.',
      'Location',
      'Location is used only with your permission, to show it to you on the 103 call and urgent result screens. It is not stored on our servers.',
    ),
    _Section(
      'Таны эрх',
      'Мэдээллээ профайл хэсгээс засах боломжтой. Бүртгэлээ бүрэн устгуулах бол эмнэлгийн лавлахад хандана уу.',
      'Your rights',
      'You can edit your information in Profile. To have your account deleted, contact the hospital front desk.',
    ),
  ],
  'sharing': [
    _Section(
      'Эмч юу харах вэ?',
      'Та цаг авахад тухайн эмч таны нэр, нас, хүйс, утас, цусны бүлэг, харшил, үзлэгийн шалтгаан, өмнөх үзлэгүүд, AI үнэлгээний хураангуй, эмийн жагсаалт, сахарын хэмжилтийг харна.',
      'What the doctor sees',
      'When you book, the doctor sees your name, age, sex, phone, blood type, allergies, reason for the visit, past visits, the AI assessment summary, your medication list and glucose readings.',
    ),
    _Section(
      'Хэзээ харагдах вэ?',
      'Зөвхөн та тухайн эмнэлэгт цаг авсан үед. Цаг аваагүй эмнэлгийн ажилтнуудад таны мэдээлэл харагдахгүй.',
      'When it is visible',
      'Only when you have booked at that hospital. Staff at hospitals where you have no booking cannot see your information.',
    ),
    _Section(
      'Гэр бүлийн гишүүд',
      'Гэр бүлийн гишүүний өмнөөс цаг авбал тухайн гишүүний нэр, регистр эмчид харагдана.',
      'Family members',
      'If you book for a family member, their name and registration number are visible to the doctor.',
    ),
  ],
  'terms': [
    _Section(
      'Үйлчилгээний тухай',
      'Энэ апп нь эмнэлгийн цаг захиалга, эм болон сахарын бүртгэл, AI анхан шатны зөвлөгөө өгөх зориулалттай.',
      'About the service',
      'This app is for hospital bookings, medication and glucose tracking, and first-line AI advice.',
    ),
    _Section(
      'AI зөвлөгөө нь онош биш',
      'AI-ийн өгсөн зөвлөгөө нь эмчийн үзлэг, онош, эмчилгээг орлохгүй. Биеийн байдал муудвал эмчид хандах, яаралтай үед 103 руу залгана уу.',
      'AI advice is not a diagnosis',
      'AI advice does not replace a doctor\'s examination, diagnosis or treatment. If you feel worse see a doctor, and in an emergency call 103.',
    ),
    _Section(
      'Захиалга ба төлбөр',
      'Төлбөртэй цагийг 10 минутын дотор төлөөгүй бол захиалга автоматаар цуцлагдана. Буцаан олголтын нөхцөлийг эмнэлэг тогтооно.',
      'Bookings and payment',
      'A paid slot is released automatically if it is not paid within 10 minutes. Refund terms are set by the hospital.',
    ),
    _Section(
      'Хэрэглэгчийн үүрэг',
      'Үнэн зөв мэдээлэл оруулах, бусдын дугаар, регистрээр зөвшөөрөлгүй бүртгүүлэхгүй байх, ирж чадахгүй бол цагаа урьдчилан цуцлах.',
      'Your responsibilities',
      'Enter accurate information, do not register with someone else\'s number or ID without permission, and cancel in advance if you cannot attend.',
    ),
  ],
};
