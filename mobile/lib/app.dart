import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/state/app_state.dart';
import 'core/theme/app_theme.dart';
import 'router.dart';

class EruulMendApp extends StatefulWidget {
  const EruulMendApp({super.key, required this.state});

  final AppState state;

  @override
  State<EruulMendApp> createState() => _EruulMendAppState();
}

class _EruulMendAppState extends State<EruulMendApp> {
  late final GoRouter _router = buildRouter(widget.state);

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: widget.state,
      child: ListenableBuilder(
        listenable: widget.state,
        builder: (context, _) {
          final s = widget.state;
          return MaterialApp.router(
            title: 'Эрүүл мэнд',
            debugShowCheckedModeBanner: false,
            routerConfig: _router,
            locale: s.locale,
            supportedLocales: const [Locale('mn'), Locale('en')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            theme: buildTheme(Brightness.light, highContrast: s.highContrast),
            darkTheme: buildTheme(Brightness.dark, highContrast: s.highContrast),
            // Figma Hi-Fi цайвар. «Өндөр ялгарал» асаавал хар дэвсгэр (OB.4, 5.7).
            themeMode: s.highContrast ? ThemeMode.dark : ThemeMode.light,
            // Хэрэглэгчийн сонгосон үсгийн хэмжээ (утасны тохиргоотой үржигдэнэ)
            builder: (context, child) {
              final mq = MediaQuery.of(context);
              return MediaQuery(
                data: mq.copyWith(textScaler: TextScaler.linear(mq.textScaler.scale(1) * s.textSize.scale)),
                child: child!,
              );
            },
          );
        },
      ),
    );
  }
}
