import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'sakina_tokens.dart';
import 'tokens.dart';

/// Builds Material [ThemeData] for light and dark modes from the Sakīna
/// tokens. Most widgets read directly from `context.sakina` — this theme
/// exists for the handful of Material widgets that insist on a theme
/// (text fields, snack bars, etc.).
abstract final class AppTheme {
  static ThemeData light() => _build(SakinaTokens.light(), Brightness.light);
  static ThemeData dark() => _build(SakinaTokens.dark(), Brightness.dark);

  static ThemeData _build(SakinaTokens t, Brightness brightness) {
    final TextTheme baseText = _buildTextTheme(t);

    return ThemeData(
      brightness: brightness,
      useMaterial3: true,
      scaffoldBackgroundColor: t.bg,
      canvasColor: t.bg,
      dividerColor: t.divider,
      splashFactory: NoSplash.splashFactory, // no Material ripple — too loud
      splashColor: Colors.transparent,
      highlightColor: t.bgRaised,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: t.accent,
        onPrimary: t.bg,
        secondary: t.highlight,
        onSecondary: t.fg1,
        error: t.destructive,
        onError: t.bg,
        // ignore: deprecated_member_use
        background: t.bg,
        // ignore: deprecated_member_use
        onBackground: t.fg1,
        surface: t.bgRaised,
        onSurface: t.fg1,
      ),
      textTheme: baseText,
      primaryTextTheme: baseText,
      iconTheme: IconThemeData(color: t.fg1, size: 24),
      extensions: <ThemeExtension<dynamic>>[t],
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.android: _SakinaFadeThroughBuilder(),
          TargetPlatform.iOS: _SakinaFadeThroughBuilder(),
        },
      ),
    );
  }

  /// Builds the text theme from the tokenised type scale, using Google
  /// Fonts for Fraunces (display) and Inter (UI). Arabic faces (Amiri,
  /// Reem Kufi) are requested on-demand by the widgets that render Arabic.
  static TextTheme _buildTextTheme(SakinaTokens t) {
    final TextStyle display = GoogleFonts.fraunces(
      color: t.fg1,
      fontWeight: RawTokens.fwRegular,
      letterSpacing: RawTokens.trTight * RawTokens.fs36,
      height: RawTokens.lhSnug,
    );
    final TextStyle body = GoogleFonts.inter(
      color: t.fg2,
      fontWeight: RawTokens.fwRegular,
      height: RawTokens.lhNormal,
    );
    final TextStyle meta = GoogleFonts.inter(
      color: t.fg3,
      fontWeight: RawTokens.fwRegular,
      height: RawTokens.lhNormal,
    );

    return TextTheme(
      // Display ladder — serif, sized strictly from the CSS scale.
      displayLarge: display.copyWith(fontSize: RawTokens.fs88),
      displayMedium: display.copyWith(fontSize: RawTokens.fs56),
      displaySmall: display.copyWith(fontSize: RawTokens.fs36),

      headlineLarge: display.copyWith(fontSize: RawTokens.fs36),
      headlineMedium: display.copyWith(fontSize: RawTokens.fs28),
      headlineSmall: display.copyWith(fontSize: RawTokens.fs22),

      titleLarge: display.copyWith(fontSize: RawTokens.fs22),
      titleMedium: body.copyWith(
        fontSize: RawTokens.fs18,
        fontWeight: RawTokens.fwMedium,
        color: t.fg1,
      ),
      titleSmall: body.copyWith(
        fontSize: RawTokens.fs14,
        fontWeight: RawTokens.fwMedium,
        color: t.fg1,
      ),

      bodyLarge: body.copyWith(fontSize: RawTokens.fs18),
      bodyMedium: body.copyWith(fontSize: RawTokens.fs16),
      bodySmall: meta.copyWith(fontSize: RawTokens.fs14),

      labelLarge: body.copyWith(
        fontSize: RawTokens.fs14,
        fontWeight: RawTokens.fwMedium,
      ),
      labelMedium: meta.copyWith(fontSize: RawTokens.fs12),
      labelSmall: meta.copyWith(
        fontSize: RawTokens.fs12,
        letterSpacing: 0.02 * RawTokens.fs12,
      ),
    );
  }
}

/// A page transition that matches `--ease-settle` / `--dur-base` — a soft
/// 240ms fade-through, no slide. Matches the "settled" mood.
class _SakinaFadeThroughBuilder extends PageTransitionsBuilder {
  const _SakinaFadeThroughBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final CurvedAnimation curved = CurvedAnimation(
      parent: animation,
      curve: RawTokens.easeSettle,
    );
    return FadeTransition(opacity: curved, child: child);
  }
}
