import 'package:flutter/material.dart';

import '../core/app_info.dart';
import '../core/settings.dart';
import '../core/system_channel.dart';
import '../core/theme.dart';

Future<void> showSkinSheet(BuildContext context, WidgetBuilder builder) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black54,
    isScrollControlled: true,
    builder: (context) {
      final skin = Skin.of(context);
      return Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
          decoration: BoxDecoration(
            color: skin.surface,
            borderRadius: BorderRadius.circular(skin.isPulse ? 0 : 28),
            border: Border.all(
                color: skin.isPulse ? skin.accent.withValues(alpha: 0.5) : skin.line),
            boxShadow: skin.isPulse ? Hud.glow(skin.accent, strength: 0.2, blur: 24) : null,
          ),
          child: SafeArea(top: false, child: builder(context)),
        ),
      );
    },
  );
}

class SheetButton extends StatelessWidget {
  const SheetButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
    this.last = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final c = color ?? skin.text;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: skin.line)),
        ),
        child: Row(children: [
          Icon(icon, size: 20, color: c),
          const SizedBox(width: 12),
          Text(label, style: skin.t(15, color: c)),
        ]),
      ),
    );
  }
}

/// Long-press on any app (page, bar or search).
Future<void> showAppSheet(BuildContext context, AppInfo app, LauncherSettings settings) {
  final docked = settings.inDock(app.package);
  final hidden = settings.isHidden(app.package);
  return showSkinSheet(context, (sheet) {
    final skin = Skin.of(sheet);
    return Column(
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
                Text(app.label, style: skin.t(17, weight: FontWeight.w600)),
                Text(app.package,
                    textDirection: TextDirection.ltr,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: skin.t(11, color: skin.dim)),
              ],
            ),
          ),
        ]),
        const SizedBox(height: 8),
        SheetButton(
          icon: docked ? Icons.remove_circle_outline : Icons.add_circle_outline,
          label: docked ? 'شيله من الشريط الثابت' : 'أضفه للشريط الثابت',
          onTap: () {
            final ok = settings.toggleDock(app.package);
            Navigator.pop(sheet);
            if (!ok) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text('الشريط ممتلئ. شيل تطبيق منه أول (الحد ${LauncherSettings.maxDock}).'),
              ));
            }
          },
        ),
        SheetButton(
          icon: hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          label: hidden ? 'إظهار بالصفحات' : 'إخفاء من الصفحات',
          onTap: () {
            settings.toggleHidden(app.package);
            Navigator.pop(sheet);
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
          color: skin.danger,
          last: true,
          onTap: () {
            Navigator.pop(sheet);
            SystemChannel.uninstall(app.package);
          },
        ),
      ],
    );
  });
}
