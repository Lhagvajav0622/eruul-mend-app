import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../state/app_state.dart';

/// Апп-ын текстүүд. Figma-гийн Language variable-тай ижил key-тэй (assets/i18n/mn.json, en.json).
///
/// Ашиглах: `Text(context.t('check_symptoms'))`
/// Шинэ текст нэмэх: i18n/mn.json, i18n/en.json-д ижил key нэмээд `node tokens/build.mjs`.
class AppStrings {
  AppStrings._(this._mn, this._en);

  final Map<String, String> _mn;
  final Map<String, String> _en;

  static Future<AppStrings> load() async {
    Future<Map<String, String>> read(String lang) async {
      final raw = await rootBundle.loadString('assets/i18n/$lang.json');
      return (jsonDecode(raw) as Map<String, dynamic>).map((k, v) => MapEntry(k, v as String));
    }

    return AppStrings._(await read('mn'), await read('en'));
  }

  String get(String key, String lang) => (lang == 'en' ? _en[key] : _mn[key]) ?? _mn[key] ?? key;
}

extension StringsX on BuildContext {
  /// Тухайн хэлээр текст буцаана. Key олдохгүй бол key-г өөрийг нь харуулна (алдааг хурдан олохын тулд).
  String t(String key) {
    final state = AppScope.of(this);
    return state.strings.get(key, state.locale.languageCode);
  }

  /// Figma-гийн жишээ утгатай текстэд жинхэнэ утга оруулах.
  /// Жишээ: `context.tr('resend_in_0_42', {'0:42': '0:$sec'})`
  ///        `context.tr('we_sent_a_6_digit_code_to_976_8811_2233', {'8811 2233': phone})`
  String tr(String key, Map<String, String> replace) {
    var text = t(key);
    replace.forEach((from, to) => text = text.replaceAll(from, to));
    return text;
  }
}
