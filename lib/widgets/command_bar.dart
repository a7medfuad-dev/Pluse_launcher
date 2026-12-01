import 'package:flutter/material.dart';

import '../core/theme.dart';

/// The ">_" bar at the bottom of the home screen. Tapping opens the drawer.
class CommandBar extends StatefulWidget {
  const CommandBar({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  State<CommandBar> createState() => _CommandBarState();
}

class _CommandBarState extends State<CommandBar>
    with SingleTickerProviderStateMixin {
  late final _blink = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 900))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _blink.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Hud.accentOf(context);
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        height: 52,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: Hud.bg,
          border: Border.all(color: accent),
          boxShadow: Hud.glow(accent, strength: 0.25),
        ),
        child: Row(
          children: [
            Text('>_', style: Hud.mono(size: 14, color: accent)),
            const SizedBox(width: 10),
            FadeTransition(
              opacity: _blink,
              child: Container(width: 2, height: 18, color: accent),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text('اكتب أمر أو اسم تطبيق',
                  style: Hud.ar(size: 14, color: Hud.dim)),
            ),
          ],
        ),
      ),
    );
  }
}
