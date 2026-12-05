import 'package:flutter/material.dart';

class SkilloraColors {
  static const amberPrimary = Color(0xFFF5A623);
  static const amberHover = Color(0xFFFFB955);
  static const amberSoft = Color(0xFFFFC880);
  static const onAmber = Color(0xFF1A1200);
  static const emeraldGood = Color(0xFF34D399);
}

@immutable
class SkilloraPalette extends ThemeExtension<SkilloraPalette> {
  final Color surface;
  final Color surfaceLow;
  final Color surfaceContainer;
  final Color surfaceHigh;
  final Color surfaceHighest;
  final Color surfaceLowest;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color secondary;
  final Color primary;
  final Color primaryContainer;
  final Color onPrimary;
  final Color tertiary;
  final Color error;
  final Color emerald;
  final Color outline;
  final bool isDark;

  const SkilloraPalette({
    required this.surface,
    required this.surfaceLow,
    required this.surfaceContainer,
    required this.surfaceHigh,
    required this.surfaceHighest,
    required this.surfaceLowest,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.secondary,
    required this.primary,
    required this.primaryContainer,
    required this.onPrimary,
    required this.tertiary,
    required this.error,
    required this.emerald,
    required this.outline,
    required this.isDark,
  });

  static const dark = SkilloraPalette(
    surface: Color(0xFF0E0E0F),
    surfaceLow: Color(0xFF171617),
    surfaceContainer: Color(0xFF1C1B1D),
    surfaceHigh: Color(0xFF262527),
    surfaceHighest: Color(0xFF323133),
    surfaceLowest: Color(0xFF09090A),
    onSurface: Color(0xFFECE9E6),
    onSurfaceVariant: Color(0xFFB8AD9F),
    secondary: Color(0xFFC7C5CD),
    primary: Color(0xFFFFC880),
    primaryContainer: Color(0xFFF5A623),
    onPrimary: Color(0xFF291800),
    tertiary: Color(0xFF7CD0FF),
    error: Color(0xFFFFB4AB),
    emerald: Color(0xFF34D399),
    outline: Color(0x14FFFFFF),
    isDark: true,
  );

  static const light = SkilloraPalette(
    surface: Color(0xFFF7F6F2),
    surfaceLow: Color(0xFFFFFFFF),
    surfaceContainer: Color(0xFFFFFFFF),
    surfaceHigh: Color(0xFFEFEDE7),
    surfaceHighest: Color(0xFFE4E1D8),
    surfaceLowest: Color(0xFFF1EFE9),
    onSurface: Color(0xFF141416),
    onSurfaceVariant: Color(0xFF5B5954),
    secondary: Color(0xFF4C4A46),
    primary: Color(0xFFB87300),
    primaryContainer: Color(0xFFF5A623),
    onPrimary: Color(0xFF1A1200),
    tertiary: Color(0xFF006B94),
    error: Color(0xFFC62828),
    emerald: Color(0xFF059669),
    outline: Color(0x1A141416),
    isDark: false,
  );

