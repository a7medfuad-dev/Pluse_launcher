import 'package:flutter/material.dart';

import '../core/app_info.dart';
import '../core/theme.dart';
import 'motion.dart';

/// A pinned app on the home screen.
class HudTile extends StatelessWidget {
  const HudTile({
    super.key,
    required this.app,
    required this.code,
    required this.onTap,
    required this.onLongPress,
  });

  final AppInfo app;
  final String code;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final accent = Hud.accentOf(context);
    return Pressable(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: accent.withValues(alpha: 0.04),
          border: Border.all(color: Hud.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Image.memory(app.icon,
                    width: 24, height: 24, gaplessPlayback: true),
                const Spacer(),
                Text(code, style: Hud.mono(size: 11, color: Hud.dim)),
              ],
            ),
            Text(app.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Hud.ar(size: 14)),
          ],
        ),
      ),
    );
  }
}
