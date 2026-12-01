import 'dart:typed_data';

import 'package:flutter/services.dart';

import 'app_info.dart';

/// Bridge to the Kotlin side (MainActivity.kt).
class SystemChannel {
  static const _c = MethodChannel('pulse/system');

  static void listen({
    required void Function() onHome,
    required void Function() onAppsChanged,
  }) {
    _c.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'onHome':
          onHome();
        case 'appsChanged':
          onAppsChanged();
      }
    });
  }

  static Future<List<AppInfo>> apps() async {
    final raw = await _c.invokeListMethod<Map<dynamic, dynamic>>('getApps') ?? const [];
    return raw
        .map((m) => AppInfo(
              label: m['label'] as String,
              package: m['package'] as String,
              icon: m['icon'] as Uint8List,
              installed: (m['installed'] as num?)?.toInt() ?? 0,
            ))
        .toList();
  }

  /// Phone, messages, browser and camera packages, when the system has them.
  static Future<List<String>> defaultDock() async =>
      await _c.invokeListMethod<String>('defaultDock') ?? const [];

  static Future<bool> launch(String package) async =>
      await _c.invokeMethod<bool>('launch', {'package': package}) ?? false;

  static Future<void> appInfo(String package) =>
      _c.invokeMethod('appInfo', {'package': package});

  static Future<void> uninstall(String package) =>
      _c.invokeMethod('uninstall', {'package': package});

  static Future<void> homeSettings() => _c.invokeMethod('homeSettings');

  static Future<void> systemSettings() => _c.invokeMethod('systemSettings');

  /// (used, total) in bytes.
  static Future<(int, int)> memory() => _usage('memory');

  /// (used, total) in bytes.
  static Future<(int, int)> storage() => _usage('storage');

  static Future<(int, int)> _usage(String method) async {
    final m = await _c.invokeMapMethod<String, dynamic>(method);
    final total = (m?['total'] as num?)?.toInt() ?? 1;
    final avail = (m?['avail'] as num?)?.toInt() ?? 0;
    return (total - avail, total);
  }
}
