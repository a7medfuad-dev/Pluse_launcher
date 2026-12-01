import 'package:flutter/material.dart';

import '../core/app_info.dart';
import '../core/scope.dart';
import '../core/theme.dart';
import 'icon_shape.dart';
import 'motion.dart';

/// Just the icon, in the chosen shape (and themed colours if switched on).
class AppIconImage extends StatelessWidget {
  const AppIconImage({super.key, required this.package, required this.size, this.accent});

  final String package;
  final double size;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final scope = LauncherScope.of(context);
    final skin = Skin.of(context);
    final shape = scope.settings.iconShape;
    final themed = scope.settings.themedIcons;
    final tint = accent ?? skin.accent;
    return RepaintBoundary(
      child: SizedBox.square(
        dimension: size,
        child: ListenableBuilder(
          listenable: scope.icons,
          builder: (context, _) {
            final e = scope.icons.get(package);
            Widget content;
            if (e == null) {
              content = ColoredBox(color: skin.iconPlate);
            } else if (themed && e.mono != null) {
              content = ColoredBox(
                color: Color.alphaBlend(tint.withValues(alpha: skin.isLight ? 0.14 : 0.16), skin.iconPlate),
                child: Image(image: e.mono!, color: tint, colorBlendMode: BlendMode.srcIn, fit: BoxFit.cover, filterQuality: FilterQuality.medium, gaplessPlayback: true),
              );
            } else if (e.adaptive) {
              content = Image(image: e.full, fit: BoxFit.cover, filterQuality: FilterQuality.medium, gaplessPlayback: true);
            } else {
              content = ColoredBox(
                color: skin.iconPlate,
                child: Padding(
                  padding: EdgeInsets.all(size * 0.14),
                  child: Image(image: e.full, filterQuality: FilterQuality.medium, gaplessPlayback: true),
                ),
              );
            }
            return ClipPath(clipper: IconShapeClipper(shape), child: content);
          },
        ),
      ),
    );
  }
}

/// Icon + name + "new" dot, with press feedback.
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
    return Semantics(
      button: true,
      label: app.label,
      child: Pressable(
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
                    AppIconImage(package: app.package, size: size, accent: accent),
                    if (isNew)
                      PositionedDirectional(
                        top: -2,
                        start: -2,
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
                      style: skin.t(12, shadows: skin.isGlass),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
