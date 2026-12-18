import '../core/api/api_client.dart';
import 'models.dart';

/// Backend API-н бүх дуудлага нэг дор. Дэлгэц бүр эндээс дуудна.
/// API-н дэлгэрэнгүй: backend repo-гийн README.
class Api {
  Api(this._c);

  final ApiClient _c;

  // ---------- Нэвтрэх (0.x / OB) ----------
  /// Код илгээх. Хөгжүүлэлтийн үед хариунд `devCode` ирнэ.
  Future<Map<String, dynamic>> requestOtp(String phone) async {
    final j = await _c.post('/api/auth/otp/request', {'phone': phone}) as Map<String, dynamic>;
    lastDevCode = j['devCode'] as String?;
    return j;
  }

  /// SMS үйлчилгээ холбогдоогүй үед backend кодыг хариунд буцаана (OTP_DEV_MODE)
  String? lastDevCode;

  /// Код шалгах -> token буцаана
  Future<({String token, User user, bool isNew})> verifyOtp(String phone, String code) async {
    final j = await _c.post('/api/auth/otp/verify', {'phone': phone, 'code': code}) as Map<String, dynamic>;
    return (token: j['token'] as String, user: User.fromJson(j['user'] as Map<String, dynamic>), isNew: j['isNew'] as bool);
  }

  // ---------- Профайл (5.x) ----------
  Future<User> me() async => User.fromJson(await _c.get('/api/me') as Map<String, dynamic>);

  Future<User> updateMe(Map<String, dynamic> patch) async => User.fromJson(await _c.patch('/api/me', patch) as Map<String, dynamic>);

  /// Гэр бүлийн гишүүд (5.3, 3.9b)
  Future<List<FamilyMember>> family() async =>
      (await _c.get('/api/me/family') as List).map((e) => FamilyMember.fromJson(e as Map<String, dynamic>)).toList();

  Future<FamilyMember> updateFamilyMember(String id, {required String name, required String relation, String? registerNo}) async =>
      FamilyMember.fromJson(await _c.patch('/api/me/family/$id', {
        'name': name,
        'relation': relation,
        if (registerNo != null) 'registerNo': registerNo,
      }) as Map<String, dynamic>);

  /// Эмнэлгийн нэр, хаяг, утас
  Future<Map<String, dynamic>?> hospital() async => await _c.get('/api/hospital') as Map<String, dynamic>?;

  Future<void> deleteFamilyMember(String id) => _c.delete('/api/me/family/$id');

  Future<void> deleteMedication(String id) => _c.delete('/api/medications/$id');

  Future<FamilyMember> addFamilyMember({required String name, required String relation, String? registerNo}) async =>
      FamilyMember.fromJson(await _c.post('/api/me/family', {
        'name': name,
        'relation': relation,
        if (registerNo != null) 'registerNo': registerNo,
      }) as Map<String, dynamic>);

  // ---------- AI үнэлгээ (2.x) ----------
  /// Буцаах: id, guestToken, question, progress
  Future<Map<String, dynamic>> startTriage() async => await _c.post('/api/triage') as Map<String, dynamic>;

  /// Буцаах: {question, progress} эсвэл {result: {urgency, specialty, reasons}, progress}
  Future<Map<String, dynamic>> answerTriage(String id, String questionId, Object value, {String? guestToken}) async =>
      await _c.post('/api/triage/$id/answer', {'questionId': questionId, 'value': value, if (guestToken != null) 'guestToken': guestToken})
          as Map<String, dynamic>;

  /// 2.3 AI-тай чөлөөтэй ярилцах. messages: [{role: user|assistant, content}]
  /// Буцаах: {reply} эсвэл {reply, question, progress} эсвэл {reply, result, progress} эсвэл {mode: fallback, question, progress}
  Future<Map<String, dynamic>> chatTriage(String id, List<Map<String, String>> messages, {String? guestToken}) async =>
      await _c.post('/api/triage/$id/chat', {'messages': messages, if (guestToken != null) 'guestToken': guestToken}) as Map<String, dynamic>;

  /// 2.12 Дуут горим: бичсэн дууг текст болгоно
  Future<String> transcribe(String base64Audio, String mimeType) async =>
      (await _c.post('/api/ai/transcribe', {'audio': base64Audio, 'mimeType': mimeType}) as Map<String, dynamic>)['text'] as String? ?? '';

  /// Эмийн хайрцаг, шошгоны зургаас нэр, тун, хэлбэр уншина (олдоогүй нь null)
  Future<Map<String, dynamic>> scanMedication(String base64Image, String mimeType) async =>
      await _c.post('/api/ai/med-scan', {'image': base64Image, 'mimeType': mimeType}) as Map<String, dynamic>;

  /// Зочноор хийсэн үнэлгээг нэвтэрсэн хэрэглэгчид холбох
  Future<void> claimTriage(String id, String guestToken) => _c.post('/api/triage/$id/claim', {'guestToken': guestToken});

  // ---------- Цаг захиалга (3.x) ----------
  Future<List<Department>> departments(String lang) async =>
      (await _c.get('/api/departments', query: {'lang': lang}) as List).map((e) => Department.fromJson(e as Map<String, dynamic>)).toList();

  Future<List<Doctor>> doctors({String? department, String? q}) async => (await _c.get('/api/doctors', query: {
        if (department != null) 'department': department,
        if (q != null) 'q': q,
      }) as List)
          .map((e) => Doctor.fromJson(e as Map<String, dynamic>))
          .toList();

