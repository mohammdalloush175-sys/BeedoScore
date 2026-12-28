import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Semantic color palette supporting both Dark Emerald (signature) and Light Emerald themes.
@immutable
class BeedoPalette extends ThemeExtension<BeedoPalette> {
  const BeedoPalette({
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.gold,
    required this.goldBright,
    required this.goldWash,
    required this.goldBorder,
    required this.onGold,
    required this.mintGain,
    required this.mintWash,
    required this.coralDanger,
    required this.coralWash,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.emblemGradientTop,
    required this.emblemGradientBottom,
    required this.isDark,
  });

  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color border;

  final Color gold;
  final Color goldBright;
  final Color goldWash;
  final Color goldBorder;
  final Color onGold;

  final Color mintGain;
  final Color mintWash;

  final Color coralDanger;
  final Color coralWash;

  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  final Color emblemGradientTop;
  final Color emblemGradientBottom;
  final bool isDark;

  static const BeedoPalette dark = BeedoPalette(
    background: Color(0xFF0C1814),
    surface: Color(0xFF142620),
    surfaceElevated: Color(0xFF1B332B),
    border: Color(0xFF223D34),
    gold: Color(0xFFD4AF37),
    goldBright: Color(0xFFE7C75A),
    goldWash: Color(0x22D4AF37),
    goldBorder: Color(0x99D4AF37),
    onGold: Color(0xFF0C1814),
    mintGain: Color(0xFF4ADE80),
    mintWash: Color(0x224ADE80),
    coralDanger: Color(0xFFF87171),
    coralWash: Color(0x24F87171),
    textPrimary: Color(0xFFF2F7F5),
    textSecondary: Color(0xFFA2B8B0),
    textMuted: Color(0xFF6B857B),
    emblemGradientTop: Color(0xFF1C382E),
    emblemGradientBottom: Color(0xFF10221C),
    isDark: true,
  );

  static const BeedoPalette light = BeedoPalette(
    background: Color(0xFFF3F7F5),
    surface: Color(0xFFFFFFFF),
    surfaceElevated: Color(0xFFE6F0EC),
    border: Color(0xFFCFE0D9),
    gold: Color(0xFFB88E1B),
    goldBright: Color(0xFF97720F),
    goldWash: Color(0x20B88E1B),
    goldBorder: Color(0x99B88E1B),
    onGold: Color(0xFFFFFFFF),
    mintGain: Color(0xFF15803D),
    mintWash: Color(0x1E16A34A),
    coralDanger: Color(0xFFDC2626),
    coralWash: Color(0x1ADC2626),
    textPrimary: Color(0xFF0F241D),
    textSecondary: Color(0xFF466258),
    textMuted: Color(0xFF728C83),
    emblemGradientTop: Color(0xFF18362B),
    emblemGradientBottom: Color(0xFF0E221B),
    isDark: false,
  );

