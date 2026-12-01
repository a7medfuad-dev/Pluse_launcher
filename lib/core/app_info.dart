class AppInfo {
  const AppInfo({
    required this.label,
    required this.package,
    required this.installed,
    required this.updated,
    required this.category,
  });

  final String label;
  final String package;

  /// First install time (ms since epoch). Used for "by install" order.
  final int installed;

  /// Last update time; a change means the icon may have changed too.
  final int updated;

  /// android.content.pm.ApplicationInfo.category (-1 when undefined).
  final int category;

  bool matches(String q) {
    if (q.isEmpty) return true;
    final s = q.toLowerCase();
    return label.toLowerCase().contains(s) || package.toLowerCase().contains(s);
  }

  /// First letter used for A–Z grouping.
  String get initial {
    final t = label.trim();
    if (t.isEmpty) return '#';
    var c = t.substring(0, 1).toUpperCase();
    if ('أإآ'.contains(c)) c = 'ا';
    return RegExp(r'[A-Zء-ي]').hasMatch(c) ? c : '#';
  }
}
