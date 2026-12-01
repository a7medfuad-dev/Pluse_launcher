import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_info.dart';
import '../core/apps_store.dart';
import '../core/scope.dart';
import '../core/system_channel.dart';
import '../core/theme.dart';
import '../widgets/app_icon.dart';
import '../widgets/backgrounds.dart';
import '../widgets/motion.dart';
import '../widgets/sheets.dart';
import 'settings_screen.dart';

/// Swipe up from home: search, categories, A–Z with a letter scrubber, recent.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final _query = TextEditingController();
  final _focus = FocusNode();
  String _q = '';
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    _query.addListener(() {
      final v = _query.text.trim();
      if (v != _q) setState(() => _q = v);
    });
  }

  @override
  void dispose() {
    _query.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _launch(AppInfo app) async {
    HapticFeedback.selectionClick();
    LauncherScope.of(context).settings.markSeen(app.package);
    await SystemChannel.launch(app.package);
    if (mounted) Navigator.pop(context);
  }

  void _submit(String _) {
    if (_q.isEmpty) return;
    if (_q.startsWith('>')) {
      final cmds = _commands().where((c) => c.$1.startsWith(_q.substring(1).trim().toLowerCase()));
      if (cmds.isNotEmpty) cmds.first.$4();
      return;
    }
    final apps = _matches();
    apps.isNotEmpty ? _launch(apps.first) : SystemChannel.webSearch(_q);
  }

  List<AppInfo> _matches() {
    final store = LauncherScope.of(context).store;
    return store.apps.where((a) => a.matches(_q)).toList()..sort(AppsStore.byLabel);
  }

  List<(String, String, IconData, VoidCallback)> _commands() {
    final scope = LauncherScope.of(context);
    final s = scope.settings.s;
    return [
      ('settings', s.cmdSettings, Icons.tune, () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const SettingsScreen()))),
      ('home', s.cmdHome, Icons.home_outlined, SystemChannel.homeSettings),
      ('system', s.cmdSystem, Icons.settings_outlined, SystemChannel.systemSettings),
      ('refresh', s.cmdRefresh, Icons.refresh, scope.store.refresh),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final scope = LauncherScope.of(context);
    final s = scope.settings.s;
    return Scaffold(
      backgroundColor: skin.bg,
      body: Stack(
        children: [
          Positioned.fill(child: SkinBackground(contours: false)),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragEnd: (d) {
                    if ((d.primaryVelocity ?? 0) > 250) Navigator.pop(context);
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
                    child: Column(children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(color: skin.line, borderRadius: BorderRadius.circular(2)),
                      ),
                      const SizedBox(height: 14),
                      _field(skin, s.searchHint),
                      const SizedBox(height: 12),
                      if (_q.isEmpty) _tabs(skin, [s.tabCategories, s.tabAz, s.tabRecent]),
                      const SizedBox(height: 8),
                    ]),
                  ),
                ),
                Expanded(
                  child: ListenableBuilder(
                    listenable: Listenable.merge([scope.store, scope.settings]),
                    builder: (context, _) {
                      if (scope.store.loading) {
                        return Center(child: CircularProgressIndicator(color: skin.accent, strokeWidth: 2));
                      }
                      if (_q.isNotEmpty) return _results(skin);
                      return AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: switch (_tab) {
                          0 => _Categories(key: const ValueKey('cat'), onLaunch: _launch),
                          1 => _AtoZ(key: const ValueKey('az'), onLaunch: _launch),
                          _ => _Recent(key: const ValueKey('recent'), onLaunch: _launch),
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(Skin skin, String hint) => Container(
        height: 52,
        padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
        decoration: BoxDecoration(
          color: skin.isPulse ? Hud.bg : skin.surface,
          borderRadius: BorderRadius.circular(skin.isPulse ? 0 : 26),
          border: Border.all(color: skin.isPulse ? skin.accent : skin.line),
          boxShadow: skin.isPulse ? Hud.glow(skin.accent, strength: 0.25) : null,
        ),
        child: Row(children: [
          skin.isPulse
              ? Text('>_', style: Hud.mono(size: 14, color: skin.accent))
              : Icon(Icons.search, size: 20, color: skin.dim),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _query,
              focusNode: _focus,
              autofocus: false,
              style: skin.t(15),
              textInputAction: TextInputAction.search,
              onSubmitted: _submit,
              decoration: InputDecoration.collapsed(hintText: hint, hintStyle: skin.t(15, color: skin.dim)),
            ),
          ),
          if (_q.isNotEmpty)
            IconButton(
              tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
              onPressed: _query.clear,
              icon: Icon(Icons.close, size: 18, color: skin.dim),
            ),
        ]),
      );

  Widget _tabs(Skin skin, List<String> labels) => Align(
        alignment: AlignmentDirectional.centerStart,
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: skin.isPulse ? Hud.bg : skin.surface,
            borderRadius: BorderRadius.circular(skin.isPulse ? 0 : 16),
            border: skin.isPulse ? Border.all(color: Hud.line) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < labels.length; i++)
                Semantics(
                  selected: _tab == i,
                  button: true,
                  child: GestureDetector(
                    onTap: () {
                      HapticFeedback.selectionClick();
                      setState(() => _tab = i);
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      height: 38,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _tab == i ? skin.accent : Colors.transparent,
                        borderRadius: BorderRadius.circular(skin.isPulse ? 0 : 12),
                      ),
                      child: Text(labels[i],
                          style: skin.t(14,
                              weight: _tab == i ? FontWeight.w600 : FontWeight.w400,
                              color: _tab == i ? skin.onAccent : skin.text)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      );

  Widget _results(Skin skin) {
    final s = LauncherScope.strings(context);
    if (_q.startsWith('>')) {
      final key = _q.substring(1).trim().toLowerCase();
      final cmds = _commands().where((c) => c.$1.startsWith(key)).toList();
      return ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          for (final c in cmds)
            _Row(
              leading: Icon(c.$3, color: skin.accent),
              title: c.$2,
              trailing: Text('>${c.$1}', textDirection: TextDirection.ltr, style: skin.t(12, color: skin.dim)),
              onTap: c.$4,
            ),
        ],
      );
    }
    final apps = _matches();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        if (apps.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(s.noApp(_q), style: skin.t(14, color: skin.dim)),
          ),
        for (final a in apps)
          _AppRow(app: a, onTap: () => _launch(a)),
        _Row(
          leading: Icon(Icons.travel_explore, color: skin.accent),
          title: s.searchWeb(_q),
          onTap: () => SystemChannel.webSearch(_q),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.leading, required this.title, required this.onTap, this.trailing, this.subtitle});

  final Widget leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Pressable(
      onTap: onTap,
      child: SizedBox(
        height: 60,
        child: Row(children: [
          SizedBox(width: 44, child: Center(child: leading)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: skin.t(16, shadows: skin.isGlass)),
                if (subtitle != null) Text(subtitle!, style: skin.t(12, color: skin.dim)),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ]),
      ),
    );
  }
}

class _AppRow extends StatelessWidget {
  const _AppRow({required this.app, required this.onTap, this.subtitle});

  final AppInfo app;
  final VoidCallback onTap;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final st = LauncherScope.of(context).settings;
    final s = st.s;
    return GestureDetector(
      onLongPress: () {
        HapticFeedback.mediumImpact();
        showAppSheet(context, app);
      },
      child: _Row(
        leading: AppIconImage(package: app.package, size: 42),
        title: app.label,
        subtitle: subtitle,
        onTap: onTap,
        trailing: st.isHidden(app.package)
            ? Text(s.hidden, style: skin.t(12, color: skin.dim))
            : st.isFresh(app.package)
                ? Container(width: 10, height: 10, decoration: BoxDecoration(color: skin.accent, shape: BoxShape.circle))
                : null,
      ),
    );
  }
}

