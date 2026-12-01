import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Path for an icon shape inside [r].
Path iconShapePath(String shape, Rect r) {
  final w = r.width;
  switch (shape) {
    case 'circle':
      return Path()..addOval(r);
    case 'rounded':
      return Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(w * 0.22)));
    case 'teardrop':
      return Path()
        ..addRRect(RRect.fromRectAndCorners(r,
            topLeft: Radius.circular(w / 2),
            topRight: Radius.circular(w / 2),
            bottomRight: Radius.circular(w / 2),
            bottomLeft: Radius.circular(w * 0.12)));
    case 'square':
      return Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(w * 0.08)));
    default: // squircle (superellipse, n = 4)
      final p = Path();
      final c = r.center;
      final a = w / 2, b = r.height / 2;
      for (var i = 0; i <= 64; i++) {
        final t = i / 64 * 2 * math.pi;
        final ct = math.cos(t), st = math.sin(t);
        final x = c.dx + a * ct.sign * math.pow(ct.abs(), 0.5);
        final y = c.dy + b * st.sign * math.pow(st.abs(), 0.5);
        i == 0 ? p.moveTo(x, y) : p.lineTo(x, y);
      }
      return p..close();
  }
}

class IconShapeClipper extends CustomClipper<Path> {
  const IconShapeClipper(this.shape);
  final String shape;

  @override
  Path getClip(Size size) => iconShapePath(shape, Offset.zero & size);

  @override
  bool shouldReclip(IconShapeClipper old) => old.shape != shape;
}
