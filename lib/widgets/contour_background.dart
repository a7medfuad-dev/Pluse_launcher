import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';

/// Topographic contour lines. They drift a little as you swipe between
/// pages (parallax), driven by the page controller.
class ContourBackground extends StatelessWidget {
  const ContourBackground({super.key, required this.pager});

  final PageController pager;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: AnimatedBuilder(
          animation: pager,
          builder: (_, __) {
            final page = pager.hasClients && pager.position.haveDimensions
                ? (pager.page ?? 0)
                : 0.0;
            return CustomPaint(
              size: Size.infinite,
              painter: _ContourPainter(shift: page * 28),
            );
          },
        ),
      );
}

class _ContourPainter extends CustomPainter {
  _ContourPainter({required this.shift});

  final double shift;

  void _loops(Canvas canvas, Offset c, int n, double base, double step,
      double seed, Paint paint) {
    for (var k = 0; k < n; k++) {
      final r = base + k * step;
      final path = Path();
      for (var i = 0; i <= 96; i++) {
        final a = i / 96 * 2 * math.pi;
        final rr = r *
            (1 +
                0.13 * math.sin(3 * a + seed + k * 0.35) +
                0.07 * math.sin(5 * a - seed * 1.7 + k * 0.2));
        final p = c + Offset(rr * math.cos(a), rr * 0.82 * math.sin(a));
        i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(path..close(), paint);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Fiber.line.withValues(alpha: 0.9);
    final w = size.width, h = size.height;
    // RTL pages move leftwards, so the contours slide the other way.
    _loops(canvas, Offset(w * 0.85 + shift, h * 0.28), 9, 24, w * 0.067, 0.4, paint);
    _loops(canvas, Offset(w * 0.1 + shift * 0.6, h * 0.83), 8, 30, w * 0.072, 2.1, paint);
  }

  @override
  bool shouldRepaint(_ContourPainter old) => old.shift != shift;
}
