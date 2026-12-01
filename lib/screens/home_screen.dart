import 'dart:async';

import 'package:battery_plus/battery_plus.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_info.dart';
import '../core/apps_store.dart';
import '../core/settings.dart';
import '../core/system_channel.dart';
import '../core/theme.dart';
import '../widgets/clock_ring.dart';
import '../widgets/command_bar.dart';
import '../widgets/hud_background.dart';
import '../widgets/hud_tile.dart';
import '../widgets/motion.dart';
import '../widgets/sheets.dart';
import '../widgets/stat_bar.dart';
import 'drawer_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.settings, required this.store});

  final LauncherSettings settings;
  final AppsStore store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final _battery = Battery();
  final _connectivity = Connectivity();
  Timer? _timer;
  StreamSubscription<List<ConnectivityResult>>? _netSub;
  StreamSubscription<BatteryState>? _batSub;

  int _bat = 0;
  bool _charging = false;
  (int, int) _mem = (0, 1);
  (int, int) _disk = (0, 1);
  String _net = '—';
  double _netF = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _poll();
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _poll());
    _connectivity.checkConnectivity().then(_setNet);
    _netSub = _connectivity.onConnectivityChanged.listen(_setNet);
    _batSub = _battery.onBatteryStateChanged.listen((s) {
      if (mounted) setState(() => _charging = s == BatteryState.charging);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _netSub?.cancel();
    _batSub?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.store.refresh(); // catches installs / uninstalls
      _poll();
    }
  }

  Future<void> _poll() async {
    try {
      _bat = await _battery.batteryLevel;
    } catch (_) {}
    try {
      _mem = await SystemChannel.memory();
    } catch (_) {}
    try {
      _disk = await SystemChannel.storage();
    } catch (_) {}
    if (mounted) setState(() {});
  }

  void _setNet(List<ConnectivityResult> r) {
    var name = 'OFFLINE';
    var f = 0.0;
    if (r.contains(ConnectivityResult.wifi)) {
      name = 'WIFI';
      f = 1;
    } else if (r.contains(ConnectivityResult.ethernet)) {
      name = 'ETHERNET';
      f = 1;
    } else if (r.contains(ConnectivityResult.mobile)) {
      name = 'MOBILE DATA';
      f = 0.75;
    }
    if (mounted) {
      setState(() {
        _net = name;
        _netF = f;
      });
    }
  }

  String _gb(int bytes) => (bytes / (1 << 30)).toStringAsFixed(1);

  void _openDrawer() {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 380),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, __, ___) =>
          DrawerScreen(settings: widget.settings, store: widget.store),
      transitionsBuilder: (_, a, __, child) {
        final c = CurvedAnimation(
            parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
        return FadeTransition(
          opacity: c,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(c),
            child: ScaleTransition(
              scale: Tween(begin: 0.98, end: 1.0).animate(c),
              child: child,
            ),
          ),
        );
      },
    ));
  }

  @override
  Widget build(BuildContext context) {
    final accent = Hud.accentOf(context);
    return PopScope(
      canPop: false,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        body: HudBackground(
          child: SafeArea(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onVerticalDragEnd: (d) {
                if ((d.primaryVelocity ?? 0) < -250) _openDrawer();
              },
              onLongPress: () {
                HapticFeedback.mediumImpact();
                showSettingsSheet(context, widget.settings);
              },
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 16),
                child: Column(
                  children: [
                    FadeSlideIn(child: _topBar()),
                    const SizedBox(height: 14),
                    const FadeSlideIn(
                        delay: Duration(milliseconds: 80), child: ClockRing()),
                    const SizedBox(height: 22),
                    FadeSlideIn(
                        delay: const Duration(milliseconds: 160), child: _stats()),
                    const SizedBox(height: 22),
                    Expanded(child: _favorites()),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 420),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.keyboard_arrow_up, size: 18, color: accent),
                            Text('اسحب للأعلى · كل التطبيقات',
                                style: Hud.ar(size: 12, color: Hud.dim)),
                          ],
                        ),
                      ),
                    ),
                    FadeSlideIn(
                      delay: const Duration(milliseconds: 480),
                      child: CommandBar(onTap: _openDrawer),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _topBar() => Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          children: [
            Text('SYS.ONLINE', style: Hud.mono(size: 11, color: Hud.dim, spacing: 2)),
            const Spacer(),
            Text(widget.settings.city,
                style: Hud.mono(size: 11, color: Hud.dim, spacing: 2)),
          ],
        ),
      );

  Widget _stats() {
    final (memUsed, memTotal) = _mem;
    final (diskUsed, diskTotal) = _disk;
    return Column(
      children: [
        Row(textDirection: TextDirection.ltr, children: [
          Expanded(
            child: StatBar(
              label: _charging ? 'BAT ⚡' : 'BAT',
              value: '$_bat%',
              fraction: _bat / 100,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: StatBar(
              label: 'RAM',
              value: '${_gb(memUsed)} / ${_gb(memTotal)} GB',
              fraction: memUsed / memTotal,
            ),
          ),
        ]),
        const SizedBox(height: 14),
        Row(textDirection: TextDirection.ltr, children: [
          Expanded(
            child: StatBar(
              label: 'DISK',
              value: '${_gb(diskUsed)} / ${_gb(diskTotal)} GB',
              fraction: diskUsed / diskTotal,
            ),
          ),
          const SizedBox(width: 18),
          Expanded(child: StatBar(label: 'NET', value: _net, fraction: _netF)),
        ]),
      ],
    );
  }

  Widget _favorites() => ListenableBuilder(
        listenable: Listenable.merge([widget.settings, widget.store]),
        builder: (context, _) {
          final apps = widget.settings.favorites
              .map(widget.store.find)
              .whereType<AppInfo>()
              .toList();
          if (apps.isEmpty) {
            return Center(
              child: Text(
                'اسحب للأعلى، واضغط مطوّلاً على أي تطبيق حتى تثبّته هنا',
                textAlign: TextAlign.center,
                style: Hud.ar(size: 13, color: Hud.dim),
              ),
            );
          }
          return GridView.count(
            crossAxisCount: 3,
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.3,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (var i = 0; i < apps.length; i++)
                FadeSlideIn(
                  key: ValueKey(apps[i].package),
                  delay: Duration(milliseconds: 240 + i * 40),
                  child: HudTile(
                    app: apps[i],
                    code: (i + 1).toString().padLeft(2, '0'),
                    onTap: () => SystemChannel.launch(apps[i].package),
                    onLongPress: () =>
                        showAppSheet(context, apps[i], widget.settings),
                  ),
                ),
            ],
          );
        },
      );
}
