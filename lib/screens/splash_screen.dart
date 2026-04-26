import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/app_routes.dart';
import '../core/branding.dart';
import '../theme/sakina_tokens.dart';
import '../theme/tokens.dart';
import '../widgets/motifs/eight_point_star.dart';
import '../widgets/motifs/islamic_motifs.dart';

/// Splash — Bismillah at top, large Shamsa rosette behind the wordmark,
/// gold vine borders top + bottom, 8-point accent star above the title,
/// pulsing "tap to begin" hint at the foot.
///
/// Mirrors the SplashScreen in the design bundle's `splash-home.jsx`.
/// Tap anywhere to enter the app — no progress bar, no spinner.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _reveal;
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _reveal = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..forward();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _reveal.dispose();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Scaffold(
      backgroundColor: s.bg,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.go(AppRoutes.home),
        child: Stack(
          children: <Widget>[
            // Background shamsa rosette — fades in + slight rotate.
            AnimatedBuilder(
              animation: _reveal,
              builder: (BuildContext context, Widget? child) {
                final double t = _reveal.value;
                return Center(
                  child: Transform.rotate(
                    angle: (1 - t) * -8 * 3.1415926 / 180,
                    child: Opacity(
                      opacity: t * 0.85,
                      child: Shamsa(
                        size: 420,
                        color: s.fg3,
                        accent: s.highlight,
                        opacity: 0.18,
                      ),
                    ),
                  ),
                );
              },
            ),
            // Top vine border.
            Positioned(
              top: 60,
              left: 30,
              right: 30,
              child: AnimatedBuilder(
                animation: _reveal,
                builder: (BuildContext context, _) => Opacity(
                  opacity: _reveal.value * 0.55,
                  child: VineBorder(color: s.highlight, opacity: 0.7),
                ),
              ),
            ),
            // Bottom vine border (flipped).
            Positioned(
              bottom: 60,
              left: 30,
              right: 30,
              child: AnimatedBuilder(
                animation: _reveal,
                builder: (BuildContext context, _) => Opacity(
                  opacity: _reveal.value * 0.55,
                  child: VineBorder(
                    color: s.highlight,
                    opacity: 0.7,
                    flip: true,
                  ),
                ),
              ),
            ),

            // Centerpiece — bismillah, accent star, wordmark, tagline.
            Center(
              child: AnimatedBuilder(
                animation: _reveal,
                builder: (BuildContext context, Widget? child) => Opacity(
                  opacity: _reveal.value,
                  child: Transform.translate(
                    offset: Offset(0, (1 - _reveal.value) * 8),
                    child: child!,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        'بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: RawTokens.fontArabicBody,
                          fontSize: 26,
                          color: s.fg1,
                          height: 1.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),
                    EightPointStar(size: 18, color: s.highlight, filled: true),
                    const SizedBox(height: 20),
                    Text(
                      Branding.appName,
                      style: TextStyle(
                        fontFamily: RawTokens.fontDisplay,
                        fontSize: 64,
                        color: s.fg1,
                        letterSpacing: -0.025 * 64,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      Branding.tagline,
                      style: TextStyle(
                        fontFamily: RawTokens.fontUi,
                        fontSize: 12,
                        color: s.fg3,
                        letterSpacing: 0.06 * 12,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Pulsing tap-to-begin hint at the foot.
            Positioned(
              bottom: 70,
              left: 0,
              right: 0,
              child: AnimatedBuilder(
                animation: _pulse,
                builder: (BuildContext context, _) => Opacity(
                  opacity: 0.4 + 0.45 * _pulse.value,
                  child: Center(
                    child: Text(
                      'tap to begin',
                      style: TextStyle(
                        fontFamily: RawTokens.fontUi,
                        fontSize: 11,
                        color: s.fg3,
                        letterSpacing: 0.08 * 11,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
