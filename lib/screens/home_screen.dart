import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_info.dart';
import '../core/scope.dart';
import '../core/system_channel.dart';
import '../core/theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/backgrounds.dart';
import '../widgets/big_clock.dart';
import '../widgets/dock.dart';
import '../widgets/motion.dart';
import '../widgets/page_dots.dart';
import '../widgets/pulse_header.dart';
import '../widgets/sheets.dart';
import 'library_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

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
      final scope = LauncherScope.of(context);
      scope.store.refresh();
      scope.stats.poll();
    }
  }

  void _launch(AppInfo app) {
    LauncherScope.of(context).settings.markSeen(app.package);
    SystemChannel.launch(app.package);
  }

  void _longPress(AppInfo app) => showAppSheet(context, app);

  void _openLibrary() {
    HapticFeedback.lightImpact();
    Navigator.of(context).push(slideUpRoute(const LibraryScreen()));
  }

  void _openSettings() {
    HapticFeedback.mediumImpact();
    Navigator.of(context).push(slideUpRoute(const SettingsScreen()));
  }

  /// Splits apps into pages. Page one keeps two rows for the clock.
  List<List<AppInfo>> _paginate(List<AppInfo> apps, int cols, int rows) {
    final int firstCap = cols * math.max<int>(rows - 2, 1);
    final int perPage = cols * rows;
    final pages = <List<AppInfo>>[apps.take(firstCap).toList()];
    for (var i = firstCap; i < apps.length; i += perPage) {
      pages.add(apps.sublist(i, math.min<int>(i + perPage, apps.length)));
    }
    return pages;
  }

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final scope = LauncherScope.of(context);
    final st = scope.settings;
    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: skin.bg,
        resizeToAvoidBottomInset: false,
        body: ListenableBuilder(
          listenable: Listenable.merge([st, scope.store]),
          builder: (context, _) {
            final pages = _paginate(scope.store.pageApps(), st.columns, st.rows);
            final page = math.min<int>(_page, pages.length - 1);
            final accent = st.perPageAccent && skin.id == SkinId.fiber
                ? Fiber.strands[page % Fiber.strands.length]
                : skin.accent;

            return Stack(
              children: [
                Positioned.fill(child: SkinBackground(pager: _pager, contours: st.contours)),
                SafeArea(
                  child: GestureDetector(
                    behavior: HitTestBehavior.translucent,
                    onVerticalDragEnd: (d) {
                      final v = d.primaryVelocity ?? 0;
                      if (v < -250) _openLibrary();
                      if (v > 250) SystemChannel.expandNotifications();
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
                                columns: st.columns,
                                rows: i == 0 ? math.max<int>(st.rows - 2, 1) : st.rows,
                                header: i == 0
                                    ? FadeSlideIn(child: skin.isPulse ? const PulseHeader() : BigClock(accent: accent))
                                    : null,
                                animate: i == 0,
                                accent: accent,
                                onTap: _launch,
                                onLongPress: _longPress,
                              ),
                            ),
                          ),
                        ),
                        PageDots(count: pages.length, page: page, accent: accent),
                        const SizedBox(height: 14),
                        if (st.showDock)
                          Dock(
                            apps: scope.store.dockApps(),
                            iconSize: math.min<double>(st.iconSize, 56),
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

/// Slide-up + fade, used for the library and settings.
Route<void> slideUpRoute(Widget page) => PageRouteBuilder(
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, a, __, child) {
        final c = CurvedAnimation(parent: a, curve: Curves.easeOutCubic, reverseCurve: Curves.easeInCubic);
        return FadeTransition(
          opacity: c,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.06), end: Offset.zero).animate(c),
            child: child,
          ),
        );
      },
    );

class _AppPage extends StatelessWidget {
  const _AppPage({
    required this.apps,
    required this.columns,
    required this.rows,
    required this.header,
    required this.animate,
    required this.accent,
    required this.onTap,
    required this.onLongPress,
  });

  final List<AppInfo> apps;
  final int columns;
  final int rows;
  final Widget? header;
  final bool animate;
  final Color accent;
  final void Function(AppInfo) onTap;
  final void Function(AppInfo) onLongPress;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final scope = LauncherScope.of(context);
    if (apps.isEmpty && header == null) {
      return Center(child: Text(scope.settings.s.emptyPage, style: skin.t(14, color: skin.dim)));
    }
    return Column(
      children: [
        if (header != null) Expanded(flex: 2, child: header!),
        for (var r = 0; r < rows; r++)
          Expanded(
            child: Row(
              children: [
                for (var c = 0; c < columns; c++) Expanded(child: _cell(context, r * columns + c)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _cell(BuildContext context, int i) {
    if (i >= apps.length) return const SizedBox();
    final st = LauncherScope.of(context).settings;
    final app = apps[i];
    final icon = AppIcon(
      key: ValueKey(app.package),
      app: app,
      size: st.iconSize,
      showLabel: st.showLabels,
      isNew: st.isFresh(app.package),
      accent: accent,
      onTap: () => onTap(app),
      onLongPress: () => onLongPress(app),
    );
    // One orchestrated entrance: page one's icons settle in, row by row.
    return animate
        ? FadeSlideIn(
            key: ValueKey('in-${app.package}'),
            delay: Duration(milliseconds: 100 + (i ~/ columns) * 50),
            offset: 10,
            child: icon,
          )
        : icon;
  }
}
