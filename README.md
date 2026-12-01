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
| سحب يمين ويسار | تتنقل بين صفحات التطبيقات |
| سحب للأعلى | بحث بكل التطبيقات (حتى المخفية) |
| ضغطة مطوّلة على تطبيق | إضافة للشريط الثابت · إخفاء · معلومات · إلغاء تثبيت |
| ضغطة مطوّلة على الخلفية | إعدادات اللانچر |
| بالبحث تكتب `>` | أوامر: `>settings` `>home` `>system` `>refresh` |

أي تطبيق جديد تنزّله ينضاف تلقائياً لآخر صفحة، وعليه نقطة ملوّنة لحد ما تفتحه.

## الإعدادات

- **الثيم:** Fiber (خطوط كنتور وألوان الألياف) أو Pulse HUD (نيون).
- **لون التمييز:** ويه خيار يخلي كل صفحة تاخذ لون شعيرة.
- **الشبكة:** ٤ أو ٥ أعمدة، ٥ أو ٦ صفوف، حجم الأيقونة، وإظهار الأسماء أو إخفاؤها.
- **الترتيب:** حسب التنزيل أو أبجدي، وقائمة التطبيقات المخفية.
- **الخلفية:** خطوط الكنتور، والشريط الثابت.

## بنية الملفات

```
lib/
  main.dart                 تشغيل التطبيق والثيم واتجاه RTL
  core/theme.dart            ثيم Fiber وثيم Pulse HUD (Skin)
  core/settings.dart         كل الإعدادات وترتيب التطبيقات
  core/apps_store.dart       التطبيقات، وتقسيمها على الصفحات
  core/system_stats.dart     البطارية والرام والتخزين والشبكة
  core/system_channel.dart   الربط ويه Kotlin
  screens/home_screen.dart   الصفحات والشريط الثابت
  screens/search_screen.dart البحث والأوامر
  screens/settings_screen.dart الإعدادات
  widgets/                   الساعة والخلفيات والأيقونات والحركات
android/.../MainActivity.kt  التطبيقات، والتنبيه لما ينزل تطبيق جديد
```

## التنزيل على الموبايل (بدون حاسبة)

كل push على `main` يبني APK تلقائياً عن طريق GitHub Actions.
افتح صفحة المستودع من الموبايل ← **Releases** ← آخر build ← نزّل `Pulse-Launcher.apk` وثبّته
(وافق على «التثبيت من مصادر غير معروفة» أول مرة).
