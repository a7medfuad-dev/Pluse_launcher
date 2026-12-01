import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

enum SkinId { fiber, pulse, glass, daylight }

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
  static const accents = <Color>[Color(0xFF00E5FF), Color(0xFF39FF88), Color(0xFFFF9F1C), Color(0xFFFF3B5C)];

  static Color accentOf(BuildContext context) => Skin.of(context).accent;

  static TextStyle mono({double size = 12, FontWeight weight = FontWeight.w400, Color color = text, double spacing = 0}) =>
      GoogleFonts.jetBrainsMono(fontSize: size, fontWeight: weight, color: color, letterSpacing: spacing);

  static List<BoxShadow> glow(Color c, {double strength = 0.3, double blur = 14}) =>
      [BoxShadow(color: c.withValues(alpha: strength), blurRadius: blur)];
}

/// Fiber theme colours.
class Fiber {
  static const ink = Color(0xFF0F1B2D);
  static const surface = Color(0xFF172741);
  static const line = Color(0xFF2A3D5C);
  static const text = Color(0xFFEAF0F7);
  static const dim = Color(0xFF9AAAC0);
  static const danger = Color(0xFFE03C31);

  /// TIA-598 fibre colours that read well on ink.
  static const strands = <Color>[
    Color(0xFF1E6FD9), Color(0xFFF28C28), Color(0xFF2FA84F),
    Color(0xFFF2C230), Color(0xFFE03C31), Color(0xFF3CC8C8),
  ];
}

class Glass {
  static const bg = Color(0xFF071423);
  static const accents = <Color>[Color(0xFF14C8B4), Color(0xFFFF8A3D), Color(0xFF4C8DFF), Color(0xFFE8F0F2)];
}

class Daylight {
  static const bg = Color(0xFFEEF1F5);
  static const accents = <Color>[Color(0xFF1E5BD8), Color(0xFFD9641C), Color(0xFF1F8A4C), Color(0xFFB8322A)];
}

/// The active look, reachable anywhere with `Skin.of(context)`.
class Skin extends ThemeExtension<Skin> {
  const Skin({
    required this.id,
    required this.brightness,
    required this.bg,
    required this.surface,
    required this.line,
    required this.text,
    required this.dim,
    required this.danger,
    required this.accent,
    required this.accents,
    required this.font,
    required this.radius,
  });

  final SkinId id;
  final Brightness brightness;
  final Color bg, surface, line, text, dim, danger, accent;
  final List<Color> accents;
  final String font;
  final double radius;

  bool get isPulse => id == SkinId.pulse;
  bool get isGlass => id == SkinId.glass;
  bool get isLight => brightness == Brightness.light;

  /// Text colour that reads on top of the accent.
  Color get onAccent =>
      accent.computeLuminance() > 0.45 ? const Color(0xFF0B1220) : Colors.white;

  /// Background plate for themed and legacy icons.
  Color get iconPlate => switch (id) {
        SkinId.fiber => const Color(0xFF1D2F4C),
        SkinId.pulse => const Color(0xFF0A1A20),
        SkinId.glass => const Color(0x33FFFFFF),
        SkinId.daylight => Colors.white,
      };

  static Skin of(BuildContext context) => Theme.of(context).extension<Skin>()!;

  static List<Color> accentsFor(SkinId id) => switch (id) {
        SkinId.fiber => Fiber.strands,
        SkinId.pulse => Hud.accents,
        SkinId.glass => Glass.accents,
        SkinId.daylight => Daylight.accents,
      };

  static int defaultAccent(SkinId id) => id == SkinId.fiber ? 1 : 0;

  static Skin build(SkinId id, int accentIndex) {
    final list = accentsFor(id);
    final accent = list[accentIndex.clamp(0, list.length - 1)];
    return switch (id) {
      SkinId.pulse => Skin(
          id: id, brightness: Brightness.dark, bg: Hud.bg, surface: Hud.panel, line: Hud.line,
          text: Hud.text, dim: Hud.dim, danger: Hud.danger, accent: accent, accents: list,
          font: 'IBM Plex Sans Arabic', radius: 0),
      SkinId.glass => Skin(
          id: id, brightness: Brightness.dark, bg: Glass.bg, surface: const Color(0x29FFFFFF),
          line: const Color(0x40FFFFFF), text: const Color(0xFFF2F6F8), dim: const Color(0xFFC9D6E0),
          danger: const Color(0xFFFF6B6B), accent: accent, accents: list, font: 'Readex Pro', radius: 28),
      SkinId.daylight => Skin(
          id: id, brightness: Brightness.light, bg: Daylight.bg, surface: Colors.white,
          line: const Color(0xFFD5DCE6), text: const Color(0xFF14213A), dim: const Color(0xFF55657C),
          danger: const Color(0xFFB8322A), accent: accent, accents: list, font: 'Readex Pro', radius: 22),
      SkinId.fiber => Skin(
          id: id, brightness: Brightness.dark, bg: Fiber.ink, surface: Fiber.surface, line: Fiber.line,
          text: Fiber.text, dim: Fiber.dim, danger: Fiber.danger, accent: accent, accents: list,
          font: 'Readex Pro', radius: 22),
    };
  }

  TextStyle t(double size,
          {FontWeight weight = FontWeight.w400, Color? color, double? height, double spacing = 0, bool shadows = false}) =>
      GoogleFonts.getFont(font,
          fontSize: size,
          fontWeight: weight,
          color: color ?? text,
          height: height,
          letterSpacing: spacing,
          shadows: shadows ? const [Shadow(color: Color(0x99000000), blurRadius: 6)] : null);

  SystemUiOverlayStyle get overlay => SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: Colors.transparent,
        statusBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
        statusBarBrightness: isLight ? Brightness.light : Brightness.dark,
        systemNavigationBarIconBrightness: isLight ? Brightness.dark : Brightness.light,
      );

  ThemeData toTheme() {
    final base = isLight ? ThemeData.light(useMaterial3: true) : ThemeData.dark(useMaterial3: true);
    final scheme = isLight
        ? ColorScheme.light(primary: accent, onPrimary: onAccent, surface: surface, error: danger)
        : ColorScheme.dark(primary: accent, onPrimary: onAccent, surface: surface, error: danger);
    return base.copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: scheme,
      textTheme: GoogleFonts.getTextTheme(font, base.textTheme).apply(bodyColor: text, displayColor: text),
      iconTheme: IconThemeData(color: text),
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      appBarTheme: AppBarTheme(
        backgroundColor: bg,
        foregroundColor: text,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: overlay,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: accent,
        selectionColor: accent.withValues(alpha: 0.3),
        selectionHandleColor: accent,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isLight ? text : (isGlass ? const Color(0xFF16263A) : surface),
        contentTextStyle: t(14, color: isLight ? bg : text),
        behavior: SnackBarBehavior.floating,
      ),
      // Snappy, consistent page transitions everywhere.
      pageTransitionsTheme: const PageTransitionsTheme(builders: {
        TargetPlatform.android: ZoomPageTransitionsBuilder(),
      }),
      extensions: [this],
    );
  }

  @override
  Skin copyWith() => this;

  @override
  Skin lerp(ThemeExtension<Skin>? other, double t) => other is Skin && t >= 0.5 ? other : this;
}
