import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Light Theme
  static ThemeData get lightTheme {
    const primaryColor = Color(0xFFD4AF37);
    const secondaryColor = Color(0xFFC19A6B);
    const backgroundColor = Color(0xFFFDFBF7);
    const onSurfaceColor = Color(0xFF1A1A1A);

    return ThemeData(
      brightness: Brightness.light,
      scaffoldBackgroundColor: backgroundColor,
      primaryColor: primaryColor,
      colorScheme: const ColorScheme.light(
        primary: primaryColor,
        secondary: secondaryColor,
        surface: Colors.white,
        background: backgroundColor,
        onSurface: onSurfaceColor,
        onPrimary: Colors.black,
      ),
      cardTheme: const CardThemeData(
        elevation: 8,
        shadowColor: Color(0x1A000000),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.playfairDisplay(
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: primaryColor,
          letterSpacing: 1,
        ),
        displayMedium: GoogleFonts.playfairDisplay(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: onSurfaceColor,
        ),
        bodyLarge: GoogleFonts.lato(fontSize: 16, color: const Color(0xFF2C2C2C)),
        bodyMedium: GoogleFonts.lato(fontSize: 14, color: const Color(0xFF4A4A4A)),
        labelLarge: GoogleFonts.lato(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
          color: const Color(0xFF6B6B6B),
        ),
      ),
      useMaterial3: true,
    );
  }

  // Dark Theme
  static ThemeData get darkTheme {
    const primaryColor = Color(0xFFD4AF37);
    const secondaryColor = Color(0xFFC19A6B);
    const backgroundColor = Color(0xFF000000);
    const surfaceColor = Color(0xFF1A1A1A);
    const onSurfaceColor = Color(0xFFE5E5E5);

    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: backgroundColor,
      primaryColor: primaryColor,
      colorScheme: const ColorScheme.dark(
        primary: primaryColor,
        secondary: secondaryColor,
        surface: surfaceColor,
        background: backgroundColor,
        onSurface: onSurfaceColor,
        onPrimary: Colors.black,
      ),
      cardTheme: const CardThemeData(
        elevation: 12,
        shadowColor: Color(0x1AD4AF37),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16))),
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.playfairDisplay(
          fontSize: 36,
          fontWeight: FontWeight.bold,
          color: primaryColor,
          letterSpacing: 1,
        ),
        displayMedium: GoogleFonts.playfairDisplay(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
        bodyLarge: GoogleFonts.lato(fontSize: 16, color: onSurfaceColor),
        bodyMedium: GoogleFonts.lato(fontSize: 14, color: const Color(0xFFB8B8B8)),
        labelLarge: GoogleFonts.lato(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          letterSpacing: 2,
          color: const Color(0xFF9A9A9A),
        ),
      ),
      useMaterial3: true,
    );
  }
}
