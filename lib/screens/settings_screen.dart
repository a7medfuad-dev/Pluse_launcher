import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/scope.dart';
import '../core/settings.dart';
import '../core/strings.dart';
import '../core/system_channel.dart';
import '../core/theme.dart';
import '../core/theme_wallpaper.dart';
import '../widgets/backgrounds.dart';
import '../widgets/icon_shape.dart';
import 'hidden_apps_screen.dart';

/// Theme studio + every launcher setting.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _applying = false;

  Future<void> _applyToSystem(Skin skin, S s) async {
    setState(() => _applying = true);
    final messenger = ScaffoldMessenger.of(context);
    var ok = false;
    try {
      ok = await applyThemeToSystem(skin);
    } catch (_) {}
    if (!mounted) return;
    setState(() => _applying = false);
    messenger.showSnackBar(SnackBar(content: Text(ok ? s.applied : s.applyFailed)));
  }

  @override
  Widget build(BuildContext context) {
    final st = LauncherScope.of(context).settings;
    return ListenableBuilder(
      listenable: st,
      builder: (context, _) {
        final skin = Skin.of(context);
        final s = st.s;
        return Scaffold(
          backgroundColor: skin.bg,
          appBar: AppBar(title: Text(s.settings, style: skin.t(22, weight: FontWeight.w500))),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
            children: [
              _Section(s.language, [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: _Segmented(
                    expand: true,
                    options: const ['العربية', 'English'],
                    selected: st.lang == Lang.en ? 1 : 0,
                    onChanged: (i) => st.lang = i == 1 ? Lang.en : Lang.ar,
                  ),
                ),
              ]),
              _Section(s.theme, [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.82,
                    children: [
                      for (final id in SkinId.values)
                        _ThemeCard(
                          id: id,
                          selected: st.skin == id,
                          title: switch (id) {
                            SkinId.fiber => 'Fiber',
                            SkinId.pulse => 'Pulse HUD',
                            SkinId.glass => 'Glass',
                            SkinId.daylight => 'Daylight',
                          },
                          subtitle: s.themeSub(id.name),
                          onTap: () => st.skin = id,
                        ),
                    ],
                  ),
                ),
              ]),
              _Section(s.accent, [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (var i = 0; i < skin.accents.length; i++)
                        _Swatch(color: skin.accents[i], selected: i == st.accentIndex, onTap: () => st.accentIndex = i),
                    ],
                  ),
                ),
                if (skin.id == SkinId.fiber)
                  _SwitchRow(label: s.perPage, sub: s.perPageSub, value: st.perPageAccent, onChanged: (v) => st.perPageAccent = v, last: true),
              ]),
              _Section(s.iconShape, [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      for (final sh in iconShapes)
                        _ShapeChip(shape: sh, label: s.shape(sh), selected: st.iconShape == sh, onTap: () => st.iconShape = sh),
                    ],
                  ),
                ),
                _SwitchRow(label: s.themedIcons, sub: s.themedIconsSub, value: st.themedIcons, onChanged: (v) => st.themedIcons = v, last: true),
              ]),
              _Section(s.grid, [
                _Row(label: s.columns, child: _Segmented(options: [s.n(4), s.n(5)], selected: st.columns == 5 ? 1 : 0, onChanged: (i) => st.columns = i == 1 ? 5 : 4)),
                _Row(label: s.rows, child: _Segmented(options: [s.n(5), s.n(6)], selected: st.rows == 6 ? 1 : 0, onChanged: (i) => st.rows = i == 1 ? 6 : 5)),
                _Row(
                  label: s.iconSize,
                  child: SizedBox(
                    width: 160,
                    child: Slider(
                      value: st.iconSize.clamp(44.0, 72.0),
                      min: 44,
                      max: 72,
                      divisions: 7,
                      activeColor: skin.accent,
                      inactiveColor: skin.line,
                      onChanged: (v) => st.iconSize = v,
                    ),
                  ),
                ),
                _SwitchRow(label: s.labels, value: st.showLabels, onChanged: (v) => st.showLabels = v, last: true),
              ]),
              _Section(s.apps, [
                _Row(label: s.order, child: _Segmented(options: [s.byInstall, s.alphabetical], selected: st.alphabetical ? 1 : 0, onChanged: (i) => st.alphabetical = i == 1)),
                _Row(label: s.newApps, sub: s.newAppsSub, child: Text(s.lastPage, style: skin.t(14, color: skin.dim))),
                _Row(
                  label: s.hiddenApps,
                  last: true,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const HiddenAppsScreen())),
                  child: Text(s.hiddenCount(st.hidden.length), style: skin.t(14, color: skin.accent)),
                ),
              ]),
              _Section(s.background, [
                if (skin.id == SkinId.fiber || skin.id == SkinId.daylight)
                  _SwitchRow(label: s.contours, value: st.contours, onChanged: (v) => st.contours = v),
                _SwitchRow(label: s.dock, sub: s.dockSub, value: st.showDock, onChanged: (v) => st.showDock = v, last: true),
              ]),
              _Section(s.systemColors, [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _QuickSettingsPreview(skin: skin),
                      const SizedBox(height: 12),
                      Text(s.systemColorsBody, style: skin.t(14, height: 1.6)),
                      const SizedBox(height: 14),
                      _PrimaryButton(
                        label: _applying ? s.applying : s.applyToSystem,
                        onPressed: _applying ? null : () => _applyToSystem(skin, s),
                      ),
                    ],
                  ),
                ),
                _Row(label: s.darkMode, sub: s.darkModeSub, last: true, onTap: SystemChannel.displaySettings, child: Icon(Icons.open_in_new, size: 18, color: skin.dim)),
              ]),
              _Section(s.gestures, [
                _Row(label: s.swipeUp, child: Text(s.gLibrary, style: skin.t(14, color: skin.dim))),
                _Row(label: s.swipeDown, child: Text(s.gNotifications, style: skin.t(14, color: skin.dim))),
                _Row(label: s.longPress, last: true, child: Text(s.gCustomise, style: skin.t(14, color: skin.dim))),
              ]),
              const SizedBox(height: 22),
              _PrimaryButton(label: s.makeDefault, onPressed: SystemChannel.homeSettings),
            ],
          ),
        );
      },
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({required this.label, required this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return SizedBox(
      height: 52,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: skin.accent,
          foregroundColor: skin.onAccent,
          disabledBackgroundColor: skin.accent.withValues(alpha: 0.5),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(skin.isPulse ? 0 : 26)),
        ),
        onPressed: onPressed,
        child: Text(label, style: skin.t(15, weight: FontWeight.w600, color: skin.onAccent)),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 4, bottom: 10),
            child: Text(title, style: skin.t(14, weight: FontWeight.w500, color: skin.dim)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
            decoration: BoxDecoration(
              color: skin.surface,
              borderRadius: BorderRadius.circular(skin.radius),
              border: Border.all(color: skin.line),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.child, this.sub, this.last = false, this.onTap});
  final String label;
  final String? sub;
  final Widget child;
  final bool last;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 56),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(border: last ? null : Border(bottom: BorderSide(color: skin.line))),
        child: Row(children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(label, style: skin.t(15)),
                if (sub != null) Text(sub!, style: skin.t(12, color: skin.dim)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          child,
        ]),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.label, required this.value, required this.onChanged, this.sub, this.last = false});
  final String label;
  final String? sub;
  final bool value;
  final ValueChanged<bool> onChanged;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return _Row(
      label: label,
      sub: sub,
      last: last,
      onTap: () => onChanged(!value),
      child: Switch(
        value: value,
        onChanged: onChanged,
        activeTrackColor: skin.accent,
        inactiveTrackColor: skin.line,
        thumbColor: WidgetStatePropertyAll(value ? skin.onAccent : Colors.white),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.options, required this.selected, required this.onChanged, this.expand = false});
  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final r = skin.isPulse ? 0.0 : 12.0;
    Widget seg(int i) => GestureDetector(
          onTap: () {
            HapticFeedback.selectionClick();
            onChanged(i);
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            constraints: const BoxConstraints(minWidth: 44, minHeight: 40),
            padding: const EdgeInsets.symmetric(horizontal: 14),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: i == selected ? skin.accent : Colors.transparent,
              borderRadius: BorderRadius.circular(r == 0 ? 0 : 10),
            ),
            child: Text(options[i],
                style: skin.t(14,
                    weight: i == selected ? FontWeight.w600 : FontWeight.w400,
                    color: i == selected ? skin.onAccent : skin.text)),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: skin.isLight ? skin.bg : Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(r),
      ),
      child: Row(
        mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
        children: [for (var i = 0; i < options.length; i++) expand ? Expanded(child: seg(i)) : seg(i)],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.selected, required this.onTap});
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: Border.all(color: selected ? skin.text : Colors.transparent, width: 3),
          ),
        ),
      ),
    );
  }
}

