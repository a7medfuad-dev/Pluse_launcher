import 'package:flutter/foundation.dart';

import 'app_info.dart';
import 'categories.dart';
import 'icon_cache.dart';
import 'settings.dart';
import 'system_channel.dart';

class AppsStore extends ChangeNotifier {
  AppsStore(this.settings, this.icons);

  final LauncherSettings settings;
  final IconCache icons;
  List<AppInfo> apps = const [];
  bool loading = true;
  bool _busy = false;
  bool _again = false;

  Future<void> refresh() async {
    if (_busy) {
      _again = true;
      return;
    }
    _busy = true;
    try {
      final fresh = await SystemChannel.apps();
      final changed = !_same(fresh);
      apps = fresh;
      if (!settings.hasDock) {
        final installed = apps.map((a) => a.package).toSet();
        final d = await SystemChannel.defaultDock();
        settings.setDock(d.where(installed.contains).toList());
      }
      settings.sync(apps);
      loading = false;
      if (changed) notifyListeners();
      await icons.sync(apps);
    } catch (e) {
      debugPrint('Launcher: could not load apps: $e');
      loading = false;
      notifyListeners();
    }
    _busy = false;
    if (_again) {
      _again = false;
      refresh();
    }
  }

  bool _same(List<AppInfo> other) {
    if (loading || other.length != apps.length) return false;
    for (var i = 0; i < other.length; i++) {
      if (other[i].package != apps[i].package ||
          other[i].updated != apps[i].updated ||
          other[i].label != apps[i].label) {
        return false;
      }
    }
    return true;
  }

  AppInfo? find(String package) {
    for (final a in apps) {
      if (a.package == package) return a;
    }
    return null;
  }

  /// Apps shown on the pages: everything except the dock and hidden apps.
  List<AppInfo> pageApps() {
    final s = settings;
    final byPkg = {for (final a in apps) a.package: a};
    final skip = {...s.hidden, if (s.showDock) ...s.dock};
    final list = [
      for (final p in s.order)
        if (byPkg[p] != null && !skip.contains(p)) byPkg[p]!,
    ];
    if (s.alphabetical) list.sort(byLabel);
    return list;
  }

  List<AppInfo> dockApps() => settings.dock.map(find).whereType<AppInfo>().toList();

  /// Visible apps grouped by category, in [categoryOrder].
  Map<String, List<AppInfo>> byCategory() {
    final hidden = settings.hidden.toSet();
    final out = <String, List<AppInfo>>{for (final c in categoryOrder) c: []};
    for (final a in apps) {
      if (hidden.contains(a.package)) continue;
      out[categoryOf(a)]!.add(a);
    }
    for (final l in out.values) {
      l.sort(byLabel);
    }
    out.removeWhere((_, v) => v.isEmpty);
    return out;
  }

  List<AppInfo> recent({int count = 24}) {
    final list = [...apps]..sort((a, b) => b.installed.compareTo(a.installed));
    return list.take(count).toList();
  }

  static int byLabel(AppInfo a, AppInfo b) => a.label.toLowerCase().compareTo(b.label.toLowerCase());
}
