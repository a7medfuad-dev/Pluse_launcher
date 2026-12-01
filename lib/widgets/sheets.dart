import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_info.dart';
import '../core/settings.dart';
import '../core/system_channel.dart';
import '../core/theme.dart';

Future<void> showHudSheet(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    isScrollControlled: true,
    builder: (context) {
      final accent = Hud.accentOf(context);
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
          decoration: BoxDecoration(
            color: Hud.panel,
            border: Border.all(color: accent.withValues(alpha: 0.5)),
            boxShadow: Hud.glow(accent, strength: 0.2, blur: 24),
          ),
          child: SafeArea(top: false, child: builder(context)),
        ),
      );
    },
  );
}

class SheetTitle extends StatelessWidget {
  const SheetTitle(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Text(text,
      textDirection: TextDirection.ltr,
      style: Hud.mono(size: 11, color: Hud.dim, spacing: 2));
}

class SheetButton extends StatelessWidget {
  const SheetButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = color ?? Hud.text;
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Hud.line))),
        child: Row(children: [
          Icon(icon, size: 20, color: c),
          const SizedBox(width: 12),
          Text(label, style: Hud.ar(size: 15, color: c)),
        ]),
      ),
    );
  }
}

/// Long-press on the home screen, or the ">theme" command.
Future<void> showSettingsSheet(BuildContext context, LauncherSettings settings) {
  return showHudSheet(
    context,
    (context) => ListenableBuilder(
      listenable: settings,
      builder: (context, _) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SheetTitle('SYSTEM // THEME'),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              for (var i = 0; i < Hud.accents.length; i++)
                GestureDetector(
                  onTap: () {
                    HapticFeedback.selectionClick();
                    settings.setAccent(i);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Hud.accents[i],
                      border: Border.all(
                        color: i == settings.accentIndex
                            ? Colors.white
                            : Colors.transparent,
                        width: 3,
                      ),
                      boxShadow: Hud.glow(Hud.accents[i],
                          strength: i == settings.accentIndex ? 0.7 : 0.2,
                          blur: i == settings.accentIndex ? 18 : 6),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          SheetButton(
            icon: Icons.home_outlined,
            label: 'اجعله اللانچر الافتراضي',
            onTap: SystemChannel.homeSettings,
          ),
          SheetButton(
            icon: Icons.settings_outlined,
            label: 'إعدادات النظام',
            onTap: SystemChannel.systemSettings,
          ),
        ],
      ),
    ),
  );
}

/// Long-press on any app (home tile or drawer row).
Future<void> showAppSheet(
    BuildContext context, AppInfo app, LauncherSettings settings) {
  final pinned = settings.isFavorite(app.package);
  return showHudSheet(
    context,
    (sheet) => Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          Image.memory(app.icon, width: 44, height: 44, gaplessPlayback: true),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(app.label, style: Hud.ar(size: 17, weight: FontWeight.w600)),
                Text(app.package,
                    textDirection: TextDirection.ltr,
                    overflow: TextOverflow.ellipsis,
                    style: Hud.mono(size: 10, color: Hud.dim)),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 8),
        SheetButton(
          icon: pinned ? Icons.push_pin : Icons.push_pin_outlined,
          label: pinned ? 'إزالة من الشاشة الرئيسية' : 'تثبيت بالشاشة الرئيسية',
          onTap: () async {
            final ok = await settings.toggleFavorite(app.package);
            if (!sheet.mounted) return;
            Navigator.pop(sheet);
            if (!ok && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(
                    'الشاشة الرئيسية ممتلئة (${LauncherSettings.maxFavorites} تطبيقات)'),
              ));
            }
          },
        ),
        SheetButton(
          icon: Icons.info_outline,
          label: 'معلومات التطبيق',
          onTap: () {
            Navigator.pop(sheet);
            SystemChannel.appInfo(app.package);
          },
        ),
        SheetButton(
          icon: Icons.delete_outline,
          label: 'إلغاء التثبيت',
          color: Hud.danger,
          onTap: () {
            Navigator.pop(sheet);
            SystemChannel.uninstall(app.package);
          },
        ),
      ],
    ),
  );
}
