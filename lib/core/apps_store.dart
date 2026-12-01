import 'package:flutter/foundation.dart';

import 'app_info.dart';
import 'system_channel.dart';

class AppsStore extends ChangeNotifier {
  List<AppInfo> apps = const [];
  bool loading = true;

  Future<void> refresh() async {
    try {
      apps = await SystemChannel.apps();
    } catch (e) {
      debugPrint('Pulse: could not load apps: $e');
    }
    loading = false;
    notifyListeners();
  }

  AppInfo? find(String package) {
    for (final a in apps) {
      if (a.package == package) return a;
    }
    return null;
  }
}