// ── Categories ──
class _Categories extends StatelessWidget {
  const _Categories({super.key, required this.onLaunch});

  final void Function(AppInfo) onLaunch;

  @override
  Widget build(BuildContext context) {
    final scope = LauncherScope.of(context);
    final groups = scope.store.byCategory().entries.toList();
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.98,
      ),
      itemCount: groups.length,
      itemBuilder: (context, i) => FadeSlideIn(
        delay: Duration(milliseconds: 30 * i),
        offset: 10,
        child: _CategoryCard(id: groups[i].key, apps: groups[i].value, onLaunch: onLaunch),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.id, required this.apps, required this.onLaunch});

  final String id;
  final List<AppInfo> apps;
  final void Function(AppInfo) onLaunch;

  void _open(BuildContext context) {
    final s = LauncherScope.strings(context);
    showSkinSheet(context, (sheet) {
      final skin = Skin.of(sheet);
      return ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(sheet).height * 0.7),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(s.category(id), style: skin.t(20, weight: FontWeight.w600)),
            const SizedBox(height: 14),
            Flexible(
              child: GridView.count(
                shrinkWrap: true,
                crossAxisCount: 4,
                mainAxisSpacing: 14,
                childAspectRatio: 0.82,
                children: [
                  for (final a in apps)
                    AppIcon(
                      app: a,
                      size: 54,
                      showLabel: true,
                      isNew: false,
                      accent: skin.accent,
                      onTap: () {
                        Navigator.pop(sheet);
                        onLaunch(a);
                      },
                      onLongPress: () => showAppSheet(context, a),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final s = LauncherScope.strings(context);
    final preview = apps.take(4).toList();
    return Pressable(
      onTap: () => _open(context),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: skin.isPulse ? Hud.bg : skin.surface,
          borderRadius: BorderRadius.circular(skin.isPulse ? 0 : 24),
          border: Border.all(color: skin.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                children: [
                  for (final a in preview)
                    GestureDetector(
                      onTap: () => onLaunch(a),
                      child: LayoutBuilder(
                        builder: (_, box) => AppIconImage(package: a.package, size: box.maxWidth),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(children: [
              Expanded(
                child: Text(s.category(id),
                    maxLines: 1, overflow: TextOverflow.ellipsis, style: skin.t(15, weight: FontWeight.w500)),
              ),
              Text(s.n(apps.length), style: skin.t(13, color: skin.dim)),
            ]),
          ],
        ),
      ),
    );
  }
}

// ── A–Z with a wave letter scrubber ──
class _AtoZ extends StatefulWidget {
  const _AtoZ({super.key, required this.onLaunch});

  final void Function(AppInfo) onLaunch;

  @override
  State<_AtoZ> createState() => _AtoZState();
}

class _AtoZState extends State<_AtoZ> {
  static const _headerH = 36.0;
  static const _rowH = 60.0;
  static const _letterH = 18.0;

  final _scroll = ScrollController();
  int? _active;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final scope = LauncherScope.of(context);
    final hidden = scope.settings.hidden.toSet();
    final apps = scope.store.apps.where((a) => !hidden.contains(a.package)).toList()..sort(AppsStore.byLabel);

    // Flatten into headers + rows with fixed heights so letters can jump.
    final items = <Object>[];
    final letters = <String>[];
    final offsets = <double>[];
    var y = 0.0;
    String? last;
    for (final a in apps) {
      if (a.initial != last) {
        last = a.initial;
        letters.add(last);
        offsets.add(y);
        items.add(last);
        y += _headerH;
      }
      items.add(a);
      y += _rowH;
    }

    void jump(double dy) {
      if (letters.isEmpty) return;
      final i = (dy / _letterH).floor().clamp(0, letters.length - 1);
      if (i != _active) {
        HapticFeedback.selectionClick();
        setState(() => _active = i);
        final max = _scroll.position.maxScrollExtent;
        _scroll.jumpTo(offsets[i].clamp(0.0, max));
      }
    }

    return Stack(
      children: [
        ListView.builder(
          controller: _scroll,
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 48, 32),
          itemCount: items.length,
          itemBuilder: (context, i) {
            final it = items[i];
            if (it is String) {
              return SizedBox(
                height: _headerH,
                child: Align(
                  alignment: AlignmentDirectional.bottomStart,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(it, style: skin.t(13, weight: FontWeight.w600, color: skin.accent)),
                  ),
                ),
              );
            }
            final a = it as AppInfo;
            return _AppRow(app: a, onTap: () => widget.onLaunch(a));
          },
        ),
        PositionedDirectional(
          end: 4,
          top: 0,
          bottom: 0,
          child: Center(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragStart: (d) => jump(d.localPosition.dy),
              onVerticalDragUpdate: (d) => jump(d.localPosition.dy),
              onVerticalDragEnd: (_) => setState(() => _active = null),
              onTapDown: (d) => jump(d.localPosition.dy),
              onTapUp: (_) => setState(() => _active = null),
              child: SizedBox(
                width: 36,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (var i = 0; i < letters.length; i++) _letter(skin, letters[i], i),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_active != null && _active! < letters.length)
          PositionedDirectional(
            end: 72,
            top: 0,
            bottom: 0,
            child: Center(
              child: Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: skin.accent,
                  shape: skin.isPulse ? BoxShape.rectangle : BoxShape.circle,
                ),
                child: Text(letters[_active!], style: skin.t(30, weight: FontWeight.w600, color: skin.onAccent)),
              ),
            ),
          ),
      ],
    );
  }

  /// The wave: letters near the finger grow and slide inwards.
  Widget _letter(Skin skin, String l, int i) {
    final d = _active == null ? 99 : (i - _active!).abs();
    final scale = switch (d) { 0 => 1.9, 1 => 1.45, 2 => 1.15, _ => 1.0 };
    final shift = switch (d) { 0 => -30.0, 1 => -18.0, 2 => -7.0, _ => 0.0 };
    final dir = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    return SizedBox(
      height: _letterH,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(dir * shift, 0, 0),
        child: AnimatedScale(
          duration: const Duration(milliseconds: 120),
          scale: scale,
          child: Text(l,
              textAlign: TextAlign.center,
              style: skin.t(11,
                  weight: d == 0 ? FontWeight.w700 : FontWeight.w500,
                  color: d == 0 ? skin.accent : (d < 3 ? skin.text : skin.dim))),
        ),
      ),
    );
  }
}

// ── Recent ──
class _Recent extends StatelessWidget {
  const _Recent({super.key, required this.onLaunch});

  final void Function(AppInfo) onLaunch;

  @override
  Widget build(BuildContext context) {
    final scope = LauncherScope.of(context);
    final s = scope.settings.s;
    final apps = scope.store.recent();
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      itemCount: apps.length,
      itemBuilder: (context, i) {
        final a = apps[i];
        return _AppRow(
          app: a,
          subtitle: a.installed > 0 ? s.installedOn(DateTime.fromMillisecondsSinceEpoch(a.installed)) : null,
          onTap: () => onLaunch(a),
        );
      },
    );
  }
}
