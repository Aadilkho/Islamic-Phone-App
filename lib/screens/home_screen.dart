import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/app_routes.dart';
import '../core/branding.dart';
import '../theme/sakina_tokens.dart';
import '../theme/tokens.dart';
import '../widgets/motifs/star_grid_motif.dart';

/// Home — next salah + du'a of the day + tasbih quick-access + last-read
/// Quran bookmark. Mirrors `Screens.jsx` → `HomeScreen`.
///
/// Everything on this screen is **static placeholder data** until the
/// domain services land:
/// - `PrayerCard` → `PrayerTimesService` (adhan_dart) — Phase 1
/// - `DuaCard` → `DuaRepository` (bundled JSON) — Phase 2
/// - `TasbihQuick` → today's session total from `SessionsDao` — Phase 3
/// - `BookmarkCard` → `BookmarksDao` — Phase 2
///
/// Data wiring belongs in a later commit; this file owns layout only.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _Header(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                RawTokens.sp5,
                0,
                RawTokens.sp5,
                RawTokens.sp16,
              ),
              children: <Widget>[
                const _PrayerCard(),
                const SizedBox(height: RawTokens.sp3 + 2),
                const _DuaCard(),
                const SizedBox(height: RawTokens.sp3 + 2),
                _TasbihQuick(onTap: () => context.go(AppRoutes.tasbih)),
                const SizedBox(height: RawTokens.sp3 + 2),
                const _BookmarkCard(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        RawTokens.sp5,
        RawTokens.sp4 + 2,
        RawTokens.sp5,
        RawTokens.sp3 - 2,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  Branding.greeting,
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: RawTokens.fs12,
                    color: s.fg3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  // Placeholder until the Hijri-date service lands.
                  'Thursday, 9 Shawwāl',
                  style: TextStyle(
                    fontFamily: RawTokens.fontDisplay,
                    fontSize: 26,
                    color: s.fg1,
                    letterSpacing: -0.015 * 26,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.menu, color: s.fg1, size: 22),
        ],
      ),
    );
  }
}

/// The current-prayer "now" pill + countdown card.
/// Matches `Screens.jsx` → `PrayerCard`.
class _PrayerCard extends StatelessWidget {
  const _PrayerCard();

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: RawTokens.sp6,
        vertical: 22,
      ),
      decoration: BoxDecoration(
        color: s.bgRaised,
        borderRadius: BorderRadius.circular(RawTokens.radiusMd),
        boxShadow: s.shadowWhisper,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _NowPill(color: s.accent),
                const SizedBox(height: 6),
                Text(
                  'Maghrib',
                  style: TextStyle(
                    fontFamily: RawTokens.fontDisplay,
                    fontSize: 32,
                    color: s.fg1,
                    letterSpacing: -0.018 * 32,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Hyderabad',
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: RawTokens.fs12,
                    color: s.fg3,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                '6:42',
                style: TextStyle(
                  fontFamily: RawTokens.fontDisplay,
                  fontSize: 44,
                  color: s.fg1,
                  letterSpacing: -0.02 * 44,
                  height: 1.0,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'in 42 minutes',
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: RawTokens.fs12,
                  color: s.fg3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NowPill extends StatelessWidget {
  const _NowPill({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(RawTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const <Widget>[
          _Dot(),
          SizedBox(width: 6),
          Text(
            'now',
            style: TextStyle(
              fontFamily: RawTokens.fontUi,
              color: RawTokens.darkFg1,
              fontSize: 11,
              fontWeight: RawTokens.fwMedium,
              letterSpacing: 0.02 * 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();
  @override
  Widget build(BuildContext context) => Container(
        width: 5,
        height: 5,
        decoration: const BoxDecoration(
          color: RawTokens.darkFg1,
          shape: BoxShape.circle,
        ),
      );
}

class _DuaCard extends StatelessWidget {
  const _DuaCard();

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: s.bgRaised,
        borderRadius: BorderRadius.circular(RawTokens.radiusMd),
        boxShadow: s.shadowWhisper,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'duʿāʾ of the day',
            style: TextStyle(
              fontFamily: RawTokens.fontUi,
              fontSize: 11,
              color: s.fg3,
              letterSpacing: 0.04 * 11,
            ),
          ),
          const SizedBox(height: 10),
          // Arabic body — Amiri, RTL.
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              'رَبِّ زِدْنِي عِلْمًا',
              style: TextStyle(
                fontFamily: RawTokens.fontArabicBody,
                fontSize: RawTokens.fs22,
                color: s.fg1,
                height: RawTokens.lhLoose,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'My Lord, increase me in knowledge.',
            style: TextStyle(
              fontFamily: RawTokens.fontUi,
              fontSize: RawTokens.fs14,
              color: s.fg2,
              fontStyle: FontStyle.italic,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Ṭā Hā · 20 : 114',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color: s.fg3,
            ),
          ),
        ],
      ),
    );
  }
}

class _TasbihQuick extends StatelessWidget {
  const _TasbihQuick({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Material(
      color: s.bgRaised,
      borderRadius: BorderRadius.circular(RawTokens.radiusLg),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(RawTokens.radiusLg),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(RawTokens.radiusLg),
            boxShadow: s.shadowWhisper,
          ),
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: <Widget>[
              // Faint star-grid top-right, same as the React prototype.
              Positioned(
                right: -30,
                top: -20,
                width: 160,
                height: 160,
                child: StarGridMotif(opacity: 0.22, color: s.fg3),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'tap to count',
                          style: TextStyle(
                            fontFamily: RawTokens.fontUi,
                            fontSize: 11,
                            color: s.fg3,
                            letterSpacing: 0.04 * 11,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Subḥān Allāh',
                          style: TextStyle(
                            fontFamily: RawTokens.fontDisplay,
                            fontSize: RawTokens.fs28,
                            color: s.fg1,
                            letterSpacing: -0.015 * RawTokens.fs28,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '12',
                    style: TextStyle(
                      fontFamily: RawTokens.fontDisplay,
                      fontSize: 48,
                      color: s.fg1,
                      letterSpacing: -0.04 * 48,
                      height: 1.0,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookmarkCard extends StatelessWidget {
  const _BookmarkCard();

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: s.bgRaised,
        borderRadius: BorderRadius.circular(RawTokens.radiusMd),
        boxShadow: s.shadowWhisper,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                'last read',
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 11,
                  color: s.fg3,
                  letterSpacing: 0.04 * 11,
                ),
              ),
              Text(
                '2 : 255',
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: RawTokens.fs12,
                  color: s.fg3,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Āyat al-Kursī',
            style: TextStyle(
              fontFamily: RawTokens.fontDisplay,
              fontSize: RawTokens.fs22,
              color: s.fg1,
              letterSpacing: -0.015 * RawTokens.fs22,
            ),
          ),
          const SizedBox(height: RawTokens.sp3),
          Row(
            children: <Widget>[
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    value: 0.38,
                    backgroundColor: RawTokens.creamedOat,
                    valueColor: AlwaysStoppedAnimation<Color>(s.accent),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'juz 3',
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 11,
                  color: s.fg3,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
