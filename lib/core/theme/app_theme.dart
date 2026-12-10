import 'package:material_ui/material_ui.dart';

/// NEXORA AI brand palette — premium dark navy + neon emerald, per Raj's
/// final UI reference (docs/ui-reference.png).
///
/// Deep Navy #101F2A, Emerald #0B6B4A, Bright (neon) Emerald #19A77A,
/// White #FFFFFF, Dark Surface #172B36, Light BG #F5F8F7.
class NexoraColors {
  NexoraColors._();

  static const Color deepNavy = Color(0xFF101F2A);
  static const Color emerald = Color(0xFF0B6B4A);
  static const Color brightEmerald = Color(0xFF19A77A);
  static const Color neonEmerald = Color(0xFF2EE6A8);
  static const Color white = Color(0xFFFFFFFF);
  static const Color darkSurface = Color(0xFF172B36);
  static const Color darkCard = Color(0xFF1B2F3D);
  static const Color lightBg = Color(0xFFF5F8F7);

  /// Soft tints derived from the palette (for chips / fills).
  static const Color emeraldTint = Color(0xFFD2F0E4);
  static const Color navyTint = Color(0xFFE3E9EC);
}

/// Emerald gradient used for primary buttons, the logo glow and accents —
/// the signature look of the reference design.
class NexoraGradients {
  NexoraGradients._();

  static const LinearGradient emerald = LinearGradient(
    colors: [Color(0xFF19A77A), Color(0xFF0B6B4A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient emeraldGlow = LinearGradient(
    colors: [Color(0xFF2EE6A8), Color(0xFF19A77A), Color(0xFF0B6B4A)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

/// Consistent spacing used across every screen.
class NexoraSpacing {
  NexoraSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
}

/// Material 3 dark-first + light themes for NEXORA AI.
///
/// Dark is the DEFAULT look (per the reference: deep navy background,
/// dark cards with subtle emerald-tinted borders, neon emerald accents).
/// System fonts only (no google_fonts) so release builds work offline.
/// Cards are rounded at 16dp everywhere; primary actions use the emerald
/// gradient (see [NexoraGradients]).
class AppTheme {
  AppTheme._();

  static const double cardRadius = 16;

  /// Soft emerald glow shadow for hero cards / logo.
  static List<BoxShadow> glowShadow({double blur = 24, double opacity = 0.35}) {
    return [
      BoxShadow(
        color: NexoraColors.brightEmerald.withValues(alpha: opacity),
        blurRadius: blur,
        spreadRadius: 0,
        offset: const Offset(0, 4),
      ),
    ];
  }

  static final ThemeData dark = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: NexoraColors.brightEmerald,
      onPrimary: NexoraColors.deepNavy,
      secondary: NexoraColors.neonEmerald,
      onSecondary: NexoraColors.deepNavy,
      surface: NexoraColors.darkSurface,
      onSurface: NexoraColors.white,
      error: Color(0xFFFF6B6B),
    ),
    scaffoldBackgroundColor: NexoraColors.deepNavy,
    appBarTheme: const AppBarTheme(
      backgroundColor: NexoraColors.deepNavy,
      foregroundColor: NexoraColors.white,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: NexoraColors.white,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: NexoraColors.darkCard,
      elevation: 2,
      shadowColor: Colors.black54,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cardRadius),
        side: const BorderSide(color: Color(0xFF24404F), width: 1),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: NexoraColors.darkSurface,
      indicatorColor: NexoraColors.emerald,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: NexoraColors.white);
        }
        return const IconThemeData(color: Colors.white60);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            color: NexoraColors.white,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          );
        }
        return const TextStyle(color: Colors.white60, fontSize: 12);
      }),
    ),
    bottomAppBarTheme: const BottomAppBarThemeData(
      color: NexoraColors.darkSurface,
      elevation: 8,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: NexoraColors.brightEmerald,
      foregroundColor: NexoraColors.deepNavy,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: NexoraColors.brightEmerald,
        foregroundColor: NexoraColors.deepNavy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: NexoraSpacing.lg,
          vertical: NexoraSpacing.md,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: NexoraColors.brightEmerald,
        foregroundColor: NexoraColors.deepNavy,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: NexoraColors.darkSurface,
      hintStyle: const TextStyle(color: Colors.white54),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2A4252)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2A4252)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: NexoraColors.brightEmerald, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: NexoraSpacing.md,
        vertical: NexoraSpacing.md,
      ),
    ),
    chipTheme: const ChipThemeData(
      backgroundColor: NexoraColors.darkSurface,
      selectedColor: NexoraColors.emerald,
      labelStyle: TextStyle(color: Colors.white),
      side: BorderSide(color: Color(0xFF2A4252)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: NexoraColors.darkSurface,
      contentTextStyle: TextStyle(color: NexoraColors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
    dividerColor: const Color(0xFF24404F),
    textTheme: const TextTheme(
      headlineSmall: TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
      titleLarge: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      titleMedium: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
      bodyMedium: TextStyle(color: Colors.white),
      bodySmall: TextStyle(color: Colors.white70),
    ),
  );

  static final ThemeData light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: NexoraColors.emerald,
      onPrimary: NexoraColors.white,
      secondary: NexoraColors.brightEmerald,
      onSecondary: NexoraColors.white,
      surface: NexoraColors.white,
      onSurface: NexoraColors.deepNavy,
      error: Color(0xFFB3261E),
    ),
    scaffoldBackgroundColor: NexoraColors.lightBg,
    appBarTheme: const AppBarTheme(
      backgroundColor: NexoraColors.white,
      foregroundColor: NexoraColors.deepNavy,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: NexoraColors.deepNavy,
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
    ),
    cardTheme: CardThemeData(
      color: NexoraColors.white,
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(cardRadius),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: NexoraColors.white,
      indicatorColor: NexoraColors.emeraldTint,
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const IconThemeData(color: NexoraColors.emerald);
        }
        return const IconThemeData(color: Colors.black54);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const TextStyle(
            color: NexoraColors.emerald,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          );
        }
        return const TextStyle(color: Colors.black54, fontSize: 12);
      }),
    ),
    bottomAppBarTheme: const BottomAppBarThemeData(
      color: NexoraColors.white,
      elevation: 8,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: NexoraColors.emerald,
      foregroundColor: NexoraColors.white,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: NexoraColors.emerald,
        foregroundColor: NexoraColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: NexoraSpacing.lg,
          vertical: NexoraSpacing.md,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: NexoraColors.emerald,
        foregroundColor: NexoraColors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: NexoraColors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: NexoraColors.navyTint),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: NexoraColors.navyTint),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: NexoraColors.emerald, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: NexoraSpacing.md,
        vertical: NexoraSpacing.md,
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: NexoraColors.deepNavy,
      contentTextStyle: TextStyle(color: NexoraColors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
    ),
  );
}
