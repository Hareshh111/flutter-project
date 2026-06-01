import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color _primary = Color(0xFF6C63FF);
  static const Color _secondary = Color(0xFFFF6584);
  static const Color _accent = Color(0xFF00D9A6);

  static final ColorScheme _lightScheme = ColorScheme.light(
    primary: _primary,
    secondary: _secondary,
    tertiary: _accent,
    surface: const Color(0xFFF8F9FE),
    onSurface: const Color(0xFF1A1D2E),
    surfaceContainerHighest: Colors.white,
    outline: Colors.grey.shade200,
  );

  static final ColorScheme _darkScheme = ColorScheme.dark(
    primary: _primary,
    secondary: _secondary,
    tertiary: _accent,
    surface: const Color(0xFF0F111D),
    onSurface: const Color(0xFFE8E9F0),
    surfaceContainerHighest: const Color(0xFF1C1F2E),
    outline: Colors.grey.shade800,
  );

  static ThemeData lightTheme = _buildTheme(_lightScheme);
  static ThemeData darkTheme = _buildTheme(_darkScheme);

  static ThemeData _buildTheme(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      textTheme: GoogleFonts.poppinsTextTheme().apply(
        bodyColor: scheme.onSurface,
        displayColor: scheme.onSurface,
      ),
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
        iconTheme: IconThemeData(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        color: isDark
            ? const Color(0xFF1C1F2E).withValues(alpha: 0.6)
            : Colors.white.withValues(alpha: 0.85),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF1C1F2E) : Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: _primary, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        hintStyle: GoogleFonts.poppins(fontSize: 14, color: scheme.onSurface.withValues(alpha: 0.4)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.poppins(fontSize: 15, fontWeight: FontWeight.w600),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: isDark ? const Color(0xFF1C1F2E).withValues(alpha: 0.95) : Colors.white.withValues(alpha: 0.95),
        selectedItemColor: _primary,
        unselectedItemColor: scheme.onSurface.withValues(alpha: 0.4),
        type: BottomNavigationBarType.fixed,
        elevation: 0,
        selectedLabelStyle: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w600),
        unselectedLabelStyle: GoogleFonts.poppins(fontSize: 11),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: isDark ? const Color(0xFF1C1F2E) : Colors.grey.shade100,
        selectedColor: _primary.withValues(alpha: 0.15),
        labelStyle: GoogleFonts.poppins(fontSize: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        side: BorderSide.none,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outline,
        thickness: 0.5,
      ),
    );
  }

  static List<BoxShadow> get cardShadow => [
    BoxShadow(
      color: _primary.withValues(alpha: 0.08),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: _primary.withValues(alpha: 0.04),
      blurRadius: 40,
      offset: const Offset(0, 16),
    ),
  ];

  static BoxDecoration glassDecoration({
    required BuildContext context,
    double blur = 20,
    double opacity = 0.1,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      borderRadius: BorderRadius.circular(20),
      color: isDark
          ? Colors.white.withValues(alpha: 0.05)
          : Colors.white.withValues(alpha: 0.7),
      border: Border.all(
        color: isDark
            ? Colors.white.withValues(alpha: 0.08)
            : Colors.white.withValues(alpha: 0.5),
      ),
      boxShadow: cardShadow,
    );
  }
}

class AppGradients {
  static const LinearGradient primary = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF8B83FF)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondary = LinearGradient(
    colors: [Color(0xFFFF6584), Color(0xFFFF8A9E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accent = LinearGradient(
    colors: [Color(0xFF00D9A6), Color(0xFF00E5B5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient surface = LinearGradient(
    colors: [Color(0xFFF8F9FE), Color(0xFFF0F1F8)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient darkSurface = LinearGradient(
    colors: [Color(0xFF0F111D), Color(0xFF151728)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
