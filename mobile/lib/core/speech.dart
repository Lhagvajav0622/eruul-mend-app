// Дуу: чангаар унших ба микрофоноор ярих. Вэб дээр хөтчийн API (web/index.html дахь emSpeech),
// бусад платформд одоогоор ажиллахгүй (дараа нь flutter_tts / record package нэмнэ).
export 'speech_stub.dart' if (dart.library.js_interop) 'speech_web.dart';
