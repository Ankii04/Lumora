import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class LumoraColors {
  // Primary Gradient Colors
  static const Color primary = Color(0xFFB16CEA);
  static const Color primaryDark = Color(0xFF7C3AED);
  static const Color secondary = Color(0xFFFF6B9D);
  static const Color accent = Color(0xFFFFD700);

  // Background
  static const Color background = Color(0xFF0D0D1A);
  static const Color surface = Color(0xFF161628);
  static const Color surfaceVariant = Color(0xFF1E1E35);
  static const Color card = Color(0xFF1A1A2E);

  // Glass
  static const Color glass = Color(0x1AFFFFFF);
  static const Color glassBorder = Color(0x33FFFFFF);

  // Text
  static const Color textPrimary = Color(0xFFF5F5FF);
  static const Color textSecondary = Color(0xFFAAAAAA);
  static const Color textHint = Color(0xFF666680);

  // Status
  static const Color online = Color(0xFF4CAF50);
  static const Color error = Color(0xFFFF5252);

  // Chat
  static const Color myBubble = Color(0xFF7C3AED);
  static const Color herBubble = Color(0xFF1E1E35);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFFB16CEA), Color(0xFFFF6B9D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient bgGradient = LinearGradient(
    colors: [Color(0xFF0D0D1A), Color(0xFF1A0A2E), Color(0xFF0D0D1A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF1E1E38), Color(0xFF16162A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: LumoraColors.background,
      colorScheme: const ColorScheme.dark(
        primary: LumoraColors.primary,
        secondary: LumoraColors.secondary,
        surface: LumoraColors.surface,
        error: LumoraColors.error,
        onPrimary: Colors.white,
        onSurface: LumoraColors.textPrimary,
      ),
      textTheme: GoogleFonts.poppinsTextTheme(ThemeData.dark().textTheme).copyWith(
        displayLarge: GoogleFonts.pacifico(color: LumoraColors.textPrimary, fontSize: 32),
        headlineLarge: GoogleFonts.poppins(color: LumoraColors.textPrimary, fontSize: 26, fontWeight: FontWeight.bold),
        headlineMedium: GoogleFonts.poppins(color: LumoraColors.textPrimary, fontSize: 22, fontWeight: FontWeight.w600),
        titleLarge: GoogleFonts.poppins(color: LumoraColors.textPrimary, fontSize: 18, fontWeight: FontWeight.w600),
        bodyLarge: GoogleFonts.poppins(color: LumoraColors.textPrimary, fontSize: 16),
        bodyMedium: GoogleFonts.poppins(color: LumoraColors.textSecondary, fontSize: 14),
        labelLarge: GoogleFonts.poppins(color: LumoraColors.textPrimary, fontSize: 14, fontWeight: FontWeight.w500),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.pacifico(color: LumoraColors.textPrimary, fontSize: 22),
        iconTheme: const IconThemeData(color: LumoraColors.textPrimary),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: LumoraColors.surface,
        selectedItemColor: LumoraColors.primary,
        unselectedItemColor: LumoraColors.textHint,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 20,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: LumoraColors.surfaceVariant,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: LumoraColors.glassBorder, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: LumoraColors.primary, width: 2),
        ),
        hintStyle: GoogleFonts.poppins(color: LumoraColors.textHint, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: LumoraColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          textStyle: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600),
          elevation: 8,
          shadowColor: LumoraColors.primary.withValues(alpha: 0.5),
        ),
      ),
      cardTheme: const CardThemeData(
        color: LumoraColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
          side: BorderSide(color: LumoraColors.glassBorder, width: 1),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: LumoraColors.surfaceVariant,
        contentTextStyle: GoogleFonts.poppins(color: LumoraColors.textPrimary),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

// Reusable gradient text widget
class GradientText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final Gradient gradient;

  const GradientText(
    this.text, {
    super.key,
    this.style,
    this.gradient = LumoraColors.primaryGradient,
  });

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (bounds) => gradient.createShader(
        Rect.fromLTWH(0, 0, bounds.width, bounds.height),
      ),
      child: Text(text, style: style),
    );
  }
}

// Glass card widget
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final double opacity;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.opacity = 0.08,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: opacity),
        borderRadius: borderRadius ?? BorderRadius.circular(20),
        border: Border.all(color: LumoraColors.glassBorder, width: 1),
      ),
      child: child,
    );
  }
}
