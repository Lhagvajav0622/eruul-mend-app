import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/models.dart';
import 'config.dart';

/// Газрын зураг: iPhone дээр Apple Maps, бусад үед Google Maps (апп байвал апп-аар нээгдэнэ)
Future<bool> openMap(String name, String? address) {
  final q = [name, address, 'Улаанбаатар'].whereType<String>().where((s) => s.trim().isNotEmpty).join(', ');
  final ios = defaultTargetPlatform == TargetPlatform.iOS || defaultTargetPlatform == TargetPlatform.macOS;
  final uri = ios
      ? Uri.https('maps.apple.com', '/', {'q': q})
      : Uri.https('www.google.com', '/maps/search/', {'api': '1', 'query': q});
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Хуанлид нэмэх: backend-ийн .ics файлыг нээнэ, утас "Хуанлид нэмэх" цонх гаргана.
/// Demo горимд (backend-гүй) Google Calendar-ийн холбоос.
Future<bool> addToCalendar(Appointment a) {
  if (!demoMode && a.calendarToken != null) {
    return launchUrl(Uri.parse('$apiBaseUrl/api/appointments/${a.id}/ics?t=${a.calendarToken}'), mode: LaunchMode.externalApplication);
  }
  String stamp(DateTime d) => d.toUtc().toIso8601String().replaceAll(RegExp(r'[-:]'), '').split('.').first + 'Z';
  final d = a.doctor;
  final uri = Uri.https('calendar.google.com', '/calendar/render', {
    'action': 'TEMPLATE',
    'text': 'Эмчийн үзлэг: ${a.doctorName ?? d?.name ?? ''}',
    'dates': '${stamp(a.startsAt)}/${stamp(a.startsAt.add(const Duration(minutes: 20)))}',
    'location': [d?.hospital, d?.room].whereType<String>().join(', '),
  });
  return launchUrl(uri, mode: LaunchMode.externalApplication);
}

/// Утас руу залгах
Future<bool> callPhone(String phone) => launchUrl(Uri.parse('tel:${phone.replaceAll(' ', '')}'));
