import 'dart:async';

/// Вэб биш платформд (тест, VM) хоосон хэрэгжүүлэлт
class Speech {
  static bool get canSpeak => false;
  static bool get canRecord => false;
  static Future<void> speak(String text, String lang) async {}
  static void stop() {}
  static Future<String?> startRecording() async => 'unsupported';
  static Future<({String base64, String mimeType})> stopRecording() async => (base64: '', mimeType: '');
}

/// Байршил, мэдэгдэл (вэб бишд байхгүй)
class Device {
  static Future<({double lat, double lng})?> location() async => null;
  static Future<String> requestNotifications() async => 'unsupported';
  static Future<({String base64, String mimeType})?> pickImage() async => null;
  static bool get canPickImage => false;
}