class _ShapeChip extends StatelessWidget {
  const _ShapeChip({required this.shape, required this.label, required this.selected, required this.onTap});
  final String shape;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        child: Column(children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: selected ? skin.text : Colors.transparent, width: 2),
            ),
            child: ClipPath(
              clipper: IconShapeClipper(shape),
              child: Container(width: 46, height: 46, color: selected ? skin.accent : skin.line),
            ),
          ),
          const SizedBox(height: 6),
          Text(label, style: skin.t(11, color: selected ? skin.text : skin.dim)),
        ]),
      ),
    );
  }
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({required this.id, required this.selected, required this.title, required this.subtitle, required this.onTap});
  final SkinId id;
  final bool selected;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final preview = Skin.build(id, Skin.defaultAccent(id));
    return Semantics(
      selected: selected,
      button: true,
      child: GestureDetector(
        onTap: () {
          HapticFeedback.mediumImpact();
          onTap();
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: selected ? skin.accent : skin.line, width: selected ? 3 : 1),
                ),
                child: Theme(
                  data: preview.toTheme(),
                  child: Stack(children: [
                    const Positioned.fill(child: SkinBackground(contours: true)),
                    Positioned(
                      top: 12,
                      left: 12,
                      right: 12,
                      child: Text('21:47',
                          textDirection: TextDirection.ltr,
                          textAlign: TextAlign.right,
                          style: id == SkinId.pulse
                              ? Hud.mono(size: 22, color: preview.accent)
                              : preview.t(28, weight: FontWeight.w200, shadows: id == SkinId.glass)),
                    ),
                    Positioned(
                      left: 12,
                      right: 12,
                      bottom: 12,
                      child: Row(children: [
                        for (var i = 0; i < 4; i++)
                          Expanded(
                            child: Container(
                              height: 22,
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              decoration: BoxDecoration(
                                color: i == 0 ? preview.accent : preview.surface,
                                borderRadius: BorderRadius.circular(id == SkinId.pulse ? 0 : 8),
                                border: id == SkinId.pulse ? Border.all(color: Hud.line) : null,
                              ),
                            ),
                          ),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(title, style: skin.t(14, weight: FontWeight.w500)),
            Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: skin.t(12, color: skin.dim)),
          ],
        ),
      ),
    );
  }
}

/// A small mock of Android's quick settings in the current accent.
class _QuickSettingsPreview extends StatelessWidget {
  const _QuickSettingsPreview({required this.skin});
  final Skin skin;

  @override
  Widget build(BuildContext context) {
    final tiles = [
      (Icons.wifi, 'Wi-Fi', true),
      (Icons.signal_cellular_alt, 'Data', true),
      (Icons.airplanemode_active, 'Flight', false),
      (Icons.alarm, 'Alarm', false),
    ];
    final tone = Color.alphaBlend(skin.accent.withValues(alpha: 0.12), skin.isLight ? Colors.white : const Color(0xFF1B2333));
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: tone, borderRadius: BorderRadius.circular(18)),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
        childAspectRatio: 3.2,
        children: [
          for (final t in tiles)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: t.$3 ? skin.accent : skin.line,
                borderRadius: BorderRadius.circular(26),
              ),
              child: Row(children: [
                Icon(t.$1, size: 18, color: t.$3 ? skin.onAccent : skin.text),
                const SizedBox(width: 8),
                Text(t.$2, textDirection: TextDirection.ltr, style: skin.t(13, color: t.$3 ? skin.onAccent : skin.text)),
              ]),
            ),
        ],
      ),
    );
  }
}
