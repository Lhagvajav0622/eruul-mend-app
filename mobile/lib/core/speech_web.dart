import 'dart:async';
import 'dart:js_interop';

@JS('emDevice.location')
external void _location(JSFunction onDone);
@JS('emDevice.pickImage')
external void _pickImage(JSFunction onDone);
@JS('emDevice.notifications')
external void _notifications(JSFunction onDone);

@JS('emSpeech.canSpeak')
external JSBoolean _canSpeak();
@JS('emSpeech.canRecord')
external JSBoolean _canRecord();
@JS('emSpeech.speak')
external void _speak(JSString text, JSString lang, JSFunction onEnd);
@JS('emSpeech.stop')
external void _stop();
@JS('emSpeech.startRecording')
external void _startRecording(JSFunction onError);
@JS('emSpeech.stopRecording')
external void _stopRecording(JSFunction onDone);

/// Хөтчийн дуу (web/index.html -> window.emSpeech)
class Speech {
  static bool get canSpeak {
    try {
      return _canSpeak().toDart;
    } catch (_) {
      return false;
    }
  }

  static bool get canRecord {
    try {
      return _canRecord().toDart;
    } catch (_) {
      return false;
    }
  }

  /// Уншиж дуусахад Future дуусна
  static Future<void> speak(String text, String lang) {
    final done = Completer<void>();
    try {
      _speak(text.toJS, lang.toJS, (() => done.isCompleted ? null : done.complete()).toJS);
    } catch (_) {
      done.complete();
    }
    return done.future;
  }

  static void stop() {
    try {
      _stop();
    } catch (_) {}
  }

  /// Микрофоны зөвшөөрөл асууж бичиж эхэлнэ. Алдаа гарвал алдааны нэр, амжилттай бол null
  static Future<String?> startRecording() async {
    final err = Completer<String?>();
    try {
      _startRecording(((JSString e) {
        if (!err.isCompleted) err.complete(e.toDart);
      }).toJS);
    } catch (e) {
      return '$e';
    }
    // Зөвшөөрлийн алдаа ихэвчлэн шууд ирнэ; ирэхгүй бол бичиж эхэлсэн гэж үзнэ
    return err.future.timeout(const Duration(milliseconds: 1500), onTimeout: () => null);
  }

  static Future<({String base64, String mimeType})> stopRecording() {
    final done = Completer<({String base64, String mimeType})>();
    try {
      _stopRecording(((JSString b64, JSString type) {
        done.complete((base64: b64.toDart, mimeType: type.toDart));
      }).toJS);
    } catch (_) {
      done.complete((base64: '', mimeType: ''));
    }
    return done.future;
  }
}

/// Байршил, мэдэгдэл (web/index.html -> window.emDevice)
class Device {
  /// Хэрэглэгч зөвшөөрөөгүй, эсвэл олдохгүй бол null
  static Future<({double lat, double lng})?> location() {
    final done = Completer<({double lat, double lng})?>();
    try {
      _location(((JSNumber lat, JSNumber lng, JSString err) {
        done.complete(err.toDart.isEmpty ? (lat: lat.toDartDouble, lng: lng.toDartDouble) : null);
      }).toJS);
    } catch (_) {
      done.complete(null);
    }
    return done.future.timeout(const Duration(seconds: 20), onTimeout: () => null);
  }

  /// Камер эсвэл зургийн сангаас зураг (base64 JPEG). Болиулсан бол null
  static Future<({String base64, String mimeType})?> pickImage() {
    final done = Completer<({String base64, String mimeType})?>();
    try {
      _pickImage(((JSString b, JSString m, JSString err) {
        if (!done.isCompleted) done.complete(err.toDart.isEmpty ? (base64: b.toDart, mimeType: m.toDart) : null);
      }).toJS);
    } catch (_) {
      done.complete(null);
    }
    return done.future;
  }

  static bool get canPickImage => true;

  static Future<String> requestNotifications() {
    final done = Completer<String>();
    try {
      _notifications(((JSString r) => done.complete(r.toDart)).toJS);
    } catch (_) {
      done.complete('unsupported');
    }
    return done.future.timeout(const Duration(seconds: 30), onTimeout: () => 'default');
  }
}
