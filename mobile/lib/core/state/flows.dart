import '../../data/models.dart';

/// Олон дэлгэцээр дамждаг түр өгөгдөл. Дэлгэц бүр энд бичиж, дараагийнх нь уншина.
///
/// Цаг захиалга (3.x): 3.3 эмч сонгоход `BookingDraft.instance.doctor = d`,
/// 3.5 цаг сонгоход `slot`, 3.9 шалтгаан г.м. Захиалга дуусахад `reset()`.
class BookingDraft {
  BookingDraft._();
  static final instance = BookingDraft._();

  Department? department;
  Doctor? doctor;
  Slot? slot;

  /// 3.9 «Үзүүлэх шалтгаан» сонголтууд + нэмэлт тайлбар
  final reasons = <String>{};
  String note = '';

  /// null бол өөртөө
  FamilyMember? member;

  /// AI үнэлгээнээс ирсэн бол
  String? assessmentId;
  String? aiSummary;

  /// 3.10 төлбөрийн дараа үүссэн захиалга
  Appointment? created;

  String get reasonText => [...reasons, if (note.trim().isNotEmpty) note.trim()].join(', ');

  void reset() {
    department = null;
    doctor = null;
    slot = null;
    reasons.clear();
    note = '';
    member = null;
    assessmentId = null;
    aiSummary = null;
    created = null;
  }
}

/// AI үнэлгээ (2.x): 2.3 эхлүүлээд асуулт бүрийн хариуг энд хадгална.
class TriageSession {
  TriageSession._();
  static final instance = TriageSession._();

  String? id;
  String? guestToken;
  TriageQuestion? question;
  TriageProgress? progress;
  TriageResult? result;

  /// Хэрэглэгчийн өгсөн хариултууд (2.6 «Яагаад ийм дүн?»-д харуулна)
  final answers = <String, Object>{};

  void reset() {
    id = null;
    guestToken = null;
    question = null;
    progress = null;
    result = null;
    answers.clear();
  }
}
