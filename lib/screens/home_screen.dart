import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_info.dart';
import '../core/apps_store.dart';
import '../core/settings.dart';
import '../core/system_channel.dart';
import '../core/system_stats.dart';
import '../core/theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/contour_background.dart';
import '../widgets/dock.dart';
import '../widgets/fiber_clock.dart';
import '../widgets/hud_background.dart';
import '../widgets/motion.dart';
import '../widgets/page_dots.dart';
import '../widgets/pulse_header.dart';
import '../widgets/sheets.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.settings,
    required this.store,
    required this.stats,
  });

  final LauncherSettings settings;
  final AppsStore store;
  final SystemStats stats;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  final _pager = PageController();
  int _page = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _pager.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      widget.store.refresh();
      widget.stats.poll();
    }
  }

  void _launch(AppInfo app) {
    widget.settings.markSeen(app.package);
    SystemChannel.launch(app.package);
  }

  void _longPress(AppInfo app) => showAppSheet(context, app, widget.settings);

  Route<void> _route(Widget page) => PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 360),
        reverseTransitionDuration: const Duration(milliseconds: 240),
        pageBuilder: (_, __, ___) => page,
        transitionsBuilder: (_, a, __, child) {
          final c = CurvedAnimation(
              parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
          return FadeTransition(
            opacity: c,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, 0.05), end: Offset.zero).animate(c),
              child: child,
            ),
          );
        },
      );

  void _openSearch() {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(_route(SearchScreen(settings: widget.settings, store: widget.store)));
  }

  void _openSettings() {
    HapticFeedback.mediumImpact();
    Navigator.of(context).push(_route(SettingsScreen(settings: widget.settings, store: widget.store)));
  }

  /// Splits the apps into pages. Page one keeps two rows for the clock.
  List<List<AppInfo>> _paginate(List<AppInfo> apps, int cols, int rows) {
    final firstCap = cols * math.max<int>(rows - 2, 1);
    final perPage = cols * rows;
    final pages = <List<AppInfo>>[apps.take(firstCap).toList()];
    for (var i = firstCap; i < apps.length; i += perPage) {
      pages.add(apps.sublist(i, math.min<int>(i + perPage, apps.length)));
    }
    return pages;
  }

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final s = widget.settings;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: skin.bg,
        resizeToAvoidBottomInset: false,
        body: ListenableBuilder(
          listenable: Listenable.merge([s, widget.store]),
          builder: (context, _) {
            final pages = _paginate(widget.store.pageApps(), s.columns, s.rows);
            final page = math.min<int>(_page, pages.length - 1);
            final accent = s.perPageAccent && !skin.isPulse
                ? Fiber.strands[page % Fiber.strands.length]
                : skin.accent;

            return Stack(
              children: [
                Positioned.fill(
                  child: skin.isPulse
                      ? const HudBackground()
                      : (s.contours ? ContourBackground(pager: _pager) : const SizedBox()),
                ),
                SafeArea(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onVerticalDragEnd: (d) {
                      if ((d.primaryVelocity ?? 0) < -250) _openSearch();
                    },
                    onLongPress: _openSettings,
                    child: Column(
                      children: [
                        Expanded(
                          child: PageView.builder(
                            controller: _pager,
                            itemCount: pages.length,
                            onPageChanged: (i) {
                              HapticFeedback.selectionClick();
                              setState(() => _page = i);
                            },
                            itemBuilder: (context, i) => Padding(
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                              child: _AppPage(
                                apps: pages[i],
                                columns: s.columns,
                                rows: i == 0 ? math.max<int>(s.rows - 2, 1) : s.rows,
                                header: i == 0
                                    ? FadeSlideIn(
                                        child: skin.isPulse
                                            ? PulseHeader(stats: widget.stats)
                                            : FiberClock(stats: widget.stats, accent: accent),
                                      )
                                    : null,
                                animate: i == 0,
                                settings: s,
                                accent: accent,
                                onTap: _launch,
                                onLongPress: _longPress,
                              ),
                            ),
                          ),
                        ),
                        PageDots(count: pages.length, page: page, accent: accent),
                        const SizedBox(height: 14),
                        if (s.showDock)
                          Dock(
                            apps: widget.store.dockApps(),
                            iconSize: math.min<double>(s.iconSize, 56),
                            accent: accent,
                            onTap: _launch,
                            onLongPress: _longPress,
                          ),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AppPage extends StatelessWidget {
  const _AppPage({
    required this.apps,
    required this.columns,
    required this.rows,
    required this.header,
    required this.animate,
    required this.settings,
    required this.accent,
    required this.onTap,
    required this.onLongPress,
  });

  final List<AppInfo> apps;
  final int columns;
  final int rows;
  final Widget? header;
  final bool animate;
  final LauncherSettings settings;
  final Color accent;
  final void Function(AppInfo) onTap;
  final void Function(AppInfo) onLongPress;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    if (apps.isEmpty && header == null) {
      return Center(
          child: Text('هاي الصفحة فارغة', style: skin.t(14, color: skin.dim)));
    }
    return Column(
      children: [
        if (header != null) Expanded(flex: 2, child: header!),
        for (var r = 0; r < rows; r++)
          Expanded(
            child: Row(
              children: [
                for (var c = 0; c < columns; c++)
                  Expanded(child: _cell(r * columns + c)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _cell(int i) {
    if (i >= apps.length) return const SizedBox();
    final app = apps[i];
    final icon = AppIcon(
      key: ValueKey(app.package),
      app: app,
      size: settings.iconSize,
      showLabel: settings.showLabels,
      isNew: settings.isFresh(app.package),
      accent: accent,
      onTap: () => onTap(app),
      onLongPress: () => onLongPress(app),
    );
    // One orchestrated entrance: page one's icons settle in, row by row.
    return animate
        ? FadeSlideIn(
            key: ValueKey('in-${app.package}'),
            delay: Duration(milliseconds: 120 + (i ~/ columns) * 60),
            offset: 12,
            child: icon,
          )
        : icon;
  }
}
