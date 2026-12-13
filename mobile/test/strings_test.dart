import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mn, en текстүүд ижил key-тэй', () {
    final mn = jsonDecode(File('assets/i18n/mn.json').readAsStringSync()) as Map<String, dynamic>;
    final en = jsonDecode(File('assets/i18n/en.json').readAsStringSync()) as Map<String, dynamic>;
    expect(mn.keys.toSet(), en.keys.toSet());
  });
}