  @override
  SkilloraPalette copyWith({
    Color? surface,
    Color? surfaceLow,
    Color? surfaceContainer,
    Color? surfaceHigh,
    Color? surfaceHighest,
    Color? surfaceLowest,
    Color? onSurface,
    Color? onSurfaceVariant,
    Color? secondary,
    Color? primary,
    Color? primaryContainer,
    Color? onPrimary,
    Color? tertiary,
    Color? error,
    Color? emerald,
    Color? outline,
    bool? isDark,
  }) {
    return SkilloraPalette(
      surface: surface ?? this.surface,
      surfaceLow: surfaceLow ?? this.surfaceLow,
      surfaceContainer: surfaceContainer ?? this.surfaceContainer,
      surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      surfaceHighest: surfaceHighest ?? this.surfaceHighest,
      surfaceLowest: surfaceLowest ?? this.surfaceLowest,
      onSurface: onSurface ?? this.onSurface,
      onSurfaceVariant: onSurfaceVariant ?? this.onSurfaceVariant,
      secondary: secondary ?? this.secondary,
      primary: primary ?? this.primary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimary: onPrimary ?? this.onPrimary,
      tertiary: tertiary ?? this.tertiary,
      error: error ?? this.error,
      emerald: emerald ?? this.emerald,
      outline: outline ?? this.outline,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  SkilloraPalette lerp(ThemeExtension<SkilloraPalette>? other, double t) {
    if (other is! SkilloraPalette) return this;
    return SkilloraPalette(
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceLow: Color.lerp(surfaceLow, other.surfaceLow, t) ?? surfaceLow,
      surfaceContainer: Color.lerp(surfaceContainer, other.surfaceContainer, t) ??
          surfaceContainer,
      surfaceHigh: Color.lerp(surfaceHigh, other.surfaceHigh, t) ?? surfaceHigh,
      surfaceHighest:
          Color.lerp(surfaceHighest, other.surfaceHighest, t) ?? surfaceHighest,
      surfaceLowest:
          Color.lerp(surfaceLowest, other.surfaceLowest, t) ?? surfaceLowest,
      onSurface: Color.lerp(onSurface, other.onSurface, t) ?? onSurface,
      onSurfaceVariant:
          Color.lerp(onSurfaceVariant, other.onSurfaceVariant, t) ??
              onSurfaceVariant,
      secondary: Color.lerp(secondary, other.secondary, t) ?? secondary,
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      primaryContainer:
          Color.lerp(primaryContainer, other.primaryContainer, t) ??
              primaryContainer,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t) ?? onPrimary,
      tertiary: Color.lerp(tertiary, other.tertiary, t) ?? tertiary,
      error: Color.lerp(error, other.error, t) ?? error,
      emerald: Color.lerp(emerald, other.emerald, t) ?? emerald,
      outline: Color.lerp(outline, other.outline, t) ?? outline,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension SkilloraThemeContext on BuildContext {
  SkilloraPalette get skillora =>
      Theme.of(this).extension<SkilloraPalette>() ?? SkilloraPalette.dark;
}

ThemeData buildSkilloraTheme(bool isDark) {
  final palette = isDark ? SkilloraPalette.dark : SkilloraPalette.light;
  final base = ThemeData(
    useMaterial3: true,
    brightness: isDark ? Brightness.dark : Brightness.light,
    fontFamily: 'DM Sans',
  );

  return base.copyWith(
    scaffoldBackgroundColor: palette.surface,
    colorScheme: ColorScheme(
      brightness: isDark ? Brightness.dark : Brightness.light,
      primary: SkilloraColors.amberPrimary,
      onPrimary: SkilloraColors.onAmber,
      secondary: palette.secondary,
      onSecondary: palette.surface,
      tertiary: palette.tertiary,
      error: palette.error,
      onError: isDark ? const Color(0xFF690005) : Colors.white,
      surface: palette.surfaceContainer,
      onSurface: palette.onSurface,
    ),
    dividerColor: palette.outline,
    cardTheme: CardThemeData(
      color: palette.surfaceContainer,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: palette.outline),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: palette.surfaceLow,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: palette.outline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: palette.outline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide:
            const BorderSide(color: SkilloraColors.amberPrimary, width: 1.6),
      ),
    ),
    extensions: <ThemeExtension<dynamic>>[palette],
  );
}

TextStyle displayStyle(
  BuildContext context, {
  double size = 16,
  FontWeight weight = FontWeight.w700,
  Color? color,
  double? height,
  double? letterSpacing,
}) {
  return TextStyle(
    fontFamily: 'Plus Jakarta Sans',
    fontSize: size,
    fontWeight: weight,
    color: color ?? context.skillora.onSurface,
    height: height,
    letterSpacing: letterSpacing,
  );
}

TextStyle monoStyle(
  BuildContext context, {
  double size = 12,
  FontWeight weight = FontWeight.w600,
  Color? color,
  double? letterSpacing,
}) {
  return TextStyle(
    fontFamily: 'JetBrains Mono',
    fontSize: size,
    fontWeight: weight,
    color: color ?? context.skillora.onSurfaceVariant,
    letterSpacing: letterSpacing,
  );
}
