import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/scope.dart';
import 'clock_ring.dart';
import 'stat_bar.dart';

/// Pulse HUD's page-one widget: ring clock and live system bars.
class PulseHeader extends StatelessWidget {
  const PulseHeader({super.key});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final stats = LauncherScope.of(context).stats;
          final ring = math.max(120.0, math.min(box.maxHeight - 52, 220.0));
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ClockRing(size: ring),
              const SizedBox(height: 12),
              ListenableBuilder(
                listenable: stats,
                builder: (_, __) {
                  final (mu, mt) = stats.memory;
                  final (du, dt) = stats.disk;
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      textDirection: TextDirection.ltr,
                      children: [
                        Expanded(child: StatBar(label: 'BAT', value: '${stats.battery}%', fraction: stats.battery / 100)),
                        const SizedBox(width: 10),
                        Expanded(child: StatBar(label: 'RAM', value: '${(mu * 100 / mt).round()}%', fraction: mu / mt)),
                        const SizedBox(width: 10),
                        Expanded(child: StatBar(label: 'DSK', value: '${(du * 100 / dt).round()}%', fraction: du / dt)),
                        const SizedBox(width: 10),
                        Expanded(child: StatBar(label: 'NET', value: stats.net, fraction: stats.netLevel)),
                      ],
                    ),
                  );
                },
              ),
            ],
          );
        },
      );
}
