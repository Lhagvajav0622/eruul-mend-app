// Backend-ийн JSON-ийг Dart объект болгох загварууд.
// Шинэ талбар хэрэгтэй бол backend-ийн src/db/schema.ts-ээс харж нэмнэ.

DateTime _date(Object? v) => DateTime.parse(v as String).toLocal();

class User {
  User({required this.id, required this.phone, this.name, this.bloodType, this.allergies = const [], this.locale = 'mn', this.registerNo, this.sex, this.email});

  factory User.fromJson(Map<String, dynamic> j) => User(
        id: j['id'] as String,
        phone: j['phone'] as String,
        name: j['name'] as String?,
        bloodType: j['bloodType'] as String?,
        allergies: (j['allergies'] as List? ?? const []).cast<String>(),
        locale: j['locale'] as String? ?? 'mn',
        registerNo: j['registerNo'] as String?,
        sex: j['sex'] as String?,
        email: j['email'] as String?,
      );

  /// "УБ95031212"
  final String? registerNo;

  /// female | male
  final String? sex;
  final String? email;

  final String id;
  final String phone;
  final String? name;
  final String? bloodType;
  final List<String> allergies;
  final String locale;
}

class Department {
  Department({required this.id, required this.slug, required this.name, required this.doctorCount});

  factory Department.fromJson(Map<String, dynamic> j) => Department(
        id: j['id'] as String,
        slug: j['slug'] as String,
        name: j['name'] as String,
        doctorCount: j['doctorCount'] as int? ?? 0,
      );

  final String id;
  final String slug;
  final String name;
  final int doctorCount;
}

class Doctor {
  Doctor({required this.id, required this.name, required this.department, required this.hospital, required this.fee, required this.rating, this.room, this.hospitalAddress, this.bio});

  factory Doctor.fromJson(Map<String, dynamic> j) => Doctor(
        id: j['id'] as String,
        name: j['name'] as String,
        department: (j['department'] as Map<String, dynamic>?)?['nameMn'] as String? ?? '',
        hospital: (j['hospital'] as Map<String, dynamic>?)?['name'] as String? ?? '',
        hospitalAddress: (j['hospital'] as Map<String, dynamic>?)?['address'] as String?,
        fee: j['fee'] as int? ?? 0,
        rating: (j['rating'] as num? ?? 0).toDouble(),
        room: j['room'] as String?,
        bio: j['bio'] as String?,
      );

  final String id;
  final String name;
  final String department;
  final String hospital;
  final String? hospitalAddress;
  final String? bio;
  final int fee;
  final double rating;
  final String? room;
}

class Slot {
  Slot(this.startsAt, this.endsAt);

  factory Slot.fromJson(Map<String, dynamic> j) => Slot(_date(j['startsAt']), _date(j['endsAt']));

  final DateTime startsAt;
  final DateTime endsAt;
}

class Appointment {
  Appointment({required this.id, required this.startsAt, required this.status, required this.doctorId, this.doctorName, this.reason, this.doctor, this.calendarToken, this.price});

  factory Appointment.fromJson(Map<String, dynamic> j) {
    final d = j['doctor'] as Map<String, dynamic>?;
    return Appointment(
      id: j['id'] as String,
      startsAt: _date(j['startsAt']),
      status: j['status'] as String,
      doctorId: j['doctorId'] as String,
      doctorName: d?['name'] as String?,
      reason: j['reason'] as String?,
      doctor: d == null ? null : Doctor.fromJson(d),
      calendarToken: j['calendarToken'] as String?,
      price: (j['price'] as num?)?.toInt(),
    );
  }

  /// Эмчийн дэлгэрэнгүй (тасаг, өрөө, эмнэлэг)
  final Doctor? doctor;

  final String id;
  final DateTime startsAt;

  /// PENDING | CONFIRMED | ARRIVED | COMPLETED | CANCELLED | NO_SHOW
  final String status;
  final String doctorId;
  final String? doctorName;
  final String? reason;

  /// "Хуанлид нэмэх" холбоосын түлхүүр
  final String? calendarToken;

  /// Төлөх дүн (багц бол багцын үнэ)
  final int? price;
}

/// AI үнэлгээний асуулт
class TriageQuestion {
  TriageQuestion({required this.id, required this.type, required this.text, this.options = const [], this.min, this.max});

