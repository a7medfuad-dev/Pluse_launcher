import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum SkinId { fiber, pulse }

/// Pulse HUD constants (used by the HUD-only widgets).
class Hud {
  static const bg = Color(0xFF04090C);
  static const panel = Color(0xFF0A161B);
  static const line = Color(0xFF16404C);
  static const track = Color(0xFF0F2A33);
  static const text = Color(0xFFDFF8FF);
  static const dim = Color(0xFF7FA6B2);
  static const amber = Color(0xFFFF9F1C);
  static const danger = Color(0xFFFF3B5C);

  static const accents = <Color>[
    Color(0xFF00E5FF),
    Color(0xFF39FF88),
    Color(0xFFFF9F1C),
    Color(0xFFFF3B5C),
  ];
  static const accentNames = ['سماوي', 'أخضر', 'كهرماني', 'أحمر'];

  static Color accentOf(BuildContext context) => Skin.of(context).accent;

  static TextStyle mono({
    double size = 12,
    FontWeight weight = FontWeight.w400,
    Color color = text,
    double spacing = 0,
  }) =>
      GoogleFonts.jetBrainsMono(
          fontSize: size, fontWeight: weight, color: color, letterSpacing: spacing);

  static TextStyle ar({double size = 15, FontWeight weight = FontWeight.w400, Color color = text}) =>
      GoogleFonts.ibmPlexSansArabic(fontSize: size, fontWeight: weight, color: color);

  static List<BoxShadow> glow(Color c, {double strength = 0.3, double blur = 14}) =>
      [BoxShadow(color: c.withValues(alpha: strength), blurRadius: blur)];
}

/// Fiber theme: ink-blue ground, topographic contours, fibre colour code.
class Fiber {
  static const ink = Color(0xFF0F1B2D);
  static const surface = Color(0xFF172741);
  static const line = Color(0xFF2A3D5C);
  static const text = Color(0xFFEAF0F7);
  static const dim = Color(0xFF9AAAC0);
  static const danger = Color(0xFFE03C31);

  /// TIA-598 fibre colours that read well on ink.
  static const strands = <Color>[
    Color(0xFF1E6FD9), // blue
    Color(0xFFF28C28), // orange
    Color(0xFF2FA84F), // green
    Color(0xFFF2C230), // yellow
    Color(0xFFE03C31), // red
    Color(0xFF3CC8C8), // aqua
  ];
  static const strandNames = ['أزرق', 'برتقالي', 'أخضر', 'أصفر', 'أحمر', 'فيروزي'];
}

/// The active look, reachable anywhere with `Skin.of(context)`.
class Skin extends ThemeExtension<Skin> {
  const Skin({
    required this.id,
    required this.bg,
    required this.surface,
    required this.line,
    required this.text,
    required this.dim,
    required this.danger,
    required this.accent,
    required this.accents,
    required this.accentNames,
    required this.font,
    required this.radius,
  });

  final SkinId id;
  final Color bg, surface, line, text, dim, danger, accent;
  final List<Color> accents;
  final List<String> accentNames;
  final String font;
  final double radius;

  bool get isPulse => id == SkinId.pulse;

  static Skin of(BuildContext context) => Theme.of(context).extension<Skin>()!;

  static Skin build(SkinId id, int accentIndex) {
    if (id == SkinId.pulse) {
      return Skin(
        id: id,
        bg: Hud.bg,
        surface: Hud.panel,
        line: Hud.line,
        text: Hud.text,
        dim: Hud.dim,
        danger: Hud.danger,
        accent: Hud.accents[accentIndex.clamp(0, Hud.accents.length - 1)],
        accents: Hud.accents,
        accentNames: Hud.accentNames,
        font: 'IBM Plex Sans Arabic',
        radius: 0,
      );
    }
    return Skin(
      id: id,
      bg: Fiber.ink,
      surface: Fiber.surface,
      line: Fiber.line,
      text: Fiber.text,
      dim: Fiber.dim,
      danger: Fiber.danger,
      accent: Fiber.strands[accentIndex.clamp(0, Fiber.strands.length - 1)],
      accents: Fiber.strands,
      accentNames: Fiber.strandNames,
      font: 'Readex Pro',
      radius: 22,
    );
  }

  TextStyle t(double size,
          {FontWeight weight = FontWeight.w400,
          Color? color,
          double? height,
          double spacing = 0}) =>
      GoogleFonts.getFont(font,
          fontSize: size,
          fontWeight: weight,
          color: color ?? text,
          height: height,
          letterSpacing: spacing);

  ThemeData toTheme() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.dark(primary: accent, surface: surface, error: danger),
      textTheme: GoogleFonts.getTextTheme(font, base.textTheme)
          .apply(bodyColor: text, displayColor: text),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: accent,
        selectionColor: accent.withValues(alpha: 0.3),
        selectionHandleColor: accent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: surface,
        contentTextStyle: t(14),
        behavior: SnackBarBehavior.floating,
      ),
      extensions: [this],
    );
  }

  @override
  Skin copyWith() => this;

  @override
  Skin lerp(ThemeExtension<Skin>? other, double t) =>
      other is Skin && t >= 0.5 ? other : this;
}
