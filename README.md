# Эрүүл мэнд — Frontend

| Хавтас | Юу | Технологи |
|---|---|---|
| `mobile/` | Өвчтөний гар утасны апп | Flutter 3.27+ |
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
flutter create . --platforms=android,ios --org mn.eruulmend --project-name eruul_mend   # зөвхөн анх удаа
flutter pub get
flutter run --dart-define=API_URL=http://10.0.2.2:3000     # Android эмулятор
# iOS simulator: --dart-define=API_URL=http://localhost:3000
```
Android дээр `http://` ажиллуулахын тулд `android/app/src/main/AndroidManifest.xml`-ийн `<application>`-д `android:usesCleartextTraffic="true"` нэмнэ (зөвхөн хөгжүүлэлтэд).

### Admin
```bash
cd admin
cp .env.example .env
npm install
npm run dev        # http://localhost:3001
```
Туршилтын админ: утас `99119911`, код нь dev горимд дэлгэц дээр гарна.

## Дүрэм

- Өнгө, үсэг, зайг **зөвхөн** токеноос: Flutter `context.colors.bgBrand`, `TeadText.bodyMedium`; вэб `var(--bg-brand)`, `.t-body-medium`. Hex бичихгүй.
- Текстийг **зөвхөн** `i18n/*.json`-оос: Flutter `context.t('check_symptoms')`, вэб `t("check_symptoms")`.
- `tokens.g.dart`, `tokens.css`, `mobile/assets/i18n`, `admin/src/i18n`-ийг гараар засахгүй — `tokens/` эсвэл `i18n/`-ийг засаад `node tokens/build.mjs`.
- Дэлгэцийн файлыг Figma-гийн дугаараар нэрлэнэ: `features/booking/screen_3_5_time.dart`.
- `main` руу шууд push хийхгүй — branch → Pull Request → review.

Бүрэн заавар, хэн юу хийх: багийн «Frontend заавар» баримт.