  /// date: 2026-12-01
  Future<List<Slot>> slots(String doctorId, String date) async {
    final j = await _c.get('/api/doctors/$doctorId/slots', query: {'date': date}) as Map<String, dynamic>;
    return (j['slots'] as List).map((e) => Slot.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// Нүүрний багцууд
  Future<List<CarePackage>> packages() async =>
      (await _c.get('/api/packages') as List).map((e) => CarePackage.fromJson(e as Map<String, dynamic>)).toList();

  Future<Appointment> book({required String doctorId, required DateTime startsAt, String? reason, String? familyMemberId, String? assessmentId, String? packageId}) async =>
      Appointment.fromJson(await _c.post('/api/appointments', {
        'doctorId': doctorId,
        'startsAt': startsAt.toUtc().toIso8601String(),
        if (reason != null) 'reason': reason,
        if (familyMemberId != null) 'familyMemberId': familyMemberId,
        if (assessmentId != null) 'assessmentId': assessmentId,
        if (packageId != null) 'packageId': packageId,
      }) as Map<String, dynamic>);

  Future<List<Appointment>> myAppointments({bool past = false}) async =>
      (await _c.get('/api/appointments', query: {'scope': past ? 'past' : 'upcoming'}) as List)
          .map((e) => Appointment.fromJson(e as Map<String, dynamic>))
          .toList();

  Future<Appointment> appointment(String id) async => Appointment.fromJson(await _c.get('/api/appointments/$id') as Map<String, dynamic>);

  Future<void> cancelAppointment(String id) => _c.delete('/api/appointments/$id');

  /// 3.10 QPay нэхэмжлэл (байвал дахин ашиглана)
  Future<PaymentInfo> createPayment(String appointmentId) async =>
      PaymentInfo.fromJson(await _c.post('/api/appointments/$appointmentId/payment') as Map<String, dynamic>);

  /// Төлөгдсөн эсэх: UNPAID | PAID | EXPIRED
  Future<String> paymentStatus(String appointmentId) async =>
      (await _c.get('/api/appointments/$appointmentId/payment') as Map<String, dynamic>)['status'] as String;

  /// Туршилтын горимд төлөгдсөнд тооцох
  Future<void> testPay(String appointmentId) => _c.post('/api/appointments/$appointmentId/payment/test-pay');

  /// Цаг шилжүүлэх (3.17): шинэ цаг аваад хуучныг цуцална
  Future<Appointment> reschedule(Appointment old, DateTime startsAt) async {
    final created = await book(doctorId: old.doctorId, startsAt: startsAt, reason: old.reason);
    await cancelAppointment(old.id);
    return created;
  }

  // ---------- Эм (4.2-4.3) ----------
  Future<({int taken, int total, List<MedDose> doses})> medsToday([String? date]) async {
    final j = await _c.get('/api/medications/today', query: {if (date != null) 'date': date}) as Map<String, dynamic>;
    final doses = (j['groups'] as List)
        .expand((g) => (g as Map<String, dynamic>)['doses'] as List)
        .map((e) => MedDose.fromJson(e as Map<String, dynamic>))
        .toList();
    final s = j['summary'] as Map<String, dynamic>;
    return (taken: s['taken'] as int, total: s['total'] as int, doses: doses);
  }

  /// status: TAKEN | SKIPPED
  Future<void> logDose(MedDose dose, String status) =>
      _c.post('/api/medications/${dose.medicationId}/logs', {'scheduledAt': dose.scheduledAt.toUtc().toIso8601String(), 'status': status});

  /// Миний эмүүд (4.2b)
  Future<List<Medication>> medications() async =>
      (await _c.get('/api/medications') as List).map((e) => Medication.fromJson(e as Map<String, dynamic>)).toList();

  /// Эм нэмэх (4.3). Талбарууд: name, form, strength, times, asNeeded, endDate, shape, color, note, reminder
  Future<void> addMedication(Map<String, dynamic> med) => _c.post('/api/medications', med);

  // ---------- Сахар (4.7-4.8) ----------
  Future<List<GlucoseReading>> glucose({int hours = 8}) async {
    final j = await _c.get('/api/glucose', query: {'hours': '$hours'}) as Map<String, dynamic>;
    return (j['readings'] as List).map((e) => GlucoseReading.fromJson(e as Map<String, dynamic>)).toList();
  }

  /// source: NFC | MANUAL
  Future<GlucoseReading> addGlucose(double value, {String source = 'MANUAL', String? context}) async =>
      GlucoseReading.fromJson(await _c.post('/api/glucose', {'value': value, 'source': source, if (context != null) 'context': context}) as Map<String, dynamic>);

  // ---------- Түүх, мэдэгдэл (4.4, 1.3) ----------
  /// Өнгөрсөн үзлэгүүд ба дууссан AI үнэлгээнүүд
  Future<({List<Appointment> visits, List<PastAssessment> assessments})> history() async {
    final j = await _c.get('/api/me/history') as Map<String, dynamic>;
    return (
      visits: (j['visits'] as List).map((e) => Appointment.fromJson(e as Map<String, dynamic>)).toList(),
      assessments: (j['assessments'] as List).map((e) => PastAssessment.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }

  Future<List<AppNotification>> notifications() async =>
      (await _c.get('/api/notifications') as List).map((e) => AppNotification.fromJson(e as Map<String, dynamic>)).toList();
}
