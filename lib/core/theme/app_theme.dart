import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color primary = Color(0x0D8B5A00 | 0xFF0D8B5A); // #0D8B5A Soft Green
  static const Color secondary = Color(0xFFD4AF37); // #D4AF37 Gold Accent
  
  // Light Theme Colors
  static const Color bgLight = Color(0xFFF8FAF7);
  static const Color cardLight = Colors.white;
  static const Color textLightPrimary = Color(0xFF1E2E28);
  static const Color textLightSecondary = Color(0xFF556961);
  
  // Dark Theme Colors
  static const Color bgDark = Color(0xFF101A16);
  static const Color cardDark = Color(0xFF1B2E26);
  static const Color textDarkPrimary = Color(0xFFECEFF1);
  static const Color textDarkSecondary = Color(0xFF90A4AE);

  static const Color completed = Color(0xFF78909C);
  static const Color current = Color(0xFF0D8B5A);
  static const Color upcoming = Color(0xFFD4AF37);
  static const Color missed = Color(0xFFD32F2F);
}

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.bgLight,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        background: AppColors.bgLight,
        surface: AppColors.cardLight,
      ),
      textTheme: GoogleFonts.outfitTextTheme().copyWith(
        titleLarge: GoogleFonts.outfit(
          color: AppColors.textLightPrimary,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: GoogleFonts.outfit(
          color: AppColors.textLightPrimary,
        ),
        bodyMedium: GoogleFonts.outfit(
          color: AppColors.textLightSecondary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardLight.withOpacity(0.9),
        elevation: 4,
        shadowColor: Colors.black12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: AppColors.primary,
      scaffoldBackgroundColor: AppColors.bgDark,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.primary,
        secondary: AppColors.secondary,
        background: AppColors.bgDark,
        surface: AppColors.cardDark,
      ),
      textTheme: GoogleFonts.outfitTextTheme(ThemeData.dark().textTheme).copyWith(
        titleLarge: GoogleFonts.outfit(
          color: AppColors.textDarkPrimary,
          fontWeight: FontWeight.bold,
        ),
        bodyLarge: GoogleFonts.outfit(
          color: AppColors.textDarkPrimary,
        ),
        bodyMedium: GoogleFonts.outfit(
          color: AppColors.textDarkSecondary,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.cardDark.withOpacity(0.85),
        elevation: 6,
        shadowColor: Colors.black38,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
    );
  }

  // Common styles
  static TextStyle arabicStyle({required double fontSize, Color? color, FontWeight? fontWeight}) {
    return GoogleFonts.amiri(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight ?? FontWeight.normal,
      height: 1.4,
    );
  }

  static BoxDecoration glassDecoration(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: isDark 
          ? AppColors.cardDark.withOpacity(0.4) 
          : Colors.white.withOpacity(0.6),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(
        color: isDark 
            ? Colors.white.withOpacity(0.08) 
            : Colors.white.withOpacity(0.4),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: isDark ? Colors.black26 : Colors.black12,
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}
