# mobile - Flutter апп

```
lib/
  main.dart, app.dart        Апп эхлэх, theme, хэл, үсгийн хэмжээ
  router.dart                Бүх дэлгэцийн зам. TodoScreen-ийг өөрийн дэлгэцээр солино
  core/
    config.dart              API_URL, 103
    theme/                   Tead токен (tokens.g.dart - гараар засахгүй), ThemeData
    i18n/strings.dart        context.t('key')
    state/app_state.dart     Хэл, хүртээмж, token, api
    api/api_client.dart      HTTP + алдаа (ApiException)
  data/
    models.dart              Backend JSON -> Dart
    repositories.dart        Бүх API дуудлага: AppScope.read(context).api.doctors()
  widgets/                   Tead компонентууд: TeadButton, TeadInput, TopBar, SectionHeader,
                             TeadListItem, FloatingTabBar, SosHandle (103), TodoScreen
  features/
    onboarding/login_screen.dart   ✅ Бүрэн ажилладаг жишээ (утас -> код -> нэвтрэх)
    home/home_screen.dart          ✅ Жишээ (API-аас widget уншина)
    common/shell.dart              Tab bar + 103 handle
    ai/ booking/ health/ profile/  ← багийнхан энд дэлгэцээ нэмнэ
```

## Шинэ дэлгэц нэмэх

1. `features/<хэсэг>/screen_3_5_time.dart` үүсгэнэ. `login_screen.dart`-ийг жишээ болгоно.
2. `router.dart`-д `_todo('/book/time', '3.5', ...)` мөрийг `GoRoute(path: '/book/time', builder: (_, __) => const Screen35Time())` болгоно.
3. Текст: `assets/i18n/mn.json`-оос key хайна (Figma-д байгаа текст бүр бий). Байхгүй бол `../i18n/mn.json`, `en.json`-д нэмээд `node tokens/build.mjs`.
4. Шалгах: том үсэг (Профайл -> Хүртээмж), TalkBack/VoiceOver, харанхуй горим.
