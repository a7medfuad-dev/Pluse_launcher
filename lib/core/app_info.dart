import 'dart:typed_data';

class AppInfo {
  const AppInfo({required this.label, required this.package, required this.icon});

  final String label;
  final String package;
  final Uint8List icon;

  bool matches(String q) {
    if (q.isEmpty) return true;
    final s = q.toLowerCase();
    return label.toLowerCase().contains(s) || package.toLowerCase().contains(s);
  }
}
