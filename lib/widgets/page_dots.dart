import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Page indicator. In Fiber each page is a fibre strand of its own colour;
/// the current one stretches out.
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.page, required this.accent});

  final int count;
  final int page;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    return Semantics(
      label: 'الصفحة ${page + 1} من $count',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: i == page ? 28 : 10,
              height: 4,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(skin.isPulse ? 0 : 2),
                color: skin.isPulse
                    ? (i == page ? accent : Hud.line)
                    : Fiber.strands[i % Fiber.strands.length]
                        .withValues(alpha: i == page ? 1 : 0.5),
              ),
            ),
        ],
      ),
    );
  }
}
