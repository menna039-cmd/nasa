import 'package:material_ui/material_ui.dart';

/// Colors from the "Hubble palette" that astronomers use for nebula pictures:
/// teal is oxygen, gold is sulphur and rust is hydrogen.
class AppTheme {
  static const Color space = Color(0xFF03141A);
  static const Color gold = Color(0xFFF4BC5C);
  static const Color teal = Color(0xFF5FD3C2);
  static const Color rust = Color(0xFFEB7B4F);

  static const String displayFont = 'Alexandria';

  static final ThemeData dark = _build(const ColorScheme.dark(
    primary: gold,
    onPrimary: Color(0xFF2A1B00),
    secondary: teal,
    onSecondary: Color(0xFF00201C),
    tertiary: rust,
    error: Color(0xFFFF9B85),
    surface: Color(0xFF082128),
    onSurface: Color(0xFFEAF3F0),
    onSurfaceVariant: Color(0xFFA5BFBB),
    surfaceContainerHighest: Color(0xFF12343B),
    outline: Color(0xFF5B7C7B),
    outlineVariant: Color(0xFF1F444A),
  ));

  static final ThemeData light = _build(const ColorScheme.light(
    primary: Color(0xFF0B5A57),
    onPrimary: Colors.white,
    secondary: Color(0xFF0E7C72),
    onSecondary: Colors.white,
    tertiary: Color(0xFFB3491F),
    error: Color(0xFFA8321A),
    surface: Color(0xFFFBFCF9),
    onSurface: Color(0xFF08262B),
    onSurfaceVariant: Color(0xFF45605F),
    surfaceContainerHighest: Color(0xFFDCE8E4),
    outline: Color(0xFF7B9592),
    outlineVariant: Color(0xFFC8D9D5),
  ));

  static ThemeData _build(ColorScheme colors) {
    final base = ThemeData(useMaterial3: true, colorScheme: colors, fontFamily: 'ReadexPro');
    TextStyle display(double size, FontWeight weight, double height) => TextStyle(
        fontFamily: displayFont,
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: colors.onSurface);
    final button = ButtonStyle(
      minimumSize: const WidgetStatePropertyAll(Size(64, 54)),
      padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 24)),
      textStyle: const WidgetStatePropertyAll(
          TextStyle(fontFamily: 'ReadexPro', fontSize: 16, fontWeight: FontWeight.w600)),
      shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
    );
    OutlineInputBorder border(Color color, [double width = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: BorderSide(color: color, width: width));
    return base.copyWith(
      // The moving sky is behind every page, so pages stay transparent.
      scaffoldBackgroundColor: Colors.transparent,
      textTheme: base.textTheme.copyWith(
        displayMedium: display(42, FontWeight.w700, 1.12),
        headlineLarge: display(32, FontWeight.w700, 1.2),
        headlineMedium: display(26, FontWeight.w600, 1.25),
        titleLarge: display(20, FontWeight.w600, 1.35),
        titleMedium: display(16, FontWeight.w600, 1.4),
        bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 17, height: 1.7),
        bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 15, height: 1.55),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: colors.onSurface,
        centerTitle: false,
        toolbarHeight: 68,
        titleTextStyle: display(26, FontWeight.w700, 1.2),
      ),
      filledButtonTheme: FilledButtonThemeData(style: button),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: button.copyWith(
          foregroundColor: WidgetStatePropertyAll(colors.onSurface),
          side: WidgetStatePropertyAll(BorderSide(color: colors.outline)),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: colors.secondary,
          minimumSize: const Size(48, 48),
          textStyle: const TextStyle(
              fontFamily: 'ReadexPro', fontSize: 15, fontWeight: FontWeight.w500),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface.withValues(alpha: 0.72),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        enabledBorder: border(colors.outlineVariant),
        focusedBorder: border(colors.primary, 2),
        errorBorder: border(colors.error),
        focusedErrorBorder: border(colors.error, 2),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      pageTransitionsTheme: PageTransitionsTheme(builders: {
        for (final platform in TargetPlatform.values) platform: const _DriftTransition(),
      }),
    );
  }
}

/// New pages drift up softly while the old page fades into the sky.
class _DriftTransition extends PageTransitionsBuilder {
  const _DriftTransition();

  @override
  Duration get transitionDuration => const Duration(milliseconds: 520);

  @override
  Widget buildTransitions<T>(PageRoute<T> route, BuildContext context, Animation<double> animation,
      Animation<double> secondaryAnimation, Widget child) {
    final enter = CurvedAnimation(
        parent: animation, curve: const Interval(0.3, 1, curve: Curves.easeOutCubic));
    final leave = CurvedAnimation(
        parent: secondaryAnimation, curve: const Interval(0, 0.45, curve: Curves.easeOut));
    return FadeTransition(
      opacity: ReverseAnimation(leave),
      child: FadeTransition(
        opacity: enter,
        child: SlideTransition(
          position: Tween(begin: const Offset(0, 0.05), end: Offset.zero).animate(enter),
          child: child,
        ),
      ),
    );
  }
}
