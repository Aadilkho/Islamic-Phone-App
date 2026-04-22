import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../core/app_routes.dart';
import '../core/branding.dart';
import '../theme/sakina_tokens.dart';
import '../theme/tokens.dart';
import '../widgets/motifs/star_grid_motif.dart';

/// Splash — Bismillah + geometric frame + wordmark. Mirrors
/// `Screens.jsx` → `SplashScreen`.
///
/// Tap anywhere to enter the app. No loading spinner, no progress bar.
/// The design README is explicit that the splash is a room the user
/// chooses to enter, not an assembly line.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Scaffold(
      backgroundColor: s.bg,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.go(AppRoutes.home),
        child: Padding(
          padding: const EdgeInsets.all(RawTokens.sp10),
          child: Stack(
            children: <Widget>[
              // Faint star-grid ornament framing the page.
              Positioned.fill(
                child: StarGridMotif(opacity: 0.22, color: s.fg3),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    // Bismillah calligraphy — placeholder SVG until a
                    // scripturally verified vector is supplied.
                    SvgPicture.asset(
                      'assets/brand/bismillah.svg',
                      height: 54,
                      colorFilter:
                          ColorFilter.mode(s.fg1, BlendMode.srcIn),
                    ),
                    const SizedBox(height: RawTokens.sp16),
                    Text(
                      Branding.appName,
                      style: TextStyle(
                        fontFamily: RawTokens.fontDisplay,
                        fontSize: RawTokens.fs56,
                        color: s.fg1,
                        letterSpacing: -0.02 * RawTokens.fs56,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: RawTokens.sp3),
                    Text(
                      Branding.tagline,
                      style: TextStyle(
                        fontFamily: RawTokens.fontUi,
                        fontSize: 13,
                        color: s.fg3,
                        letterSpacing: 0.04 * 13,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: RawTokens.sp10,
                child: Center(
                  child: Text(
                    'tap to begin',
                    style: TextStyle(
                      fontFamily: RawTokens.fontUi,
                      fontSize: RawTokens.fs12,
                      color: s.fg3.withOpacity(0.7),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
