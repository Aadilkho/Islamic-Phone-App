import 'package:flutter/material.dart';

import '../theme/sakina_tokens.dart';
import '../theme/tokens.dart';
import '../widgets/motifs/eight_point_star.dart';

/// Quran reader — Arabic primary, translation toggle, parchment / cream
/// toggle for long sessions. Mirrors `QuranHabits.jsx` → `QuranScreen`.
///
/// The two ayāt shown are from Āyat al-Kursī and the next verse —
/// hard-coded until the Quran.com fetch layer lands (Phase 2). No
/// network call leaves this file yet.
class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  bool _showTranslation = true;
  bool _sepia = false;

  static const List<_Ayah> _ayahs = <_Ayah>[
    _Ayah(
      number: 255,
      arabic:
          'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ',
      translation:
          'Allāh — there is no deity except Him, the Ever-Living, the Sustainer of existence. Neither drowsiness overtakes Him nor sleep.',
    ),
    _Ayah(
      number: 256,
      arabic:
          'لَا إِكْرَاهَ فِي الدِّينِ ۖ قَدْ تَبَيَّنَ الرُّشْدُ مِنَ الْغَيِّ',
      translation:
          'There shall be no compulsion in religion. The right course has become clear from the wrong.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final SakinaTokens base = context.sakina;
    // Sepia is a reader-local theme override — swap the extension for
    // just this subtree. The rest of the app remains in light/dark.
    final SakinaTokens s = _sepia ? SakinaTokens.sepia() : base;
    final ThemeData themed = Theme.of(context).copyWith(
      extensions: <ThemeExtension<dynamic>>[s],
    );

    return Theme(
      data: themed,
      child: Scaffold(
        backgroundColor: s.bgQuran.withOpacity(_sepia ? 1 : 0) == s.bgQuran
            ? (_sepia ? s.bgQuran : s.bg)
            : s.bg,
        body: SafeArea(
          child: Stack(
            children: <Widget>[
              Column(
                children: <Widget>[
                  _QuranHeader(),
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        RawTokens.sp6,
                        RawTokens.sp3 - 2,
                        RawTokens.sp6,
                        120,
                      ),
                      itemCount: _ayahs.length,
                      itemBuilder: (_, int i) => _AyahBlock(
                        ayah: _ayahs[i],
                        showTranslation: _showTranslation,
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                left: RawTokens.sp5,
                right: RawTokens.sp5,
                bottom: 80,
                child: _ReaderToolbar(
                  sepia: _sepia,
                  translate: _showTranslation,
                  onToggleSepia: () => setState(() => _sepia = !_sepia),
                  onToggleTranslate: () =>
                      setState(() => _showTranslation = !_showTranslation),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Ayah {
  const _Ayah({
    required this.number,
    required this.arabic,
    required this.translation,
  });
  final int number;
  final String arabic;
  final String translation;
}

class _QuranHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        RawTokens.sp5,
        RawTokens.sp4 + 2,
        RawTokens.sp5,
        RawTokens.sp4 + 2,
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.arrow_back, color: s.fg1, size: 22),
          Expanded(
            child: Column(
              children: <Widget>[
                Text(
                  'Al-Baqarah',
                  style: TextStyle(
                    fontFamily: RawTokens.fontDisplay,
                    fontSize: 16,
                    color: s.fg1,
                    letterSpacing: -0.01 * 16,
                  ),
                ),
                Text(
                  'juz 3 · 255–256',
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
          ),
          Icon(Icons.bookmark_border, color: s.fg2, size: 20),
        ],
      ),
    );
  }
}

class _AyahBlock extends StatelessWidget {
  const _AyahBlock({required this.ayah, required this.showTranslation});

  final _Ayah ayah;
  final bool showTranslation;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              EightPointStar(size: 18, color: s.highlight),
              const SizedBox(width: RawTokens.sp2),
              Text(
                'āyah ${ayah.number}',
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 11,
                  color: s.fg3,
                  letterSpacing: 0.04 * 11,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
              const SizedBox(width: RawTokens.sp2),
              Expanded(child: Container(height: 1, color: s.divider)),
            ],
          ),
          const SizedBox(height: RawTokens.sp3 + 2),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              ayah.arabic,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: RawTokens.fontArabicBody,
                fontSize: 24,
                color: s.fg1,
                height: 2.0,
              ),
            ),
          ),
          if (showTranslation) ...<Widget>[
            const SizedBox(height: RawTokens.sp3),
            Text(
              ayah.translation,
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: 15,
                color: s.fg2,
                fontStyle: FontStyle.italic,
                height: 1.6,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ReaderToolbar extends StatelessWidget {
  const _ReaderToolbar({
    required this.sepia,
    required this.translate,
    required this.onToggleSepia,
    required this.onToggleTranslate,
  });

  final bool sepia;
  final bool translate;
  final VoidCallback onToggleSepia;
  final VoidCallback onToggleTranslate;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: sepia ? const Color(0xFFE6D9BC) : s.bgRaised,
        borderRadius: BorderRadius.circular(RawTokens.radiusMd),
        border: Border.all(color: s.divider, width: 1),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: <Widget>[
          _ToolbarAction(
            icon: Icons.translate,
            label: translate ? 'Hide translation' : 'Show translation',
            onTap: onToggleTranslate,
          ),
          _ToolbarAction(
            icon: Icons.wb_sunny_outlined,
            label: sepia ? 'Cream' : 'Parchment',
            onTap: onToggleSepia,
          ),
        ],
      ),
    );
  }
}

class _ToolbarAction extends StatelessWidget {
  const _ToolbarAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(RawTokens.radiusSm),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 18, color: s.fg2),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: 13,
                color: s.fg2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
