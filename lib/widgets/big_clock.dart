import 'dart:async';

import 'package:flutter/material.dart';

import '../core/scope.dart';
import '../core/theme.dart';

/// Page-one clock for Fiber, Glass and Daylight.
class BigClock extends StatefulWidget {
  const BigClock({super.key, required this.accent});

  final Color accent;

  @override
  State<BigClock> createState() => _BigClockState();
}

class _BigClockState extends State<BigClock> {
  DateTime _now = DateTime.now();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Only rebuild when the minute changes.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      final n = DateTime.now();
      if (n.minute != _now.minute) setState(() => _now = n);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _two(int v) => v.toString().padLeft(2, '0');

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    final scope = LauncherScope.of(context);
    final s = scope.settings.s;
    final time = Text('${_two(_now.hour)}:${_two(_now.minute)}',
        textDirection: TextDirection.ltr,
        style: skin.t(skin.isGlass ? 64 : 88,
            weight: skin.isGlass ? FontWeight.w300 : FontWeight.w200, height: 1, spacing: -3, shadows: skin.isGlass));
    final info = ListenableBuilder(
      listenable: scope.stats,
      builder: (_, __) => Text(
        scope.stats.charging ? s.charging(scope.stats.battery) : s.battery(scope.stats.battery),
        style: skin.t(14, color: skin.dim, shadows: skin.isGlass),
      ),
    );

    if (skin.isGlass) {
      return Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 8),
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 18),
          decoration: BoxDecoration(
            color: skin.surface,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: skin.line),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(s.weekday(_now), style: skin.t(14, color: skin.dim)),
                    Text(s.dayMonth(_now), style: skin.t(20, weight: FontWeight.w500)),
                    info,
                  ],
                ),
                const SizedBox(width: 36),
                time,
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              time,
              const SizedBox(height: 8),
              Text(s.date(_now), style: skin.t(16, weight: FontWeight.w500)),
              const SizedBox(height: 2),
              info,
              const SizedBox(height: 12),
              AnimatedContainer(
                duration: const Duration(milliseconds: 400),
                width: 72,
                height: 2,
                decoration: BoxDecoration(color: widget.accent, borderRadius: BorderRadius.circular(1)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
