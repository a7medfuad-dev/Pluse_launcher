import 'package:flutter/widgets.dart';

enum Lang { ar, en }

/// Every piece of text in the launcher, in Arabic and English.
class S {
  const S(this.lang);
  final Lang lang;

  bool get ar => lang == Lang.ar;
  TextDirection get dir => ar ? TextDirection.rtl : TextDirection.ltr;

  String t(String a, String e) => ar ? a : e;

  /// Arabic-Indic digits in Arabic, Western digits in English.
  String n(Object v) {
    if (!ar) return v.toString();
    const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return v.toString().split('').map((c) {
      final i = int.tryParse(c);
      return i == null ? c : d[i];
    }).join();
  }

  static const _weekAr = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
  static const _weekEn = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
  static const _monAr = ['كانون الثاني', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران', 'تموز', 'آب', 'أيلول', 'تشرين الأول', 'تشرين الثاني', 'كانون الأول'];
  static const _monEn = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];

  String weekday(DateTime d) => (ar ? _weekAr : _weekEn)[d.weekday - 1];
  String date(DateTime d) => ar
      ? '${weekday(d)} ${n(d.day)} ${_monAr[d.month - 1]}'
      : '${weekday(d)}, ${d.day} ${_monEn[d.month - 1]}';
  String dayMonth(DateTime d) =>
      ar ? '${n(d.day)} ${_monAr[d.month - 1]}' : '${d.day} ${_monEn[d.month - 1]}';

  // Home
  String battery(int v) => t('البطارية ${n(v)}٪', 'Battery $v%');
  String charging(int v) => t('يشحن · ${n(v)}٪', 'Charging · $v%');
  String get emptyPage => t('هاي الصفحة فارغة', 'This page is empty');
  String get dockEmpty => t('ضغطة مطوّلة على أي تطبيق حتى تضيفه هنا', 'Long-press any app to add it here');
  String page(int i, int of) => t('الصفحة ${n(i)} من ${n(of)}', 'Page $i of $of');

  // Library
  String get searchHint => t('ابحث بالتطبيقات أو بالنت', 'Search apps or the web');
  String get tabCategories => t('التصنيفات', 'Categories');
  String get tabAz => t('أ–ي / A–Z', 'A–Z');
  String get tabRecent => t('الأحدث', 'Recent');
  String searchWeb(String q) => t('ابحث بالنت عن "$q"', 'Search the web for "$q"');
  String noApp(String q) => t('ماكو تطبيق باسم "$q"', 'No app called "$q"');
  String get hidden => t('مخفي', 'Hidden');
  String get newBadge => t('جديد', 'New');
  String installedOn(DateTime d) => t('انضاف ${dayMonth(d)}', 'Added ${dayMonth(d)}');

  // Categories
  String category(String id) => switch (id) {
        'social' => t('التواصل', 'Social'),
        'work' => t('الشغل', 'Work'),
        'maps' => t('الخرائط', 'Maps'),
        'media' => t('الصور والفيديو', 'Photos & video'),
        'music' => t('الموسيقى', 'Music'),
        'games' => t('الألعاب', 'Games'),
        'tools' => t('الأدوات', 'Tools'),
        'news' => t('الأخبار', 'News'),
        _ => t('أخرى', 'Other'),
      };

  // App sheet
  String get addToDock => t('أضفه للشريط الثابت', 'Add to dock');
  String get removeFromDock => t('شيله من الشريط الثابت', 'Remove from dock');
  String dockFull(int max) => t('الشريط ممتلئ. شيل تطبيق منه أول (الحد ${n(max)}).', 'The dock is full. Remove an app first (max $max).');
  String get hide => t('إخفاء من الصفحات', 'Hide from pages');
  String get unhide => t('إظهار بالصفحات', 'Show on pages');
  String get appInfo => t('معلومات التطبيق', 'App info');
  String get uninstall => t('إلغاء التثبيت', 'Uninstall');

