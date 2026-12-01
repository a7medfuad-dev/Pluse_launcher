import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/apps_store.dart';
import '../core/arabic_date.dart';
import '../core/settings.dart';
import '../core/system_channel.dart';
import '../core/theme.dart';
import 'hidden_apps_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.settings, required this.store});

  final LauncherSettings settings;
  final AppsStore store;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final skin = Skin.of(context);
        final s = settings;
        return Scaffold(
          backgroundColor: skin.bg,
          appBar: AppBar(
            backgroundColor: skin.bg,
            surfaceTintColor: Colors.transparent,
            title: Text('إعدادات اللانچر', style: skin.t(22, weight: FontWeight.w500)),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
            children: [
              _Section('الثيم', [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(children: [
                    Expanded(
                      child: _ThemeCard(
                        selected: s.skin == SkinId.fiber,
                        title: 'Fiber',
                        subtitle: 'خطوط كنتور وألوان الألياف',
                        preview: const _FiberPreview(),
                        onTap: () => s.skin = SkinId.fiber,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ThemeCard(
                        selected: s.skin == SkinId.pulse,
                        title: 'Pulse HUD',
                        subtitle: 'نيون وساعة دائرية',
                        preview: const _PulsePreview(),
                        onTap: () => s.skin = SkinId.pulse,
                      ),
                    ),
                  ]),
                ),
              ]),
              _Section('لون التمييز', [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      for (var i = 0; i < skin.accents.length; i++)
                        _Swatch(
                          color: skin.accents[i],
                          label: skin.accentNames[i],
                          selected: i == s.accentIndex,
                          onTap: () => s.accentIndex = i,
                        ),
                    ],
                  ),
                ),
                if (!skin.isPulse)
                  _SwitchRow(
                    label: 'يتغيّر ويه الصفحة',
                    sub: 'كل صفحة تاخذ لون شعيرتها',
                    value: s.perPageAccent,
                    onChanged: (v) => s.perPageAccent = v,
                    last: true,
                  ),
              ]),
              _Section('الشبكة والأيقونات', [
                _Row(
                  label: 'الأعمدة',
                  child: _Segmented(
                    options: [arabicDigits(4), arabicDigits(5)],
                    selected: s.columns == 5 ? 1 : 0,
                    onChanged: (i) => s.columns = i == 1 ? 5 : 4,
                  ),
                ),
                _Row(
                  label: 'الصفوف',
                  child: _Segmented(
                    options: [arabicDigits(5), arabicDigits(6)],
                    selected: s.rows == 6 ? 1 : 0,
                    onChanged: (i) => s.rows = i == 1 ? 6 : 5,
                  ),
                ),
                _Row(
                  label: 'حجم الأيقونة',
                  child: SizedBox(
                    width: 160,
                    child: Slider(
                      value: s.iconSize.clamp(44, 72),
                      min: 44,
                      max: 72,
                      divisions: 7,
                      activeColor: skin.accent,
                      inactiveColor: skin.line,
                      label: s.iconSize.round().toString(),
                      onChanged: (v) => s.iconSize = v,
                    ),
                  ),
                ),
                _SwitchRow(
                  label: 'أسماء التطبيقات',
                  value: s.showLabels,
                  onChanged: (v) => s.showLabels = v,
                  last: true,
                ),
              ]),
              _Section('التطبيقات', [
                _Row(
                  label: 'الترتيب',
                  child: _Segmented(
                    options: const ['حسب التنزيل', 'أبجدي'],
                    selected: s.alphabetical ? 1 : 0,
                    onChanged: (i) => s.alphabetical = i == 1,
                  ),
                ),
                _Row(
                  label: 'التطبيقات الجديدة',
                  sub: 'تنضاف تلقائياً وعليها نقطة لحد ما تفتحها',
                  child: Text('آخر صفحة', style: skin.t(14, color: skin.dim)),
                ),
                _Row(
                  label: 'التطبيقات المخفية',
                  last: true,
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => HiddenAppsScreen(settings: s, store: store))),
                  child: Text(
                    s.hidden.isEmpty ? 'ماكو' : '${arabicDigits(s.hidden.length)} تطبيقات',
                    style: skin.t(14, color: skin.accent),
                  ),
                ),
              ]),
              _Section('الخلفية', [
                if (!skin.isPulse)
                  _SwitchRow(
                    label: 'خطوط الكنتور',
                    value: s.contours,
                    onChanged: (v) => s.contours = v,
                  ),
                _SwitchRow(
                  label: 'الشريط الثابت',
                  sub: 'تطبيقات تظهر بكل الصفحات',
                  value: s.showDock,
                  onChanged: (v) => s.showDock = v,
                  last: true,
                ),
              ]),
              const SizedBox(height: 8),
              SizedBox(
                height: 52,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: skin.accent,
                    foregroundColor: skin.bg,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(skin.isPulse ? 0 : 26)),
                  ),
                  onPressed: SystemChannel.homeSettings,
                  child: Text('اجعله اللانچر الافتراضي',
                      style: skin.t(15, weight: FontWeight.w600, color: skin.bg)),
                ),
              ),
            ],
          ),
        );
      },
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
            padding: const EdgeInsets.only(bottom: 10, right: 4),
            child: Text(title, style: skin.t(14, weight: FontWeight.w500, color: skin.dim)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: skin.surface,
              borderRadius: BorderRadius.circular(skin.radius),
              border: Border.all(color: skin.line),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.label,
    required this.child,
    this.sub,
    this.last = false,
    this.onTap,
  });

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
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: skin.line)),
        ),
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
  const _SwitchRow({
    required this.label,
    required this.value,
    required this.onChanged,
    this.sub,
    this.last = false,
  });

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
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({required this.options, required this.selected, required this.onChanged});

  final List<String> options;
  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final r = skin.isPulse ? 0.0 : 12.0;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: skin.bg, borderRadius: BorderRadius.circular(r)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < options.length; i++)
            GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                onChanged(i);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                constraints: const BoxConstraints(minWidth: 44, minHeight: 38),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: i == selected ? skin.accent : Colors.transparent,
                  borderRadius: BorderRadius.circular(r == 0 ? 0 : 10),
                ),
                child: Text(
                  options[i],
                  style: skin.t(14,
                      weight: i == selected ? FontWeight.w600 : FontWeight.w400,
                      color: i == selected ? skin.bg : skin.text),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.color,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        label: label,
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
              border: Border.all(color: selected ? Colors.white : Colors.transparent, width: 3),
            ),
          ),
        ),
      );
}

