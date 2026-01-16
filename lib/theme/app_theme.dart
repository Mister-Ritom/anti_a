import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Midnight Palette
  static const Color midnightBlack = Color(0xFF0F111A);
  static const Color midnightBlue = Color(0xFF121421);
  static const Color accentCyan = Color(0xFF00F0FF);
  static const Color accentPurple = Color(0xFFBC13FE);
  static const Color accentOrange = Color(0xFFFF8700);

  // Standard Palette (Softer, Material-like)
  static const Color standardBlack = Color(0xFF121212);
  static const Color standardSurface = Color(0xFF1E1E1E);
  static const Color standardCyan = Color(0xFF4FC3F7); // Light Blue 300
  static const Color standardPurple = Color(0xFFBA68C8); // Purple 300
  static const Color standardOrange = Color(0xFFFFB74D); // Orange 300

  static ThemeData get midnightTheme {
    return _buildTheme(
      brightness: Brightness.dark,
      scaffoldBg: midnightBlack,
      surface: midnightBlue,
      primary: accentCyan,
      secondary: accentPurple,
      extension: const AppColorsExtension(
        mainGradient: LinearGradient(colors: [accentOrange, accentPurple], begin: Alignment.topLeft, end: Alignment.bottomRight),
        impulseGradient: LinearGradient(colors: [accentCyan, Color(0xFF0057FF)], begin: Alignment.centerLeft, end: Alignment.centerRight),
        surfaceGradient: LinearGradient(colors: [Color(0xFF1A1D2D), Color(0xFF151725)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        glassBorder: Colors.white10,
        subtleCardColor: Color(0xFF1A1D2D),
        accentColor: accentCyan,
      ),
    );
  }

  static ThemeData get standardTheme {
    return _buildTheme(
      brightness: Brightness.dark,
      scaffoldBg: standardBlack,
      surface: standardSurface,
      primary: standardCyan,
      secondary: standardPurple,
      extension: const AppColorsExtension(
        mainGradient: LinearGradient(colors: [Color(0xFF424242), Color(0xFF303030)], begin: Alignment.topLeft, end: Alignment.bottomRight), // Subtle grey gradient
        impulseGradient: LinearGradient(colors: [standardCyan, Color(0xFF0288D1)], begin: Alignment.centerLeft, end: Alignment.centerRight),
        surfaceGradient: LinearGradient(colors: [Color(0xFF2C2C2C), Color(0xFF1E1E1E)], begin: Alignment.topCenter, end: Alignment.bottomCenter),
        glassBorder: Colors.white12,
        subtleCardColor: Color(0xFF2C2C2C),
        accentColor: standardCyan,
      ),
    );
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required Color scaffoldBg,
    required Color surface,
    required Color primary,
    required Color secondary,
    required AppColorsExtension extension,
  }) {
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: scaffoldBg,
      primaryColor: primary,
      extensions: [extension],
      colorScheme: ColorScheme.dark(
        primary: primary,
        secondary: secondary,
        surface: surface,
        onSurface: Colors.white,
      ),
      textTheme: GoogleFonts.interTextTheme(ThemeData.dark().textTheme).apply(
        bodyColor: Colors.white,
        displayColor: Colors.white,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: extension.subtleCardColor,
        hintStyle: const TextStyle(color: Color(0xFFB0B3C7)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
           borderRadius: BorderRadius.circular(16),
           borderSide: BorderSide(color: primary, width: 1),
        ),
      ),
      useMaterial3: true,
    );
  }
}

@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  final LinearGradient mainGradient;
  final LinearGradient impulseGradient;
  final LinearGradient surfaceGradient;
  final Color glassBorder;
  final Color subtleCardColor;
  final Color accentColor;

  const AppColorsExtension({
    required this.mainGradient,
    required this.impulseGradient,
    required this.surfaceGradient,
    required this.glassBorder,
    required this.subtleCardColor,
    required this.accentColor,
  });

  @override
  AppColorsExtension copyWith({
    LinearGradient? mainGradient,
    LinearGradient? impulseGradient,
    LinearGradient? surfaceGradient,
    Color? glassBorder,
    Color? subtleCardColor,
    Color? accentColor,
  }) {
    return AppColorsExtension(
      mainGradient: mainGradient ?? this.mainGradient,
      impulseGradient: impulseGradient ?? this.impulseGradient,
      surfaceGradient: surfaceGradient ?? this.surfaceGradient,
      glassBorder: glassBorder ?? this.glassBorder,
      subtleCardColor: subtleCardColor ?? this.subtleCardColor,
      accentColor: accentColor ?? this.accentColor,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) {
      return this;
    }
    return AppColorsExtension(
      mainGradient: LinearGradient.lerp(mainGradient, other.mainGradient, t)!,
      impulseGradient: LinearGradient.lerp(impulseGradient, other.impulseGradient, t)!,
      surfaceGradient: LinearGradient.lerp(surfaceGradient, other.surfaceGradient, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      subtleCardColor: Color.lerp(subtleCardColor, other.subtleCardColor, t)!,
      accentColor: Color.lerp(accentColor, other.accentColor, t)!,
    );
  }
}
