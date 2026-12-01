import 'dart:typed_data';

import 'package:flutter/services.dart';

import 'app_info.dart';

/// Icon layers for one app, drawn by Android.
class IconData2 {
  const IconData2({required this.full, required this.adaptive, this.mono});

  /// Adaptive icons: the full-bleed square (we clip it to the chosen shape).
  /// Legacy icons: the icon as the app ships it, transparent around it.
  final Uint8List full;
  final bool adaptive;

  /// Android 13+ monochrome layer, used for themed icons.
  final Uint8List? mono;
}

/// Bridge to the Kotlin side (MainActivity.kt).
class SystemChannel {
  static const _c = MethodChannel('pulse/system');

  static void listen({required void Function() onHome, required void Function() onAppsChanged}) {
    _c.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onHome':
          onHome();
        case 'appsChanged':
          onAppsChanged();
      }
    });
  }

  /// Names and metadata only (fast). Icons come from [icons].
  static Future<List<AppInfo>> apps() async {
    final raw = await _c.invokeListMethod<Map<dynamic, dynamic>>('getApps') ?? const [];
    return raw
        .map((m) => AppInfo(
              label: m['label'] as String,
              package: m['package'] as String,
              installed: (m['installed'] as num?)?.toInt() ?? 0,
              updated: (m['updated'] as num?)?.toInt() ?? 0,
              category: (m['category'] as num?)?.toInt() ?? -1,
            ))
        .toList();
  }

  static Future<Map<String, IconData2>> icons(List<String> packages, int size) async {
    final raw = await _c.invokeMapMethod<String, dynamic>('getIcons', {'packages': packages, 'size': size}) ?? const {};
    return raw.map((pkg, v) {
      final m = v as Map<dynamic, dynamic>;
      return MapEntry(
        pkg,
        IconData2(
          full: m['full'] as Uint8List,
          adaptive: m['adaptive'] as bool? ?? false,
          mono: m['mono'] as Uint8List?,
        ),
      );
    });
  }

  /// Phone, messages, browser and camera packages, when the system has them.
  static Future<List<String>> defaultDock() async => await _c.invokeListMethod<String>('defaultDock') ?? const [];

  static Future<bool> launch(String package) async =>
      await _c.invokeMethod<bool>('launch', {'package': package}) ?? false;

  static Future<void> webSearch(String query) => _c.invokeMethod('webSearch', {'query': query});
  static Future<void> appInfo(String package) => _c.invokeMethod('appInfo', {'package': package});
  static Future<void> uninstall(String package) => _c.invokeMethod('uninstall', {'package': package});
  static Future<void> homeSettings() => _c.invokeMethod('homeSettings');
  static Future<void> systemSettings() => _c.invokeMethod('systemSettings');
  static Future<void> displaySettings() => _c.invokeMethod('displaySettings');
  static Future<void> expandNotifications() => _c.invokeMethod('expandNotifications');
  static Future<void> expandQuickSettings() => _c.invokeMethod('expandQuickSettings');

  /// Sets home + lock wallpaper. Returns false if the device refused.
  static Future<bool> setWallpaper(Uint8List png) async =>
      await _c.invokeMethod<bool>('setWallpaper', {'png': png}) ?? false;

  static Future<(int, int)> memory() => _usage('memory');
  static Future<(int, int)> storage() => _usage('storage');

  static Future<(int, int)> _usage(String method) async {
    final m = await _c.invokeMapMethod<String, dynamic>(method);
    final total = (m?['total'] as num?)?.toInt() ?? 1;
    final avail = (m?['avail'] as num?)?.toInt() ?? 0;
    return (total - avail, total);
  }
}
