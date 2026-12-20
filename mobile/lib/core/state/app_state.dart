import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/repositories.dart';
import '../api/api_client.dart';
import '../i18n/strings.dart';
import '../theme/app_theme.dart';

/// Апп даяар хэрэгтэй төлөв: хэл, хүртээмж, нэвтрэлт.
/// Энгийн байлгахын тулд ChangeNotifier + InheritedNotifier ашигласан.
class AppState extends ChangeNotifier {
  AppState(this._prefs, this.strings)
      : _locale = Locale(_prefs.getString('locale') ?? 'mn'),
        _textSize = TextSizeOption.values[_prefs.getInt('textSize') ?? 0],
        _highContrast = _prefs.getBool('highContrast') ?? false,
        _readAloud = _prefs.getBool('readAloud') ?? false,
        _simpleMode = _prefs.getBool('simpleMode') ?? false,
        _token = _prefs.getString('token'),
        _onboardingSeen = _prefs.getBool('onboardingSeen') ?? false {
    api = Api(ApiClient(tokenProvider: () => _token, localeProvider: () => _locale.languageCode));
  }

  /// Backend API. Жишээ: `AppScope.read(context).api.doctors()`
  late final Api api;

  final SharedPreferences _prefs;
  final AppStrings strings;

  Locale _locale;
  TextSizeOption _textSize;
  bool _highContrast;
  bool _readAloud;
  bool _simpleMode;
  String? _token;
  bool _onboardingSeen;

  Locale get locale => _locale;
  TextSizeOption get textSize => _textSize;
  bool get highContrast => _highContrast;
  bool get readAloud => _readAloud;

  /// Энгийн горим: нүүрт цөөн, том товч, доод цэсгүй
  bool get simpleMode => _simpleMode;
  String? get token => _token;
  bool get isSignedIn => _token != null;
  bool get onboardingSeen => _onboardingSeen;

  void setLocale(String code) {
    _locale = Locale(code);
    _prefs.setString('locale', code);
    notifyListeners();
  }

  void setTextSize(TextSizeOption v) {
    _textSize = v;
    _prefs.setInt('textSize', v.index);
    notifyListeners();
  }

  void setHighContrast(bool v) {
    _highContrast = v;
    _prefs.setBool('highContrast', v);
    notifyListeners();
  }

  void setReadAloud(bool v) {
    _readAloud = v;
    _prefs.setBool('readAloud', v);
    notifyListeners();
  }

  void setSimpleMode(bool v) {
    _simpleMode = v;
    _prefs.setBool('simpleMode', v);
    notifyListeners();
  }

  /// Онбординг дууссан/алгассан: дахин харуулахгүй
  void finishOnboarding() {
    _onboardingSeen = true;
    _prefs.setBool('onboardingSeen', true);
    notifyListeners();
  }

  /// Онбордингийн OB.3-т сонгосон "Хэнд зориулж" (myself, child, elderly, chronic)
  Set<String> get audience => (_prefs.getStringList('audience') ?? const []).toSet();

  void setAudience(Set<String> v) {
    _prefs.setStringList('audience', v.toList());
    notifyListeners();
  }

  /// Мэдэгдлийн тохиргоо (төхөөрөмж дээр хадгална)
  bool notifOn(String key) => _prefs.getBool('notif.$key') ?? true;
  String get notifChannel => _prefs.getString('notif.channel') ?? 'in_app';

  void saveNotifSettings(Map<String, bool> on, String channel) {
    on.forEach((k, v) => _prefs.setBool('notif.$k', v));
    _prefs.setString('notif.channel', channel);
    notifyListeners();
  }

  /// Нэвтэрсэн хэрэглэгчийн нэр (нүүр, цэсэнд)
  String? get userName => _prefs.getString('userName');

  void setUserName(String? v) {
    if (v == null || v.isEmpty) {
      _prefs.remove('userName');
    } else {
      _prefs.setString('userName', v);
    }
    notifyListeners();
  }

  void signIn(String token) {
    _token = token;
    _prefs.setString('token', token);
    notifyListeners();
  }

  void signOut() {
    _token = null;
    _prefs.remove('token');
    _prefs.remove('userName');
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// Rebuild хийлгэхгүйгээр унших (товч дарах үед гэх мэт)
  static AppState read(BuildContext context) => context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
