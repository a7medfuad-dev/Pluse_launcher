import 'package:flutter/material.dart';

import '../core/app_info.dart';
import '../core/theme.dart';
import 'motion.dart';

/// The fixed bar at the bottom, the same on every page.
class Dock extends StatelessWidget {
  const Dock({
    super.key,
    required this.apps,
    required this.iconSize,
    required this.accent,
    required this.onTap,
    required this.onLongPress,
  });

  final List<AppInfo> apps;
  final double iconSize;
  final Color accent;
  final void Function(AppInfo) onTap;
  final void Function(AppInfo) onLongPress;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: skin.isPulse ? Hud.bg : skin.surface,
        borderRadius: BorderRadius.circular(skin.isPulse ? 0 : 30),
        border: Border.all(color: skin.isPulse ? accent : skin.line),
        boxShadow: skin.isPulse ? Hud.glow(accent, strength: 0.2) : null,
      ),
      child: apps.isEmpty
          ? SizedBox(
              height: iconSize,
              child: Center(
                child: Text('ضغطة مطوّلة على أي تطبيق حتى تضيفه هنا',
                    style: skin.t(13, color: skin.dim)),
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                for (final a in apps)
                  Pressable(
                    onTap: () => onTap(a),
                    onLongPress: () => onLongPress(a),
                    child: Semantics(
                      label: a.label,
                      button: true,
                      child: Image.memory(a.icon,
                          width: iconSize,
                          height: iconSize,
                          gaplessPlayback: true,
                          filterQuality: FilterQuality.medium),
                    ),
                  ),
              ],
            ),
    );
  }
}
