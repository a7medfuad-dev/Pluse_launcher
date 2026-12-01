import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Pulse HUD design tokens.
class Hud {
  static const bg = Color(0xFF04090C);
  static const panel = Color(0xFF0A161B);
  static const line = Color(0xFF16404C);
  static const track = Color(0xFF0F2A33);
  static const text = Color(0xFFDFF8FF);
  static const dim = Color(0xFF7FA6B2);
  static const amber = Color(0xFFFF9F1C);
  static const danger = Color(0xFFFF3B5C);

  /// Selectable neon accents (index saved in settings).
  static const accents = <Color>[
    Color(0xFF00E5FF), // cyan
    Color(0xFF39FF88), // green
    Color(0xFFFF9F1C), // amber
    Color(0xFFFF3B5C), // red
  ];

  static Color accentOf(BuildContext context) =>
      Theme.of(context).colorScheme.primary;

  static TextStyle mono({
    double size = 12,
    FontWeight weight = FontWeight.w400,
    Color color = text,
    double spacing = 0,
  }) =>
      GoogleFonts.jetBrainsMono(
          fontSize: size, fontWeight: weight, color: color, letterSpacing: spacing);

  static TextStyle ar({
    double size = 15,
    FontWeight weight = FontWeight.w400,
    Color color = text,
  }) =>
      GoogleFonts.ibmPlexSansArabic(fontSize: size, fontWeight: weight, color: color);

  static List<BoxShadow> glow(Color c, {double strength = 0.3, double blur = 14}) =>
      [BoxShadow(color: c.withValues(alpha: strength), blurRadius: blur)];

  static ThemeData theme(Color accent) {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.dark(
        primary: accent,
        secondary: amber,
        surface: panel,
        error: danger,
      ),
      textTheme: GoogleFonts.ibmPlexSansArabicTextTheme(base.textTheme)
          .apply(bodyColor: text, displayColor: text),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: accent,
        selectionColor: accent.withValues(alpha: 0.3),
        selectionHandleColor: accent,
      ),
    );
  }
}
