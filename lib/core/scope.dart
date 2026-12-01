import 'package:flutter/widgets.dart';

import 'apps_store.dart';
import 'icon_cache.dart';
import 'settings.dart';
import 'strings.dart';
import 'system_stats.dart';

/// Hands the launcher's state to any widget below it.
class LauncherScope extends InheritedWidget {
  const LauncherScope({
    super.key,
    required this.settings,
    required this.store,
    required this.icons,
    required this.stats,
    required super.child,
  });

  final LauncherSettings settings;
  final AppsStore store;
  final IconCache icons;
  final SystemStats stats;

  static LauncherScope of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<LauncherScope>()!;

  /// Strings in the current language.
  static S strings(BuildContext context) => of(context).settings.s;

  @override
  bool updateShouldNotify(LauncherScope old) => false;
}
