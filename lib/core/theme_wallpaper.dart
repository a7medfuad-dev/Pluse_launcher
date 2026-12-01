import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../widgets/backgrounds.dart';
import 'system_channel.dart';
import 'theme.dart';

/// Paints a wallpaper in the theme's colours and sets it for home and lock.
/// On Android 12+ the system builds its Material You palette from the
/// wallpaper, so Settings, the notification shade, the keyboard and many
/// apps pick up the theme's accent.
Future<bool> applyThemeToSystem(Skin skin) async {
  final view = WidgetsBinding.instance.platformDispatcher.views.first;
  var size = view.physicalSize;
  if (size.width > 1440) size = size * (1440 / size.width);
  final png = await renderThemeWallpaper(skin, size);
  return SystemChannel.setWallpaper(png);
}

Future<Uint8List> renderThemeWallpaper(Skin skin, Size size) async {
  final rec = ui.PictureRecorder();
  final c = Canvas(rec);
  final w = size.width, h = size.height;
  final rect = Offset.zero & size;

  void glow(Offset at, double r, Color col, double a) {
    c.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(colors: [col.withValues(alpha: a), col.withValues(alpha: 0)])
            .createShader(Rect.fromCircle(center: at, radius: r)),
    );
  }

  switch (skin.id) {
    case SkinId.glass:
      GlassPainter.paintGlass(c, size, skin.accent);
    case SkinId.pulse:
      c.drawRect(rect, Paint()..color = Hud.bg);
      glow(Offset(w * 0.5, h * 0.3), w * 0.8, skin.accent, 0.55);
      final grid = Paint()
        ..color = Hud.line.withValues(alpha: 0.5)
        ..strokeWidth = w / 540;
      for (var x = 0.0; x < w; x += w / 12) {
        c.drawLine(Offset(x, 0), Offset(x, h), grid);
      }
      for (var y = 0.0; y < h; y += w / 12) {
        c.drawLine(Offset(0, y), Offset(w, y), grid);
      }
      final ring = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w / 180
        ..color = skin.accent;
      c.drawCircle(Offset(w * 0.5, h * 0.3), w * 0.32, ring);
    case SkinId.fiber:
    case SkinId.daylight:
      c.drawRect(rect, Paint()..color = skin.bg);
      // A strong accent glow so the system picks the accent as its seed.
      glow(Offset(w * 0.85, h * 0.22), w * 0.95, skin.accent, skin.isLight ? 0.35 : 0.5);
      glow(Offset(w * 0.1, h * 0.85), w * 0.7, skin.accent, skin.isLight ? 0.2 : 0.3);
      final line = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = w / 400
        ..color = skin.accent.withValues(alpha: skin.isLight ? 0.35 : 0.45);
      drawContours(c, Offset(w * 0.85, h * 0.28), 9, w * 0.06, w * 0.067, 0.4, line);
      drawContours(c, Offset(w * 0.1, h * 0.83), 8, w * 0.08, w * 0.072, 2.1, line);
  }

  final img = await rec.endRecording().toImage(w.round(), h.round());
  final data = await img.toByteData(format: ui.ImageByteFormat.png);
  img.dispose();
  return data!.buffer.asUint8List();
}
