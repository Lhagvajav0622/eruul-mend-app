/// Backend-ийн хаяг.
/// Ажиллуулахдаа: flutter run --dart-define=API_URL=http://10.0.2.2:3000
/// (Android эмулятор → компьютерийн localhost = 10.0.2.2, iOS simulator → localhost)
const String apiBaseUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:3000');

/// Яаралтай тусламжийн дугаар
const String emergencyNumber = '103';
