import 'package:ayar_app/ui/ayar_material.dart';

export 'package:ayar_app/l10n/ayar_localizations.dart';
export 'ayar_tokens.dart';

class AyarTheme {
  const AyarTheme._();

  static const String primaryFontFamily = 'SakkalMajalla';
  static const Color gold = Color(0xFFF3DF8A);
  static const Color goldDim = Color(0xFFE6CF6E);
  static const Color charcoal = Color(0xFF2B2B2B);
  static const Color surface = Color(0xFF353535);
  static const Color outline = Color(0xFF494949);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFFFFFFF);
  static const Color success = Color(0xFF23C58F);
  static const Color warning = Color(0xFFF59E0B);
  static const Color danger = Color(0xFFE05B4C);

  static TextStyle get display => TextStyle(
    fontFamily: primaryFontFamily,
    fontSize: 36,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: 0.5,
  );

  static TextStyle get title => TextStyle(
    fontFamily: primaryFontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: textPrimary,
    letterSpacing: 0.35,
  );

  static TextStyle get body => TextStyle(
    fontFamily: primaryFontFamily,
    fontSize: 17,
    fontWeight: FontWeight.w500,
    height: 1.5,
    color: textSecondary,
  );

  static TextStyle get hint => TextStyle(
    fontFamily: primaryFontFamily,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.45,
    color: textSecondary,
  );

  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: charcoal,
    brightness: Brightness.dark,
    colorScheme: const ColorScheme.dark(
      primary: gold,
      secondary: goldDim,
      surface: surface,
      background: charcoal,
      onPrimary: charcoal,
      onSurface: textPrimary,
      onSecondary: charcoal,
      outline: outline,
      onBackground: textPrimary,
    ),
    fontFamily: primaryFontFamily,
    textTheme: TextTheme(
      displayLarge: display,
      titleLarge: title,
      titleMedium: title.copyWith(fontSize: 18),
      bodyLarge: body,
      bodyMedium: body,
      labelLarge: hint.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: 0.4,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: surface,
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      contentTextStyle: body.copyWith(color: textPrimary),
    ),
    dialogBackgroundColor: surface,
    cardColor: surface,
    dividerColor: outline,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      foregroundColor: textPrimary,
      centerTitle: true,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: gold),
  );

  static BoxDecoration panelDecoration({
    double borderRadius = 48,
    Color? color,
    Gradient? gradient,
  }) {
    return BoxDecoration(
      color: gradient == null ? color ?? surface.withOpacity(0.65) : null,
      gradient:
          gradient ??
          LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF2F2C2C).withOpacity(0.82),
              const Color(0xFF1E1B1B).withOpacity(0.92),
            ],
          ),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(color: AyarTheme.gold.withOpacity(0.7), width: 1.2),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.45),
          blurRadius: 26,
          offset: const Offset(0, 14),
        ),
      ],
    );
  }
}