  factory TriageQuestion.fromJson(Map<String, dynamic> j) => TriageQuestion(
        id: j['id'] as String,
        type: j['type'] as String,
        text: (j['text'] as Map<String, dynamic>).cast<String, String>(),
        options: (j['options'] as List? ?? const []).cast<Map<String, dynamic>>(),
        min: j['min'] as int?,
        max: j['max'] as int?,
      );

  final String id;

  /// text | single | multi | scale
  final String type;

  /// {'mn': '...', 'en': '...'}
  final Map<String, String> text;

  /// [{'value': 'head', 'mn': 'Толгой', 'en': 'Head'}]
  final List<Map<String, dynamic>> options;
  final int? min;
  final int? max;
}

class TriageProgress {
  TriageProgress(this.current, this.total, this.remaining);

  factory TriageProgress.fromJson(Map<String, dynamic> j) =>
      TriageProgress(j['current'] as int, j['total'] as int, j['remaining'] as int);

  final int current;
  final int total;
  final int remaining;
}

/// Эмийн өдрийн хуваарийн нэг тун (4.2 Эм · өнөөдөр)
class MedDose {
  MedDose({required this.medicationId, required this.name, required this.time, required this.scheduledAt, required this.period, required this.status, this.strength});

  factory MedDose.fromJson(Map<String, dynamic> j) => MedDose(
        medicationId: j['medicationId'] as String,
        name: j['name'] as String,
        strength: j['strength'] as String?,
        time: j['time'] as String,
        scheduledAt: _date(j['scheduledAt']),
        period: j['period'] as String,
        status: j['status'] as String,
      );

  final String medicationId;
  final String name;
  final String? strength;
  final String time;
  final DateTime scheduledAt;

  /// morning | afternoon | evening
  final String period;

  /// TO_TAKE | TAKEN | SKIPPED
  final String status;
}

class GlucoseReading {
  GlucoseReading({required this.value, required this.level, required this.takenAt, required this.source});

  factory GlucoseReading.fromJson(Map<String, dynamic> j) => GlucoseReading(
        value: (j['value'] as num).toDouble(),
        level: j['level'] as String,
        takenAt: _date(j['takenAt']),
        source: j['source'] as String,
      );

  final double value;

  /// LOW | NORMAL | HIGH
  final String level;
  final DateTime takenAt;

  /// NFC | MANUAL
  final String source;
}

/// Гэр бүлийн гишүүн (5.3)
class FamilyMember {
  FamilyMember({required this.id, required this.name, required this.relation, this.registerNo});

  factory FamilyMember.fromJson(Map<String, dynamic> j) => FamilyMember(
        id: j['id'] as String,
        name: j['name'] as String,
        relation: j['relation'] as String,
        registerNo: j['registerNo'] as String?,
      );

  final String id;
  final String name;
  final String relation;
  final String? registerNo;

  String get initials => name.split(' ').where((s) => s.isNotEmpty).take(2).map((s) => s[0]).join();
}

/// AI үнэлгээний эцсийн дүн
class TriageResult {
  TriageResult({required this.urgency, required this.specialty, required this.reasons, this.ai});

  factory TriageResult.fromJson(Map<String, dynamic> j) => TriageResult(
        urgency: j['urgency'] as String,
        specialty: j['specialty'] as String,
        reasons: (j['reasons'] as List? ?? const []).cast<String>(),
        ai: j['ai'] == null ? null : AiAdvice.fromJson(j['ai'] as Map<String, dynamic>),
      );

  /// AI-н тайлбар, зөвлөгөө. AI ажиллаагүй бол null (дүрмийн үнэлгээ хэвээр)
  final AiAdvice? ai;

  /// EMERGENCY | TODAY | SOON | SELF_CARE
  final String urgency;
  final String specialty;
  final List<String> reasons;
}

/// Эм (4.2b Миний эмүүд)
class Medication {
  Medication({required this.id, required this.name, required this.form, this.strength, this.times = const [], this.startDate, this.endDate, this.shape, this.color});

  factory Medication.fromJson(Map<String, dynamic> j) => Medication(
        id: j['id'] as String,
        name: j['name'] as String,
        form: j['form'] as String? ?? 'TABLET',
        strength: j['strength'] as String?,
        times: (j['times'] as List? ?? const []).cast<String>(),
        startDate: j['startDate'] == null ? null : _date(j['startDate']),
        endDate: j['endDate'] == null ? null : _date(j['endDate']),
        shape: j['shape'] as String?,
        color: j['color'] as String?,
      );