class _ThemeCard extends StatelessWidget {
  const _ThemeCard({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.preview,
    required this.onTap,
  });

  final bool selected;
  final String title;
  final String subtitle;
  final Widget preview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return GestureDetector(
      onTap: () {
        HapticFeedback.mediumImpact();
        onTap();
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            height: 132,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color: selected ? skin.accent : skin.line, width: selected ? 2 : 1),
            ),
            child: preview,
          ),
          const SizedBox(height: 8),
          Text(title, style: skin.t(14, weight: FontWeight.w500)),
          Text(subtitle, style: skin.t(12, color: skin.dim)),
        ],
      ),
    );
  }
}

class _FiberPreview extends StatelessWidget {
  const _FiberPreview();

  @override
  Widget build(BuildContext context) => Container(
        color: Fiber.ink,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('21:47',
                textDirection: TextDirection.ltr,
                style: Skin.build(SkinId.fiber, 1).t(30, weight: FontWeight.w200)),
            Row(children: [
              for (final c in const [Color(0xFF2B5BA8), Color(0xFF1F7A5A), Color(0xFFB8612A), Color(0xFF45546E)])
                Expanded(
                  child: Container(
                    height: 18,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration:
                        BoxDecoration(color: c, borderRadius: BorderRadius.circular(6)),
                  ),
                ),
            ]),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < 3; i++)
                  Container(
                    width: i == 0 ? 16 : 6,
                    height: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    decoration: BoxDecoration(
                      color: Fiber.strands[i],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
}

class _PulsePreview extends StatelessWidget {
  const _PulsePreview();

  @override
  Widget build(BuildContext context) => Container(
        color: Hud.bg,
        alignment: Alignment.center,
        child: Container(
          width: 76,
          height: 76,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Hud.accents[0], width: 2),
            boxShadow: Hud.glow(Hud.accents[0], strength: 0.5, blur: 12),
          ),
          child: Text('21:47', style: Hud.mono(size: 14)),
        ),
      );
}
