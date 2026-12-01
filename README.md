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
| سحب للأعلى، أو ضغطة على شريط `>_` | يفتح كل التطبيقات مع بحث |
| ضغطة مطوّلة على تطبيق | تثبيت بالرئيسية · معلومات · إلغاء تثبيت |
| ضغطة مطوّلة على الخلفية | تغيير اللون، وجعله اللانچر الافتراضي |
| بالبحث تكتب `>` | أوامر: `>theme` `>home` `>settings` `>refresh` |
| Enter بالبحث | يفتح أول نتيجة |
| سحب للأسفل على الهيدر، أو زر الرجوع، أو زر الهوم | يرجعك للرئيسية |

## بنية الملفات

```
lib/
  main.dart                 تشغيل التطبيق والثيم واتجاه RTL
  core/theme.dart           ألوان HUD والخطوط والتوهج
  core/settings.dart        اللون والتطبيقات المثبتة (shared_preferences)
  core/system_channel.dart  الربط ويه Kotlin
  core/apps_store.dart      قائمة التطبيقات
  screens/home_screen.dart  الرئيسية: الساعة والمؤشرات والمثبّتة
  screens/drawer_screen.dart الدرج: البحث والأوامر
  widgets/                  الساعة والخلفية والحركات والشيتات
android/.../MainActivity.kt قراءة التطبيقات والرام والتخزين وفتحها
```

## التنزيل على الموبايل (بدون حاسبة)

كل push على `main` يبني APK تلقائياً عن طريق GitHub Actions.
افتح صفحة المستودع من الموبايل ← **Releases** ← آخر build ← نزّل `Pulse-Launcher.apk` وثبّته
(وافق على «التثبيت من مصادر غير معروفة» أول مرة).
