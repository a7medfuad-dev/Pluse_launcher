import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

import 'system_channel.dart';

/// Battery, memory, storage and network, refreshed every few seconds.
class SystemStats extends ChangeNotifier {
  SystemStats() {
    poll();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => poll());
    _conn.checkConnectivity().then(_setNet);
    _netSub = _conn.onConnectivityChanged.listen(_setNet);
    _batSub = _battery.onBatteryStateChanged.listen((s) {
      charging = s == BatteryState.charging || s == BatteryState.full;
      notifyListeners();
    });
  }

  final _battery = Battery();
  final _conn = Connectivity();
  Timer? _timer;
  StreamSubscription<List<ConnectivityResult>>? _netSub;
  StreamSubscription<BatteryState>? _batSub;

  int battery = 0;
  bool charging = false;
  (int, int) memory = (0, 1);
  (int, int) disk = (0, 1);
  String net = '—';
  double netLevel = 0;

  Future<void> poll() async {
    try {
      battery = await _battery.batteryLevel;
    } catch (_) {}
    try {
      memory = await SystemChannel.memory();
    } catch (_) {}
    try {
      disk = await SystemChannel.storage();
    } catch (_) {}
    notifyListeners();
  }

  void _setNet(List<ConnectivityResult> r) {
    if (r.contains(ConnectivityResult.wifi)) {
      net = 'WIFI';
      netLevel = 1;
    } else if (r.contains(ConnectivityResult.ethernet)) {
      net = 'ETH';
      netLevel = 1;
    } else if (r.contains(ConnectivityResult.mobile)) {
      net = 'MOBILE';
      netLevel = 0.75;
    } else {
      net = 'OFFLINE';
      netLevel = 0;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _netSub?.cancel();
    _batSub?.cancel();
    super.dispose();
  }
}
