# Pulse Launcher — ستايل HUD

لانچر أندرويد مبني بـ Flutter، يبدّل الشاشة الرئيسية ودرج التطبيقات.

## التشغيل (مرة وحدة)

```bash
flutter create --org com.ahmed --platforms android pulse_launcher
cd pulse_launcher
```

بعدها انسخ فوگ المشروع الجديد واستبدل الملفات:

- `pubspec.yaml`
- مجلد `lib/` كامل
- `android/app/src/main/AndroidManifest.xml`
- `android/app/src/main/kotlin/com/ahmed/pulse_launcher/MainActivity.kt`
- `android/app/src/main/res/values/styles.xml` و `values-night/styles.xml`

```bash
flutter pub get
flutter run --release
```

> إذا `pub get` اعترض على نسخة مكتبة، شغّل:
> `flutter pub add battery_plus connectivity_plus shared_preferences google_fonts`

## تعيينه كلانچر افتراضي

اضغط زر الهوم بالموبايل واختار **Pulse ← دائماً**. أو من داخل اللانچر:
ضغطة مطوّلة على الخلفية ← **اجعله اللانچر الافتراضي**.
(تگدر ترجع للانچر القديم بنفس المكان: الإعدادات ← التطبيقات الافتراضية ← الشاشة الرئيسية.)

## الاستخدام

| الحركة | شنو تسوي |
|---|---|
| سحب يمين ويسار | تتنقل بين الصفحات |
| سحب للأعلى | المكتبة: بحث، تصنيفات، أبجدي ويه مؤشر حروف، الأحدث |
| سحب للأسفل | يفتح الإشعارات |
| ضغطة مطوّلة على تطبيق | الشريط الثابت · إخفاء · معلومات · إلغاء تثبيت |
| ضغطة مطوّلة على الخلفية | استوديو الثيم والإعدادات |
| بالبحث تكتب `>` | أوامر: `>settings` `>home` `>system` `>refresh` |
| بالبحث Enter | يفتح أول تطبيق، وإذا ماكو تطبيق يبحث بالنت |

## الإعدادات (استوديو الثيم)

- **اللغة:** العربية أو English، والاتجاه يتبدّل وياها.
- **الثيمات:** Fiber · Pulse HUD · Glass · Daylight، وكل ثيم بيه ألوان تمييز.
- **الأيقونات:** ٥ أشكال (سكويركل، دائرة، مدوّر، قطرة، مربع)، وأيقونات بلون الثيم (Themed icons).
- **ألوان النظام:** يحط خلفية بألوان الثيم، وأندرويد ١٢ وفوگ يلوّن منها الإعدادات والإشعارات والكيبورد.
- **الشبكة، الترتيب، التطبيقات المخفية، الشريط الثابت.**

## السرعة

- يشتغل على أعلى معدل تحديث بالشاشة (٩٠/١٢٠ هرتز).
- الأيقونات تنقرا مرة وحدة وتبقى بالذاكرة. بس الجديد أو المحدّث ينقرا من جديد.
- كل نسخة تنبني بنفس مفتاح التوقيع (`ci/debug.keystore`)، فالتحديث ينزل فوگ القديم.

## بنية الملفات

```
lib/
  main.dart                 تشغيل التطبيق والثيم واتجاه RTL
  core/strings.dart          النصوص بالعربي والإنگليزي
  core/theme.dart            الثيمات الأربعة (Skin)
  core/categories.dart       التصنيف التلقائي للتطبيقات
  core/icon_cache.dart       كاش الأيقونات
  core/theme_wallpaper.dart  خلفية ألوان النظام
  core/settings.dart         كل الإعدادات وترتيب التطبيقات
  core/apps_store.dart       التطبيقات، وتقسيمها على الصفحات
  core/system_stats.dart     البطارية والرام والتخزين والشبكة
  core/system_channel.dart   الربط ويه Kotlin
  screens/home_screen.dart   الصفحات والشريط الثابت
  screens/library_screen.dart المكتبة والبحث
  screens/settings_screen.dart استوديو الثيم
  widgets/                   الساعة والخلفيات والأيقونات والحركات
android/.../MainActivity.kt  التطبيقات، والتنبيه لما ينزل تطبيق جديد
```

## التنزيل على الموبايل (بدون حاسبة)

كل push على `main` يبني APK تلقائياً عن طريق GitHub Actions.
افتح صفحة المستودع من الموبايل ← **Releases** ← آخر build ← نزّل `Pulse-Launcher.apk` وثبّته
(وافق على «التثبيت من مصادر غير معروفة» أول مرة).
