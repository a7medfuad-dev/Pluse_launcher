import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/scope.dart';
import '../core/theme.dart';

/// The big animated clock: seconds arc (accent), hour arc (amber),
/// a rotating dashed ring and a pulsing glow.
class ClockRing extends StatefulWidget {
  const ClockRing({super.key, this.size = 236});

  final double size;

  @override
  State<ClockRing> createState() => _ClockRingState();
}

class _ClockRingState extends State<ClockRing> with TickerProviderStateMixin {
  late final _spin =
      AnimationController(vsync: this, duration: const Duration(seconds: 24))
        ..repeat();
  late final _pulse = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1600))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _spin.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Hud.accentOf(context);
    return SizedBox.square(
      dimension: widget.size,
      child: AnimatedBuilder(
        animation: Listenable.merge([_spin, _pulse]),
        builder: (context, _) {
          final now = DateTime.now();
          return Stack(
            alignment: Alignment.center,
            children: [
              Positioned.fill(
                child: CustomPaint(
                  painter: _RingPainter(
                    now: now,
                    spin: _spin.value,
                    pulse: Curves.easeInOut.transform(_pulse.value),
                    accent: accent,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    textDirection: TextDirection.ltr,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('${_two(now.hour)}:${_two(now.minute)}',
                          style: Hud.mono(size: 52, weight: FontWeight.w300, spacing: -1)),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10, left: 2),
                        child: Text(_two(now.second),
                            style: Hud.mono(size: 14, color: accent)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(LauncherScope.strings(context).date(now), style: Skin.of(context).t(13, color: Hud.dim)),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({
    required this.now,
    required this.spin,
    required this.pulse,
    required this.accent,
  });

  final DateTime now;
  final double spin;
  final double pulse;
  final Color accent;

  static const _start = -math.pi / 2;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2 - 10;

    // Track
    canvas.drawCircle(
        c,
        r,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Hud.track);

    // Minute ticks
    final tick = Paint()
      ..color = Hud.line
      ..strokeWidth = 1.5;
    for (var i = 0; i < 60; i++) {
      final a = i * math.pi / 30;
      final dir = Offset(math.cos(a), math.sin(a));
      final len = i % 5 == 0 ? 8.0 : 3.0;
      canvas.drawLine(c + dir * (r - 8), c + dir * (r - 8 - len), tick);
    }

    // Seconds arc with glow
    final sec = now.second + now.millisecond / 1000;
    final sweep = 2 * math.pi * sec / 60;
    final rect = Rect.fromCircle(center: c, radius: r);
    canvas.drawArc(
        rect,
        _start,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8
          ..strokeCap = StrokeCap.round
          ..color = accent.withValues(alpha: 0.2 + 0.25 * pulse)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8));
    canvas.drawArc(
        rect,
        _start,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = accent);
    final headA = _start + sweep;
    canvas.drawCircle(c + Offset(math.cos(headA), math.sin(headA)) * r,
        3.5 + 2 * pulse, Paint()..color = accent);

    // Rotating dashed ring
    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Hud.line;
    final rect2 = Rect.fromCircle(center: c, radius: r * 0.8);
    for (var i = 0; i < 48; i++) {
      canvas.drawArc(rect2, spin * 2 * math.pi + i * 2 * math.pi / 48, 0.05, false, dash);
    }

    // Hour arc
    final h = (now.hour % 12) + now.minute / 60;
    canvas.drawArc(
        Rect.fromCircle(center: c, radius: r * 0.68),
        _start,
        2 * math.pi * h / 12,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..color = Hud.amber);
  }

  @override
  bool shouldRepaint(_RingPainter old) => true;
}

String _two(int v) => v.toString().padLeft(2, '0');
