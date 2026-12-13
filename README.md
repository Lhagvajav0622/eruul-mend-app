# Эрүүл мэнд - Frontend

| Хавтас | Юу | Технологи |
|---|---|---|
| `mobile/` | Өвчтөний гар утасны апп | Flutter 3.50 (stable) |
| `admin/` | Эмнэлгийн веб самбар | Next.js 15 |
| `tokens/` | Tead design system-ийн өнгө, үсэг (Figma-аас) | `node tokens/build.mjs` |
| `i18n/` | Монгол / англи текст (Figma Language variable) | JSON |

Backend: [github.com/Lhagvajav0622/eruul-mend](https://github.com/Lhagvajav0622/eruul-mend)

## Эхлүүлэх

```bash
git clone https://github.com/Lhagvajav0622/eruul-mend-app.git
cd eruul-mend-app
```

### Backend (локал)
Тусдаа хавтсанд backend-ээ clone хийгээд README-ийнх нь дагуу `npm run dev` (http://localhost:3000).

### Mobile
```bash
cd mobile
flutter create . --platforms=android,ios,web --org mn.eruulmend --project-name eruul_mend   # зөвхөн анх удаа
flutter pub get
flutter run -d chrome                                       # backend-гүй, жишээ өгөгдлөөр (demo горим)
flutter run --dart-define=API_URL=http://10.0.2.2:3000      # Android эмулятор + локал backend
# iOS simulator: --dart-define=API_URL=http://localhost:3000
```
Chrome дээр `API_URL` өгөөгүй бол апп **demo горимд** ажиллана (`lib/core/api/demo_backend.dart`): нэвтрэх код `472910`.
Android дээр `http://` ажиллуулахын тулд `android/app/src/main/AndroidManifest.xml`-ийн `<application>`-д `android:usesCleartextTraffic="true"` нэмнэ (зөвхөн хөгжүүлэлтэд).

### Admin
```bash
cd admin
cp .env.example .env.local    # backend-гүй туршихад NEXT_PUBLIC_DEMO="1"
npm install
npm run dev        # http://localhost:3001
```
Туршилтын админ: утас `99119911`, код нь dev горимд дэлгэц дээр гарна.

## Дүрэм

- Өнгө, үсэг, зайг **зөвхөн** токеноос: Flutter `context.colors.bgBrand`, `TeadText.bodyMedium`; вэб `var(--bg-brand)`, `.t-body-medium`. Hex бичихгүй.
- Текстийг **зөвхөн** `i18n/*.json`-оос: Flutter `context.t('check_symptoms')`, вэб `t("check_symptoms")`.
- `tokens.g.dart`, `tokens.css`, `mobile/assets/i18n`, `admin/src/i18n`-ийг гараар засахгүй - `tokens/` эсвэл `i18n/`-ийг засаад `node tokens/build.mjs`.
- Дэлгэц бүр `mobile/lib/features/<хэсэг>/` дотор өөрийн файлтай, файлын дээд мөрөнд Figma-гийн дугаар бий. Хүн бүр зөвхөн өөрийн файлыг солино; `router.dart`-ийг өөрчлөх шаардлагагүй.
- Дэлгэцийн эхэнд ганц мөр: `import '../../ui.dart';` - Flutter, go_router, Tead өнгө/үсэг, `context.t`, API, бүх Tead widget (`TeadPage`, `TeadButton`, `TeadListItem`, `UrgencyCard` …) орсон.
- `main` руу шууд push хийхгүй - branch -> Pull Request -> review.

Бүрэн заавар, хэн юу хийх: багийн "Frontend заавар" баримт.
