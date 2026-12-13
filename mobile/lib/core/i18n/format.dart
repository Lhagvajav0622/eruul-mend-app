import 'package:flutter/widgets.dart';

import '../state/app_state.dart';

/// Огноо, цаг, мөнгө харуулах туслах функцууд (хэлээс хамаарна).
///
/// ```dart
/// context.weekdayShort(d)  // «Пү» / «Thu»
/// context.dayLabel(d)      // «Пүрэв, 11/12» / «Thu, 11/12»
/// hhmm(d)                  // «14:00»
/// money(15000)             // «15,000₮»
/// ```
extension FormatX on BuildContext {
  bool get _en => AppScope.of(this).locale.languageCode == 'en';

  String weekdayShort(DateTime d) =>
      (_en ? const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'] : const ['Да', 'Мя', 'Лх', 'Пү', 'Ба', 'Бя', 'Ня'])[d.weekday - 1];

  String weekdayLong(DateTime d) => (_en
      ? const ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']
      : const ['Даваа', 'Мягмар', 'Лхагва', 'Пүрэв', 'Баасан', 'Бямба', 'Ням'])[d.weekday - 1];

  /// «Пүрэв, 11/12»
  String dayLabel(DateTime d) => '${weekdayLong(d)}, ${mmdd(d)}';

  /// «Пү, 11/12 · 14:00»
  String slotLabel(DateTime d) => '${weekdayShort(d)}, ${mmdd(d)} · ${hhmm(d)}';

  /// Өнөөдөр / Маргааш / 10 хоног
  String relativeDay(DateTime d) {
    final now = DateTime.now();
    final days = DateTime(d.year, d.month, d.day).difference(DateTime(now.year, now.month, now.day)).inDays;
    if (days == 0) return _en ? 'Today' : 'Өнөөдөр';
    if (days == 1) return _en ? 'Tomorrow' : 'Маргааш';
    if (days == -1) return _en ? 'Yesterday' : 'Өчигдөр';
    return days > 0 ? (_en ? 'In $days days' : '$days хоног') : mmdd(d);
  }
}

String two(int n) => n.toString().padLeft(2, '0');

/// «14:00»
String hhmm(DateTime d) => '${two(d.hour)}:${two(d.minute)}';

/// «11/12»
String mmdd(DateTime d) => '${two(d.month)}/${two(d.day)}';

/// «2026-12-14» (API-д)
String ymd(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';

/// «15,000₮»
String money(int amount) {
  final s = amount.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return '$b₮';
}

/// Нэрийн эхний үсгүүд: «Др. Бат-Эрдэнэ» → «БЭ»
String initialsOf(String name) {
  final clean = name.replaceAll(RegExp(r'^(Др\.|Dr\.)\s*'), '');
  final parts = clean.split(RegExp(r'[\s-]+')).where((s) => s.isNotEmpty).toList();
  return parts.take(2).map((s) => s[0].toUpperCase()).join();
}
