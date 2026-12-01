import 'package:flutter/foundation.dart';

import 'app_info.dart';
import 'settings.dart';
import 'system_channel.dart';

class AppsStore extends ChangeNotifier {
  AppsStore(this.settings);

  final LauncherSettings settings;
  List<AppInfo> apps = const [];
  bool loading = true;
  bool _busy = false;

  Future<void> refresh() async {
    if (_busy) return;
    _busy = true;
    try {
      apps = await SystemChannel.apps();
      if (!settings.hasDock) {
        final installed = apps.map((a) => a.package).toSet();
        final d = await SystemChannel.defaultDock();
        settings.setDock(d.where(installed.contains).toList());
      }
      settings.sync(apps);
    } catch (e) {
      debugPrint('Launcher: could not load apps: $e');
    }
    loading = false;
    _busy = false;
    notifyListeners();
  }

  AppInfo? find(String package) {
    for (final a in apps) {
      if (a.package == package) return a;
    }
    return null;
  }

  /// Apps shown on the pages: everything except the bar and hidden apps.
  List<AppInfo> pageApps() {
    final s = settings;
    final byPkg = {for (final a in apps) a.package: a};
    final skip = {...s.hidden, if (s.showDock) ...s.dock};
    final list = [
      for (final p in s.order)
        if (byPkg[p] != null && !skip.contains(p)) byPkg[p]!,
    ];
    if (s.alphabetical) {
      list.sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
    }
    return list;
  }

  List<AppInfo> dockApps() =>
      settings.dock.map(find).whereType<AppInfo>().toList();
}
