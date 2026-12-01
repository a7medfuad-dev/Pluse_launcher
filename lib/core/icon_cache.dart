import 'package:flutter/widgets.dart';

import 'app_info.dart';
import 'system_channel.dart';

/// Decoded icons, kept in memory for the life of the launcher.
/// Only apps that are new or were updated get their icons fetched again,
/// so coming back home never re-reads every icon.
class IconCache extends ChangeNotifier {
  static const size = 192;

  final _icons = <String, IconEntry>{};

  IconEntry? get(String package) => _icons[package];

  Future<void> sync(List<AppInfo> apps) async {
    final want = {for (final a in apps) a.package: a.updated};
    _icons.removeWhere((k, _) => !want.containsKey(k));
    final missing = [
      for (final a in apps)
        if (_icons[a.package]?.updated != a.updated) a.package,
    ];
    if (missing.isEmpty) return;
    // Fetch in chunks so the first screen fills in quickly.
    for (var i = 0; i < missing.length; i += 24) {
      final chunk = missing.sublist(i, i + 24 > missing.length ? missing.length : i + 24);
      try {
        final got = await SystemChannel.icons(chunk, size);
        got.forEach((pkg, d) {
          _icons[pkg] = IconEntry(
            updated: want[pkg] ?? 0,
            adaptive: d.adaptive,
            full: MemoryImage(d.full),
            mono: d.mono == null ? null : MemoryImage(d.mono!),
          );
        });
        notifyListeners();
      } catch (e) {
        debugPrint('Launcher: icons failed: $e');
      }
    }
  }
}

class IconEntry {
  const IconEntry({required this.updated, required this.adaptive, required this.full, this.mono});
  final int updated;
  final bool adaptive;
  final ImageProvider full;
  final ImageProvider? mono;
}