  @override
  BeedoPalette copyWith({
    Color? background,
    Color? surface,
    Color? surfaceElevated,
    Color? border,
    Color? gold,
    Color? goldBright,
    Color? goldWash,
    Color? goldBorder,
    Color? onGold,
    Color? mintGain,
    Color? mintWash,
    Color? coralDanger,
    Color? coralWash,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? emblemGradientTop,
    Color? emblemGradientBottom,
    bool? isDark,
  }) {
    return BeedoPalette(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceElevated: surfaceElevated ?? this.surfaceElevated,
      border: border ?? this.border,
      gold: gold ?? this.gold,
      goldBright: goldBright ?? this.goldBright,
      goldWash: goldWash ?? this.goldWash,
      goldBorder: goldBorder ?? this.goldBorder,
      onGold: onGold ?? this.onGold,
      mintGain: mintGain ?? this.mintGain,
      mintWash: mintWash ?? this.mintWash,
      coralDanger: coralDanger ?? this.coralDanger,
      coralWash: coralWash ?? this.coralWash,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      emblemGradientTop: emblemGradientTop ?? this.emblemGradientTop,
      emblemGradientBottom: emblemGradientBottom ?? this.emblemGradientBottom,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  BeedoPalette lerp(ThemeExtension<BeedoPalette>? other, double t) {
    if (other is! BeedoPalette) return this;
    return BeedoPalette(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceElevated: Color.lerp(surfaceElevated, other.surfaceElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldBright: Color.lerp(goldBright, other.goldBright, t)!,
      goldWash: Color.lerp(goldWash, other.goldWash, t)!,
      goldBorder: Color.lerp(goldBorder, other.goldBorder, t)!,
      onGold: Color.lerp(onGold, other.onGold, t)!,
      mintGain: Color.lerp(mintGain, other.mintGain, t)!,
      mintWash: Color.lerp(mintWash, other.mintWash, t)!,
      coralDanger: Color.lerp(coralDanger, other.coralDanger, t)!,
      coralWash: Color.lerp(coralWash, other.coralWash, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      emblemGradientTop:
          Color.lerp(emblemGradientTop, other.emblemGradientTop, t)!,
      emblemGradientBottom:
          Color.lerp(emblemGradientBottom, other.emblemGradientBottom, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension BeedoThemeContext on BuildContext {
  BeedoPalette get beedoColors =>
      Theme.of(this).extension<BeedoPalette>() ?? BeedoPalette.dark;
}

abstract final class AppTextStyles {
  static TextStyle tabularNumber({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w700,
    required Color color,
    double? height,
  }) {
    return GoogleFonts.cairo(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}

abstract final class AppTheme {
  static TextTheme _buildCairoTextTheme(TextTheme base, Color textColor) {
    TextStyle? wrap(TextStyle? style) =>
        style == null ? null : GoogleFonts.cairo(textStyle: style);

    return TextTheme(
      displayLarge: wrap(base.displayLarge),
      displayMedium: wrap(base.displayMedium),
      displaySmall: wrap(base.displaySmall),
      headlineLarge: wrap(base.headlineLarge),
      headlineMedium: wrap(base.headlineMedium),
      headlineSmall: wrap(base.headlineSmall),
      titleLarge: wrap(base.titleLarge),
      titleMedium: wrap(base.titleMedium),
      titleSmall: wrap(base.titleSmall),
      bodyLarge: wrap(base.bodyLarge),
      bodyMedium: wrap(base.bodyMedium),
      bodySmall: wrap(base.bodySmall),
      labelLarge: wrap(base.labelLarge),
      labelMedium: wrap(base.labelMedium),
      labelSmall: wrap(base.labelSmall),
    ).apply(
      bodyColor: textColor,
      displayColor: textColor,
    );
  }

  static ThemeData dark() => _build(
        base: ThemeData.dark(useMaterial3: true),
        palette: BeedoPalette.dark,
        brightness: Brightness.dark,
      );

  static ThemeData light() => _build(
        base: ThemeData.light(useMaterial3: true),
        palette: BeedoPalette.light,
        brightness: Brightness.light,
      );

  static ThemeData _build({
    required ThemeData base,
    required BeedoPalette palette,
    required Brightness brightness,
  }) {
    final cairoTextTheme =
        _buildCairoTextTheme(base.textTheme, palette.textPrimary);

    return base.copyWith(
      brightness: brightness,
      extensions: [palette],
      scaffoldBackgroundColor: palette.background,
      canvasColor: palette.background,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: palette.gold,
        onPrimary: palette.onGold,
        secondary: palette.mintGain,
        onSecondary: palette.onGold,
        error: palette.coralDanger,
        onError: Colors.white,
        surface: palette.surface,
        onSurface: palette.textPrimary,
        outline: palette.border,
      ),
      textTheme: cairoTextTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.cairo(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: palette.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: palette.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: palette.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surface,
        hintStyle: GoogleFonts.cairo(
          color: palette.textMuted,
          fontSize: 15,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: palette.gold, width: 1.5),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: palette.border),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.surfaceElevated,
        contentTextStyle: GoogleFonts.cairo(
          color: palette.textPrimary,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: palette.border),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
