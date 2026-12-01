import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_info.dart';
import '../core/apps_store.dart';
import '../core/settings.dart';
import '../core/system_channel.dart';
import '../core/theme.dart';
import '../widgets/hud_background.dart';
import '../widgets/motion.dart';
import '../widgets/sheets.dart';

class _Command {
  const _Command(this.name, this.label, this.icon, this.run);
  final String name;
  final String label;
  final IconData icon;
  final VoidCallback run;
}

class DrawerScreen extends StatefulWidget {
  const DrawerScreen({super.key, required this.settings, required this.store});

  final LauncherSettings settings;
  final AppsStore store;

  @override
  State<DrawerScreen> createState() => _DrawerScreenState();
}

class _DrawerScreenState extends State<DrawerScreen> {
  final _query = TextEditingController();
  String _q = '';

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() => _q = _query.text.trim()));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  bool get _isCommand => _q.startsWith('>');

  List<_Command> get _commands => [
        _Command('theme', 'تغيير لون التمييز', Icons.palette_outlined,
            () => showSettingsSheet(context, widget.settings)),
        _Command('home', 'اجعله اللانچر الافتراضي', Icons.home_outlined,
            SystemChannel.homeSettings),
        _Command('settings', 'إعدادات النظام', Icons.settings_outlined,
            SystemChannel.systemSettings),
        _Command('refresh', 'تحديث قائمة التطبيقات', Icons.refresh,
            widget.store.refresh),
      ];

  List<_Command> get _matchingCommands {
    final s = _q.substring(1).trim().toLowerCase();
    return _commands.where((c) => c.name.startsWith(s)).toList();
  }

  List<AppInfo> get _matchingApps =>
      widget.store.apps.where((a) => a.matches(_q)).toList();

  Future<void> _launch(AppInfo app) async {
    HapticFeedback.selectionClick();
    await SystemChannel.launch(app.package);
    if (mounted) Navigator.pop(context);
  }

  void _submit(String _) {
    if (_isCommand) {
      final m = _matchingCommands;
      if (m.isNotEmpty) m.first.run();
    } else {
      final m = _matchingApps;
      if (m.isNotEmpty) _launch(m.first);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = Hud.accentOf(context);
    return Scaffold(
      body: HudBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
            child: Column(
              children: [
                // Swipe down on the header to close.
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragEnd: (d) {
                    if ((d.primaryVelocity ?? 0) > 250) Navigator.pop(context);
                  },
                  child: Column(children: [
                    Container(width: 40, height: 4, color: Hud.line),
                    const SizedBox(height: 14),
                    _searchField(accent),
                    const SizedBox(height: 14),
                  ]),
                ),
                Expanded(
                  child: _isCommand
                      ? _commandList(accent)
                      : ListenableBuilder(
                          listenable:
                              Listenable.merge([widget.store, widget.settings]),
                          builder: (context, _) => _appList(accent),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _searchField(Color accent) => Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          border: Border.all(color: accent),
          boxShadow: Hud.glow(accent, strength: 0.25),
          color: Hud.bg,
        ),
        child: Row(children: [
          Text('>_', style: Hud.mono(size: 14, color: accent)),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: _query,
              autofocus: true,
              style: Hud.ar(size: 15),
              textInputAction: TextInputAction.go,
              onSubmitted: _submit,
              decoration: InputDecoration.collapsed(
                hintText: 'ابحث… أو اكتب > للأوامر',
                hintStyle: Hud.ar(size: 15, color: Hud.dim),
              ),
            ),
          ),
          if (_q.isNotEmpty)
            GestureDetector(
              onTap: _query.clear,
              child: const Icon(Icons.close, size: 18, color: Hud.dim),
            ),
        ]),
      );

  Widget _header(String title, int count, Color accent) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(textDirection: TextDirection.ltr, children: [
          Text(title, style: Hud.mono(size: 11, color: Hud.dim, spacing: 2)),
          const Spacer(),
          Text(count.toString().padLeft(3, '0'),
              style: Hud.mono(size: 11, color: accent)),
        ]),
      );

  Widget _appList(Color accent) {
    if (widget.store.loading) {
      return Center(
          child: CircularProgressIndicator(color: accent, strokeWidth: 2));
    }
    final apps = _matchingApps;
    return Column(children: [
      _header('ALL APPS', apps.length, accent),
      Expanded(
        child: ListView.builder(
          padding: const EdgeInsets.only(bottom: 24),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          itemCount: apps.length,
          itemBuilder: (context, i) {
            final app = apps[i];
            final row = _AppRow(
              app: app,
              pinned: widget.settings.isFavorite(app.package),
              accent: accent,
              onTap: () => _launch(app),
              onLongPress: () => showAppSheet(context, app, widget.settings),
            );
            return i < 14
                ? FadeSlideIn(
                    key: ValueKey(app.package),
                    delay: Duration(milliseconds: 25 * i),
                    offset: 10,
                    child: row,
                  )
                : row;
          },
        ),
      ),
    ]);
  }

  Widget _commandList(Color accent) {
    final cmds = _matchingCommands;
    return Column(children: [
      _header('COMMANDS', cmds.length, accent),
      for (final c in cmds)
        Pressable(
          onTap: c.run,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Hud.line))),
            child: Row(children: [
              Icon(c.icon, size: 20, color: accent),
              const SizedBox(width: 14),
              Expanded(child: Text(c.label, style: Hud.ar(size: 15))),
              Text('>${c.name}',
                  textDirection: TextDirection.ltr,
                  style: Hud.mono(size: 12, color: Hud.dim)),
            ]),
          ),
        ),
    ]);
  }
}

class _AppRow extends StatelessWidget {
  const _AppRow({
    required this.app,
    required this.pinned,
    required this.accent,
    required this.onTap,
    required this.onLongPress,
  });

  final AppInfo app;
  final bool pinned;
  final Color accent;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
          child: Row(children: [
            Image.memory(app.icon,
                width: 40,
                height: 40,
                gaplessPlayback: true,
                filterQuality: FilterQuality.medium),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(app.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Hud.ar(size: 15)),
                  Text(app.package,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textDirection: TextDirection.ltr,
                      style: Hud.mono(size: 10, color: Hud.dim)),
                ],
              ),
            ),
            if (pinned) Icon(Icons.push_pin, size: 16, color: accent),
          ]),
        ),
      );
}
