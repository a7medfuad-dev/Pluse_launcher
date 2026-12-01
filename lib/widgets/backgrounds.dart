import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'hud_background.dart';

/// Draws [n] wobbly topographic loops around [c].
void drawContours(Canvas canvas, Offset c, int n, double base, double step, double seed, Paint paint) {
  for (var k = 0; k < n; k++) {
    final r = base + k * step;
    final path = Path();
    for (var i = 0; i <= 96; i++) {
      final a = i / 96 * 2 * math.pi;
      final rr = r * (1 + 0.13 * math.sin(3 * a + seed + k * 0.35) + 0.07 * math.sin(5 * a - seed * 1.7 + k * 0.2));
      final p = c + Offset(rr * math.cos(a), rr * 0.82 * math.sin(a));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(path..close(), paint);
  }
}

/// Paints the background for the current skin. Contours drift with the
/// page (parallax); everything else is static, so it costs nothing per frame.
class SkinBackground extends StatelessWidget {
  const SkinBackground({super.key, this.pager, required this.contours});

  final PageController? pager;
  final bool contours;

  @override
  Widget build(BuildContext context) {
    final skin = Skin.of(context);
    switch (skin.id) {
      case SkinId.pulse:
        return const HudBackground();
      case SkinId.glass:
        return RepaintBoundary(child: CustomPaint(size: Size.infinite, painter: GlassPainter(skin.accent)));
      case SkinId.fiber:
      case SkinId.daylight:
        if (!contours) return ColoredBox(color: skin.bg);
        final color = skin.isLight ? skin.line : Fiber.line;
        final p = pager;
        if (p == null) {
          return RepaintBoundary(
              child: CustomPaint(size: Size.infinite, painter: ContourPainter(shift: 0, bg: skin.bg, color: color)));
        }
        return RepaintBoundary(
          child: AnimatedBuilder(
            animation: p,
            builder: (_, __) {
              final page = p.hasClients && p.position.haveDimensions ? (p.page ?? 0) : 0.0;
              return CustomPaint(
                  size: Size.infinite, painter: ContourPainter(shift: page * 28, bg: skin.bg, color: color));
            },
          ),
        );
    }
  }
}

class ContourPainter extends CustomPainter {
  ContourPainter({required this.shift, required this.bg, required this.color});

  final double shift;
  final Color bg;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = bg);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..isAntiAlias = true
      ..color = color;
    final w = size.width, h = size.height;
    drawContours(canvas, Offset(w * 0.85 + shift, h * 0.28), 9, 24, w * 0.067, 0.4, paint);
    drawContours(canvas, Offset(w * 0.1 + shift * 0.6, h * 0.83), 8, 30, w * 0.072, 2.1, paint);
  }

  @override
  bool shouldRepaint(ContourPainter old) => old.shift != shift || old.bg != bg || old.color != color;
}

class GlassPainter extends CustomPainter {
  GlassPainter(this.accent);
  final Color accent;

  static void paintGlass(Canvas canvas, Size size, Color accent) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = Glass.bg);
    void blob(Offset c, double r, Color col, double a) {
      canvas.drawRect(
        Offset.zero & size,
        Paint()
          ..shader = RadialGradient(colors: [col.withValues(alpha: a), col.withValues(alpha: 0)])
              .createShader(Rect.fromCircle(center: c, radius: r)),
      );
    }

    blob(Offset(w * 0.15, h * 0.1), w * 0.9, accent, 0.9);
    blob(Offset(w * 0.9, h * 0.55), w * 0.85, const Color(0xFF1E6BFF), 0.8);
    blob(Offset(w * 0.2, h * 0.95), w * 0.7, const Color(0xFFFF8A3D), 0.7);
  }

  @override
  void paint(Canvas canvas, Size size) => paintGlass(canvas, size, accent);

  @override
  bool shouldRepaint(GlassPainter old) => old.accent != accent;
}
