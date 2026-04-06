import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:stalkwise/core/app_motion.dart';

@immutable
class _ThemePalette {
  const _ThemePalette({
    required this.isDark,
    required this.primary,
    required this.primaryBright,
    required this.primarySoft,
    required this.secondaryAccent,
    required this.background,
    required this.surface,
    required this.card,
    required this.cardElevated,
    required this.border,
    required this.accentGlow,
    required this.accentGlowStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.income,
    required this.expense,
  });

  final bool isDark;
  final Color primary;
  final Color primaryBright;
  final Color primarySoft;
  final Color secondaryAccent;
  final Color background;
  final Color surface;
  final Color card;
  final Color cardElevated;
  final Color border;
  final Color accentGlow;
  final Color accentGlowStrong;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color income;
  final Color expense;
}

abstract final class AppTheme {
  static const double radiusSmall = 18;
  static const double radiusMedium = 24;
  static const double radiusLarge = 28;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;

  static const _darkPalette = _ThemePalette(
    isDark: true,
    primary: Color(0xFF0F9D58),
    primaryBright: Color(0xFF74E7B0),
    primarySoft: Color(0xFF1BD47B),
    secondaryAccent: Color(0xFF2E8CF0),
    background: Color(0xFF0B0F0E),
    surface: Color(0xFF101615),
    card: Color(0xFF121817),
    cardElevated: Color(0xFF16201E),
    border: Color(0xFF22312D),
    accentGlow: Color(0x6619C870),
    accentGlowStrong: Color(0x9938F29A),
    textPrimary: Color(0xFFF5F7F6),
    textSecondary: Color(0xFF8D9B97),
    textMuted: Color(0xFF66736F),
    income: Color(0xFF2FD180),
    expense: Color(0xFFFF6B6B),
  );

  static const _lightPalette = _ThemePalette(
    isDark: false,
    primary: Color(0xFFA3FF12),
    primaryBright: Color(0xFFC9FF79),
    primarySoft: Color(0xFF89D94E),
    secondaryAccent: Color(0xFF57C77B),
    background: Color(0xFFF7F9F8),
    surface: Color(0xFFF0F5F1),
    card: Color(0xFFFFFFFF),
    cardElevated: Color(0xFFFDFEFD),
    border: Color(0xFFE0E8E2),
    accentGlow: Color(0x3397E63F),
    accentGlowStrong: Color(0x4DA3FF12),
    textPrimary: Color(0xFF1A1A1A),
    textSecondary: Color(0xFF66706C),
    textMuted: Color(0xFF8A9490),
    income: Color(0xFF159B56),
    expense: Color(0xFFE45858),
  );

  static _ThemePalette _activePalette = _darkPalette;

  static ThemeData get dark => darkTheme;
  static ThemeData get light => lightTheme;
  static ThemeData get darkTheme => _buildTheme(_darkPalette);
  static ThemeData get lightTheme => _buildTheme(_lightPalette);

  static bool get isDarkMode => _activePalette.isDark;
  static Color get primary => _activePalette.primary;
  static Color get primaryBright => _activePalette.primaryBright;
  static Color get primarySoft => _activePalette.primarySoft;
  static Color get secondaryAccent => _activePalette.secondaryAccent;
  static Color get background => _activePalette.background;
  static Color get surface => _activePalette.surface;
  static Color get card => _activePalette.card;
  static Color get cardElevated => _activePalette.cardElevated;
  static Color get border => _activePalette.border;
  static Color get accentGlow => _activePalette.accentGlow;
  static Color get accentGlowStrong => _activePalette.accentGlowStrong;
  static Color get textPrimary => _activePalette.textPrimary;
  static Color get textSecondary => _activePalette.textSecondary;
  static Color get textMuted => _activePalette.textMuted;
  static Color get income => _activePalette.income;
  static Color get expense => _activePalette.expense;
  static Color get onHighlightPrimary =>
      _activePalette.isDark ? _activePalette.textPrimary : const Color(0xFF1A1A1A);
  static Color get onHighlightSecondary => _activePalette.isDark
      ? Colors.white.withOpacity(0.64)
      : const Color(0xB31A1A1A);
  static Color get highlightBorder => _activePalette.isDark
      ? Colors.white.withOpacity(0.08)
      : Colors.black.withOpacity(0.06);
  static Color get highlightIconColor =>
      _activePalette.isDark ? _activePalette.textPrimary : const Color(0xFF313734);
  static Color get highlightIconSurface => _activePalette.isDark
      ? Colors.white.withOpacity(0.04)
      : Colors.white.withOpacity(0.42);
  static Color get highlightIconBorder => _activePalette.isDark
      ? Colors.white.withOpacity(0.08)
      : Colors.black.withOpacity(0.06);
  static Color get positiveToneStrong =>
      _activePalette.isDark ? const Color(0xFF7EE8B3) : const Color(0xFF1B7A45);
  static Color get negativeToneStrong =>
      _activePalette.isDark ? _activePalette.expense : const Color(0xFFB54747);

