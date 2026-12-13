import 'package:flutter/foundation.dart';

/// Backend-ийн хаяг.
/// Ажиллуулахдаа: flutter run --dart-define=API_URL=http://10.0.2.2:3000
/// (Android эмулятор → компьютерийн localhost = 10.0.2.2, iOS simulator → localhost)
const String _apiUrl = String.fromEnvironment('API_URL');
const String apiBaseUrl = _apiUrl == '' ? 'http://10.0.2.2:3000' : _apiUrl;

/// Demo горим: backend-гүйгээр Figma-гийн жишээ өгөгдлөөр ажиллана (core/api/demo_backend.dart).
/// Chrome дээр API_URL өгөөгүй бол автоматаар асна. Гараар: --dart-define=DEMO=true
const bool demoMode = bool.fromEnvironment('DEMO', defaultValue: kIsWeb && _apiUrl == '');

/// Яаралтай тусламжийн дугаар
const String emergencyNumber = '103';
