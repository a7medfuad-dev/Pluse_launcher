import 'package:flutter/material.dart';

import '../core/app_info.dart';
import '../core/theme.dart';
import 'motion.dart';

class AppIcon extends StatelessWidget {
  const AppIcon({
    super.key,
    required this.app,
    required this.size,
    required this.showLabel,
    required this.isNew,
    required this.accent,
    required this.onTap,
    required this.onLongPress,
  });

  final AppInfo app;
  final double size;
  final bool showLabel;
  final bool isNew;
  final Color accent;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final image = Image.memory(app.icon,
        width: skin.isPulse ? size * 0.66 : size,
        height: skin.isPulse ? size * 0.66 : size,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium);
    return Pressable(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                clipBehavior: Clip.none,
                children: [
                  if (skin.isPulse)
                    Container(
                      width: size,
                      height: size,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.05),
                        border: Border.all(color: Hud.line),
                      ),
                      child: image,
                    )
                  else
                    image,
                  if (isNew)
                    PositionedDirectional(
                      top: -3,
                      start: -3,
                      child: Container(
                        width: 13,
                        height: 13,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: accent,
                          border: Border.all(color: skin.bg, width: 2),
                        ),
                      ),
                    ),
                ],
              ),
              if (showLabel) ...[
                const SizedBox(height: 6),
                SizedBox(
                  width: size + 26,
                  child: Text(
                    app.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: skin.t(12),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
