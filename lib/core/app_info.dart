import 'dart:typed_data';

class AppInfo {
  const AppInfo({
    required this.label,
    required this.package,
    required this.icon,
    required this.installed,
  });

  final String label;
  final String package;
  final Uint8List icon;

  /// First install time (ms since epoch). Used for "by install" order.
  final int installed;

  bool matches(String q) {
    if (q.isEmpty) return true;
    final s = q.toLowerCase();
    return label.toLowerCase().contains(s) || package.toLowerCase().contains(s);
  }
}
