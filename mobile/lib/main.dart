import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/i18n/strings.dart';
import 'core/state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // push хийсэн дэлгэц бүр хөтчийн түүхэнд орно: буцахад яг өмнөх дэлгэц рүү очно
  GoRouter.optionURLReflectsImperativeAPIs = true;
  final prefs = await SharedPreferences.getInstance();
  final strings = await AppStrings.load();
  runApp(EruulMendApp(state: AppState(prefs, strings)));
}
