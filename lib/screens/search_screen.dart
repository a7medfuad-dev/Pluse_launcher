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
import 'settings_screen.dart';

class _Command {
  const _Command(this.name, this.label, this.icon, this.run);
  final String name;
  final String label;
  final IconData icon;
  final VoidCallback run;
}

/// Swipe up from home: search every app (hidden ones too) or run a command.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.settings, required this.store});

  final LauncherSettings settings;
  final AppsStore store;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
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
        _Command('settings', 'إعدادات اللانچر', Icons.tune, () {
          Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => SettingsScreen(settings: widget.settings, store: widget.store)));
        }),
        _Command('home', 'اجعله اللانچر الافتراضي', Icons.home_outlined,
            SystemChannel.homeSettings),
        _Command('system', 'إعدادات الموبايل', Icons.settings_outlined,
            SystemChannel.systemSettings),
        _Command('refresh', 'تحديث قائمة التطبيقات', Icons.refresh, widget.store.refresh),
      ];

  List<_Command> get _matchingCommands {
    final s = _q.substring(1).trim().toLowerCase();
    return _commands.where((c) => c.name.startsWith(s)).toList();
  }

  List<AppInfo> get _matchingApps {
    final list = widget.store.apps.where((a) => a.matches(_q)).toList()
      ..sort((a, b) => a.label.toLowerCase().compareTo(b.label.toLowerCase()));
    return list;
  }

  Future<void> _launch(AppInfo app) async {
    HapticFeedback.selectionClick();
    widget.settings.markSeen(app.package);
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
    final skin = Skin.of(context);
    final body = SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        child: Column(
          children: [
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onVerticalDragEnd: (d) {
                if ((d.primaryVelocity ?? 0) > 250) Navigator.pop(context);
              },
              child: Column(children: [
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: skin.line,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 14),
                _field(skin),
                const SizedBox(height: 14),
              ]),
            ),
            Expanded(
              child: _isCommand
                  ? _commandList(skin)
                  : ListenableBuilder(
                      listenable: Listenable.merge([widget.store, widget.settings]),
                      builder: (context, _) => _appList(skin),
                    ),
            ),
          ],
        ),
      ),
    );
    return Scaffold(
      backgroundColor: skin.bg,
      body: skin.isPulse ? HudBackground(child: body) : body,
    );
  }

  Widget _field(Skin skin) => Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 16),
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
              autofocus: true,
              style: skin.t(15),
              textInputAction: TextInputAction.go,
              onSubmitted: _submit,
              decoration: InputDecoration.collapsed(
                hintText: 'ابحث عن تطبيق، أو اكتب > للأوامر',
                hintStyle: skin.t(15, color: skin.dim),
              ),
            ),
          ),
          if (_q.isNotEmpty)
            IconButton(
              tooltip: 'مسح',
              onPressed: _query.clear,
              icon: Icon(Icons.close, size: 18, color: skin.dim),
            ),
        ]),
      );

  Widget _appList(Skin skin) {
    if (widget.store.loading) {
      return Center(child: CircularProgressIndicator(color: skin.accent, strokeWidth: 2));
    }
    final apps = _matchingApps;
    if (apps.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 40),
        child: Text('ماكو تطبيق باسم "$_q"', style: skin.t(14, color: skin.dim)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: apps.length,
      itemBuilder: (context, i) {
        final app = apps[i];
        final row = _AppRow(
          app: app,
          hidden: widget.settings.isHidden(app.package),
          onTap: () => _launch(app),
          onLongPress: () => showAppSheet(context, app, widget.settings),
        );
        return i < 12
            ? FadeSlideIn(
                key: ValueKey(app.package),
                delay: Duration(milliseconds: 20 * i),
                offset: 8,
                child: row,
              )
            : row;
      },
    );
  }

  Widget _commandList(Skin skin) {
    final cmds = _matchingCommands;
    return Column(children: [
      for (final c in cmds)
        Pressable(
          onTap: c.run,
          child: Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: skin.line))),
            child: Row(children: [
              Icon(c.icon, size: 20, color: skin.accent),
              const SizedBox(width: 14),
              Expanded(child: Text(c.label, style: skin.t(15))),
              Text('>${c.name}',
                  textDirection: TextDirection.ltr,
                  style: skin.t(12, color: skin.dim)),
            ]),
          ),
        ),
    ]);
  }
}

class _AppRow extends StatelessWidget {
  const _AppRow({
    required this.app,
    required this.hidden,
    required this.onTap,
    required this.onLongPress,
  });

  final AppInfo app;
  final bool hidden;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Pressable(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        child: Row(children: [
          Image.memory(app.icon,
              width: 42, height: 42, gaplessPlayback: true, filterQuality: FilterQuality.medium),
          const SizedBox(width: 14),
          Expanded(
            child: Text(app.label,
                maxLines: 1, overflow: TextOverflow.ellipsis, style: skin.t(15)),
          ),
          if (hidden) Text('مخفي', style: skin.t(12, color: skin.dim)),
        ]),
      ),
    );
  }
}