  // Settings
  String get settings => t('إعدادات اللانچر', 'Launcher settings');
  String get language => t('اللغة', 'Language');
  String get theme => t('الثيم', 'Theme');
  String get accent => t('لون التمييز', 'Accent colour');
  String get perPage => t('يتغيّر ويه الصفحة', 'Changes with the page');
  String get perPageSub => t('كل صفحة تاخذ لون شعيرتها', 'Each page takes its strand colour');
  String get iconShape => t('شكل الأيقونات', 'Icon shape');
  String shape(String id) => switch (id) {
        'squircle' => t('سكويركل', 'Squircle'),
        'circle' => t('دائرة', 'Circle'),
        'rounded' => t('مدوّر', 'Rounded'),
        'teardrop' => t('قطرة', 'Teardrop'),
        'square' => t('مربع', 'Square'),
        _ => t('الأصلي', 'Original'),
      };
  String get themedIcons => t('أيقونات بلون الثيم', 'Themed icons');
  String get themedIconsSub => t('مثل Themed icons بأندرويد ١٣', 'Like Android 13 themed icons');
  String get grid => t('الشبكة', 'Grid');
  String get columns => t('الأعمدة', 'Columns');
  String get rows => t('الصفوف', 'Rows');
  String get iconSize => t('حجم الأيقونة', 'Icon size');
  String get labels => t('أسماء التطبيقات', 'App names');
  String get apps => t('التطبيقات', 'Apps');
  String get order => t('الترتيب', 'Order');
  String get byInstall => t('حسب التنزيل', 'By install');
  String get alphabetical => t('أبجدي', 'A–Z');
  String get newApps => t('التطبيقات الجديدة', 'New apps');
  String get newAppsSub => t('تنضاف تلقائياً وعليها نقطة لحد ما تفتحها', 'Added automatically, with a dot until opened');
  String get lastPage => t('آخر صفحة', 'Last page');
  String get hiddenApps => t('التطبيقات المخفية', 'Hidden apps');
  String hiddenCount(int c) => c == 0 ? t('ماكو', 'None') : t('${n(c)} تطبيقات', '$c apps');
  String get noHidden => t('ماكو تطبيقات مخفية. حتى تخفي تطبيق، اضغط عليه ضغطة مطوّلة واختار «إخفاء من الصفحات».', 'No hidden apps. To hide one, long-press it and choose "Hide from pages".');
  String get show => t('إظهار', 'Show');
  String get background => t('الخلفية', 'Background');
  String get contours => t('خطوط الكنتور', 'Contour lines');
  String get dock => t('الشريط الثابت', 'Dock');
  String get dockSub => t('تطبيقات تظهر بكل الصفحات', 'Apps shown on every page');
  String get systemColors => t('ألوان النظام', 'System colours');
  String get systemColorsBody => t(
      'اللانچر يحط خلفية بألوان الثيم، والأندرويد ١٢ وفوگ يلوّن منها الإعدادات وشريط الإشعارات والكيبورد وتطبيقات Google.',
      'The launcher sets a wallpaper in the theme\'s colours. Android 12 and later uses it to colour Settings, the notification shade, the keyboard and Google apps.');
  String get applyToSystem => t('طبّق ألوان الثيم على النظام', 'Apply theme colours to the system');
  String get applying => t('دا أطبّق…', 'Applying…');
  String get applied => t('تم. ألوان النظام تتغيّر خلال ثواني.', 'Done. System colours update in a few seconds.');
  String get applyFailed => t('ما گدرت أغيّر الخلفية على هذا الجهاز.', 'Couldn\'t set the wallpaper on this device.');
  String get darkMode => t('الوضع الداكن للنظام', 'System dark mode');
  String get darkModeSub => t('يفتح إعدادات الشاشة', 'Opens display settings');
  String get gestures => t('الحركات', 'Gestures');
  String get swipeUp => t('سحب للأعلى', 'Swipe up');
  String get swipeDown => t('سحب للأسفل', 'Swipe down');
  String get longPress => t('ضغطة مطوّلة', 'Long press');
  String get gLibrary => t('المكتبة والبحث', 'Library & search');
  String get gNotifications => t('الإشعارات', 'Notifications');
  String get gCustomise => t('تخصيص اللانچر', 'Customise launcher');
  String get makeDefault => t('اجعله اللانچر الافتراضي', 'Set as default launcher');

  // Themes
  String themeSub(String id) => switch (id) {
        'fiber' => t('كنتور وألوان الألياف', 'Contours and fibre colours'),
        'pulse' => t('نيون وساعة دائرية', 'Neon and a ring clock'),
        'glass' => t('زجاج فوگ ضوء', 'Frosted glass over light'),
        _ => t('فاتح وهادي للنهار', 'Light and calm for daytime'),
      };

  // Commands
  String get cmdSettings => settings;
  String get cmdHome => makeDefault;
  String get cmdSystem => t('إعدادات الموبايل', 'Phone settings');
  String get cmdRefresh => t('تحديث قائمة التطبيقات', 'Refresh app list');
}