  static void syncWithMode(bool isDarkMode) {
    _activePalette = isDarkMode ? _darkPalette : _lightPalette;
  }

  static BorderRadius radius([double value = radiusLarge]) =>
      BorderRadius.circular(value);

  static LinearGradient surfaceGradient({bool highlighted = false}) {
    if (_activePalette.isDark) {
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: highlighted
            ? [
                Colors.white.withOpacity(0.10),
                const Color(0xFF13211C),
                const Color(0xFF10251D),
              ]
            : [
                Colors.white.withOpacity(0.07),
                card.withOpacity(0.95),
                const Color(0xFF101D19).withOpacity(0.98),
              ],
      );
    }

    return LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: highlighted
          ? [
              const Color(0xFFFFFFFF),
              const Color(0xFFF9FDF3),
              const Color(0xFFF1F9E7),
            ]
          : [
              const Color(0xFFFFFFFF),
              cardElevated,
              const Color(0xFFF4F8F4),
            ],
    );
  }

  static LinearGradient heroGradient() {
    if (_activePalette.isDark) {
      return const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF13211C),
          Color(0xFF0E3223),
          Color(0xFF0A1713),
        ],
        stops: [0.0, 0.52, 1.0],
      );
    }

    return const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFFF9FFD9),
        Color(0xFFEAF7BE),
        Color(0xFFF7FAF1),
      ],
      stops: [0.0, 0.56, 1.0],
    );
  }

  static List<BoxShadow> depthShadow({bool highlighted = false}) {
    if (_activePalette.isDark) {
      return [
        BoxShadow(
          color: Colors.black.withOpacity(0.30),
          blurRadius: 28,
          spreadRadius: -12,
          offset: const Offset(0, 18),
        ),
        if (highlighted)
          BoxShadow(
            color: accentGlow.withOpacity(0.18),
            blurRadius: 30,
            spreadRadius: -16,
            offset: const Offset(0, 14),
          ),
      ];
    }

    return [
      BoxShadow(
        color: Colors.black.withOpacity(0.08),
        blurRadius: 20,
        spreadRadius: -10,
        offset: const Offset(0, 10),
      ),
      if (highlighted)
        BoxShadow(
          color: accentGlow.withOpacity(0.16),
          blurRadius: 24,
          spreadRadius: -14,
          offset: const Offset(0, 10),
        ),
    ];
  }

  static ThemeData _buildTheme(_ThemePalette palette) {
    final brightness = palette.isDark ? Brightness.dark : Brightness.light;
    final colorScheme = ColorScheme.fromSeed(
      seedColor: palette.primary,
      brightness: brightness,
    ).copyWith(
      primary: palette.primary,
      onPrimary: palette.isDark ? Colors.white : const Color(0xFF101410),
      secondary: palette.primarySoft,
      onSecondary: palette.isDark ? Colors.white : const Color(0xFF101410),
      tertiary: palette.secondaryAccent,
      onTertiary: palette.isDark ? Colors.white : const Color(0xFF101410),
      error: palette.expense,
      onError: Colors.white,
      surface: palette.surface,
      onSurface: palette.textPrimary,
      surfaceTint: Colors.transparent,
      outline: palette.border,
      outlineVariant: palette.isDark
          ? const Color(0xFF1A2623)
          : const Color(0xFFD9E2DC),
      shadow: Colors.black,
      scrim: Colors.black,
      inverseSurface: palette.isDark
          ? const Color(0xFFE5ECE9)
          : const Color(0xFF17201C),
      onInverseSurface: palette.isDark
          ? const Color(0xFF111715)
          : const Color(0xFFF5F7F6),
      inversePrimary: palette.isDark
          ? const Color(0xFF0B7E46)
          : const Color(0xFF5B9E14),
      primaryContainer: palette.isDark
          ? const Color(0xFF113125)
          : const Color(0xFFE8F7C9),
      onPrimaryContainer: palette.isDark
          ? const Color(0xFFBCF6D8)
          : const Color(0xFF203008),
      secondaryContainer: palette.isDark
          ? const Color(0xFF102720)
          : const Color(0xFFEFF9E4),
      onSecondaryContainer: palette.isDark
          ? const Color(0xFFB8F4D3)
          : const Color(0xFF203008),
      tertiaryContainer: palette.isDark
          ? const Color(0xFF12352A)
          : const Color(0xFFE6F6EC),
      onTertiaryContainer: palette.isDark
          ? const Color(0xFFC4F7DB)
          : const Color(0xFF163222),
      errorContainer: palette.isDark
          ? const Color(0xFF3A1E21)
          : const Color(0xFFFFE4E5),
      onErrorContainer: palette.isDark
          ? const Color(0xFFFFD9DC)
          : const Color(0xFF5A1E25),
    );

    final baseTextTheme = Typography.material2021(
      platform: defaultTargetPlatform,
    );
    final textTheme = (palette.isDark ? baseTextTheme.white : baseTextTheme.black)
        .apply(
      bodyColor: palette.textPrimary,
      displayColor: palette.textPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.iOS: AppPageTransitionsBuilder(),
          TargetPlatform.macOS: AppPageTransitionsBuilder(),
          TargetPlatform.windows: AppPageTransitionsBuilder(),
          TargetPlatform.linux: AppPageTransitionsBuilder(),
          TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
        },
      ),
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        foregroundColor: palette.textPrimary,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: palette.textPrimary,
          fontWeight: FontWeight.w800,
        ),
      ),
      splashColor: palette.primary.withOpacity(palette.isDark ? 0.10 : 0.08),
      highlightColor: palette.primary.withOpacity(palette.isDark ? 0.05 : 0.03),
      dividerColor: palette.border,
      cardColor: palette.card,
      shadowColor: Colors.black.withOpacity(palette.isDark ? 0.55 : 0.12),
      textTheme: textTheme.copyWith(
        headlineLarge: textTheme.headlineLarge?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -1.1,
        ),
        headlineMedium: textTheme.headlineMedium?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.8,
        ),
        headlineSmall: textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
        ),
        titleLarge: textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleMedium: textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        bodyMedium: textTheme.bodyMedium?.copyWith(
          color: palette.textSecondary,
          height: 1.45,
        ),
        bodySmall: textTheme.bodySmall?.copyWith(
          color: palette.textSecondary,
          height: 1.45,
        ),
        labelLarge: textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardTheme(
        color: palette.card,
        elevation: 0,
        margin: EdgeInsets.zero,
        shadowColor: Colors.black.withOpacity(palette.isDark ? 0.38 : 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: radius(),
          side: BorderSide(color: palette.border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.cardElevated,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: palette.textPrimary,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: radius(radiusSmall),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.card,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: radius(radiusLarge),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          backgroundColor: palette.primary,
          foregroundColor: palette.isDark ? Colors.white : const Color(0xFF101410),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: radius(radiusSmall),
          ),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, 52),
          backgroundColor: palette.primary,
          foregroundColor: palette.isDark ? Colors.white : const Color(0xFF101410),
          elevation: 0,
          shadowColor: Colors.transparent,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: radius(radiusSmall),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 52),
          foregroundColor: palette.textPrimary,
          side: BorderSide(color: palette.border),
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: radius(radiusSmall),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.textPrimary,
          textStyle: textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: radius(radiusSmall),
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: palette.textPrimary,
          backgroundColor: Colors.transparent,
          highlightColor: palette.primary.withOpacity(0.08),
          shape: RoundedRectangleBorder(
            borderRadius: radius(radiusSmall),
          ),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return palette.isDark ? palette.primaryBright : palette.primary;
          }
          return palette.isDark ? const Color(0xFFCFD6D3) : const Color(0xFFFFFFFF);
        }),
        trackColor: MaterialStateProperty.resolveWith((states) {
          if (states.contains(MaterialState.selected)) {
            return palette.primary.withOpacity(0.45);
          }
          return palette.isDark
              ? Colors.white.withOpacity(0.20)
              : const Color(0xFFD6DDD8);
        }),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.isDark ? palette.card : palette.cardElevated,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: space16,
          vertical: space16,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: palette.textMuted,
        ),
        border: OutlineInputBorder(
          borderRadius: radius(radiusSmall),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius(radiusSmall),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius(radiusSmall),
          borderSide: BorderSide(color: palette.primary),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius(radiusSmall),
          borderSide: BorderSide(color: palette.expense),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius(radiusSmall),
          borderSide: BorderSide(color: palette.expense),
        ),
      ),
    );
  }
}