  final String id;
  final String name;

  /// TABLET | CAPSULE | LIQUID | INJECTION | DROPS | OINTMENT
  final String form;
  final String? strength;

  /// ['08:00', '13:00']
  final List<String> times;
  final DateTime? startDate;
  final DateTime? endDate;

  /// round | capsule | oval | liquid
  final String? shape;
  final String? color;

  bool get finished => endDate != null && endDate!.isBefore(DateTime.now());
}

/// Дууссан AI үнэлгээ (4.4 Өвчний түүх)
class PastAssessment {
  const PastAssessment({required this.id, this.urgency, this.specialty, required this.completedAt});

  factory PastAssessment.fromJson(Map<String, dynamic> j) => PastAssessment(
        id: j['id'] as String,
        urgency: j['urgency'] as String?,
        specialty: j['specialty'] as String?,
        completedAt: _date(j['completedAt']),
      );

  final String id;
  final String? urgency;
  final String? specialty;
  final DateTime completedAt;
}

/// Мэдэгдэл (1.3). kind: APPOINTMENT | MEDICATION | CANCELLED
class AppNotification {
  const AppNotification({required this.id, required this.kind, required this.at, required this.title, required this.body, required this.link});

  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
        id: j['id'] as String,
        kind: j['kind'] as String,
        at: _date(j['at']),
        title: j['title'] as String,
        body: j['body'] as String,
        link: j['link'] as String,
      );

  final String id;
  final String kind;
  final DateTime at;
  final String title;
  final String body;
  final String link;
}

/// AI-н зөвлөгөө (2.5-2.8 үр дүн)
class AiAdvice {
  const AiAdvice({required this.summary, required this.advice, required this.seeDoctorIf});

  factory AiAdvice.fromJson(Map<String, dynamic> j) => AiAdvice(
        summary: j['summary'] as String? ?? '',
        advice: (j['advice'] as List? ?? const []).cast<String>(),
        seeDoctorIf: (j['seeDoctorIf'] as List? ?? const []).cast<String>(),
      );

  final String summary;
  final List<String> advice;
  final List<String> seeDoctorIf;
}

/// QPay-ийн банкны апп (khanbank://... холбоос, лого)
class BankLink {
  const BankLink({required this.name, required this.link, this.logo});

  factory BankLink.fromJson(Map<String, dynamic> j) => BankLink(
        name: (j['description'] as String?)?.isNotEmpty == true ? j['description'] as String : j['name'] as String? ?? '',
        link: j['link'] as String,
        logo: j['logo'] as String?,
      );

  final String name;
  final String link;
  final String? logo;
}

/// 3.10 Төлбөрийн нэхэмжлэл
class PaymentInfo {
  const PaymentInfo({required this.status, required this.amount, this.expiresAt, this.test = false, this.qrImage, this.code, this.links = const []});

  factory PaymentInfo.fromJson(Map<String, dynamic> j) => PaymentInfo(
        status: j['status'] as String,
        amount: (j['amount'] as num?)?.toInt() ?? 0,
        expiresAt: j['expiresAt'] == null ? null : _date(j['expiresAt']),
        test: j['test'] as bool? ?? false,
        qrImage: j['qrImage'] as String?,
        code: j['code'] as String?,
        links: (j['links'] as List? ?? const []).map((e) => BankLink.fromJson(e as Map<String, dynamic>)).toList(),
      );

  /// UNPAID | PAID | EXPIRED
  final String status;
  final int amount;
  final DateTime? expiresAt;
  final bool test;

  /// base64 PNG
  final String? qrImage;
  final String? code;
  final List<BankLink> links;
}

/// Багц үйлчилгээ (Нүүр -> Багцууд)
class CarePackage {
  const CarePackage({required this.id, required this.name, required this.description, required this.price, required this.departmentSlug, this.items = const []});

  factory CarePackage.fromJson(Map<String, dynamic> j) => CarePackage(
        id: j['id'] as String,
        name: j['name'] as String,
        description: j['description'] as String? ?? '',
        price: (j['price'] as num).toInt(),
        departmentSlug: j['departmentSlug'] as String,
        items: (j['items'] as List? ?? const []).cast<String>(),
      );

  final String id;
  final String name;
  final String description;
  final int price;
  final String departmentSlug;
  final List<String> items;
}
