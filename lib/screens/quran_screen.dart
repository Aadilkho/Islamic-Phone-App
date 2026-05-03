import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../features/quran/quran_repository.dart';
import '../services/quran_audio_service.dart';
import '../services/sakina_services.dart';
import '../theme/sakina_tokens.dart';
import '../theme/tokens.dart';
import '../widgets/motifs/islamic_motifs.dart';

/// Quran reader — full corpus (Arabic + English), surah list → ayah view,
/// translation toggle, parchment / cream toggle, last-read pointer +
/// per-ayah bookmarks.
class QuranScreen extends StatefulWidget {
  const QuranScreen({super.key});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  bool _showTranslation = true;
  bool _sepia = false;
  int? _selectedSurahId;
  Future<List<Surah>>? _surahsFuture;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _surahsFuture ??= SakinaServices.of(context).quran.surahs();
  }

  void _openSurah(int id) {
    setState(() => _selectedSurahId = id);
  }

  void _closeSurah() {
    setState(() => _selectedSurahId = null);
  }

  @override
  Widget build(BuildContext context) {
    final SakinaTokens base = context.sakina;
    final SakinaTokens s = _sepia ? SakinaTokens.sepia() : base;
    final ThemeData themed = Theme.of(context).copyWith(
      extensions: <ThemeExtension<dynamic>>[s],
    );

    return Theme(
      data: themed,
      child: Scaffold(
        backgroundColor: _sepia ? s.bgQuran : s.bg,
        body: SafeArea(
          child: _selectedSurahId == null
              ? _SurahListView(
                  surahsFuture: _surahsFuture!,
                  onPickSurah: _openSurah,
                )
              : _SurahReader(
                  surahId: _selectedSurahId!,
                  showTranslation: _showTranslation,
                  sepia: _sepia,
                  onBack: _closeSurah,
                  onToggleTranslation: () =>
                      setState(() => _showTranslation = !_showTranslation),
                  onToggleSepia: () => setState(() => _sepia = !_sepia),
                ),
        ),
      ),
    );
  }
}

// ─── Surah list view ─────────────────────────────────────────────────

class _SurahListView extends StatelessWidget {
  const _SurahListView({
    required this.surahsFuture,
    required this.onPickSurah,
  });

  final Future<List<Surah>> surahsFuture;
  final ValueChanged<int> onPickSurah;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final QuranRepository repo = SakinaServices.of(context).quran;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            RawTokens.sp5,
            RawTokens.sp4 + 2,
            RawTokens.sp5,
            RawTokens.sp2,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Quran',
                style: TextStyle(
                  fontFamily: RawTokens.fontDisplay,
                  fontSize: 26,
                  color: s.fg1,
                  letterSpacing: -0.015 * 26,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '114 sūrahs · Saheeh International',
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 11,
                  color: s.fg3,
                  letterSpacing: 0.04 * 11,
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: RawTokens.sp8,
            vertical: RawTokens.sp2,
          ),
          child: StrapRule(
            color: s.fg3,
            accent: s.highlight,
            opacity: 0.55,
          ),
        ),
        // Resume / bookmark quick row.
        AnimatedBuilder(
          animation: repo,
          builder: (BuildContext context, _) {
            final QuranBookmark? lastRead = repo.lastRead;
            if (lastRead == null) return const SizedBox.shrink();
            return _LastReadResume(
              bookmark: lastRead,
              onTap: () => onPickSurah(lastRead.surahId),
            );
          },
        ),
        Expanded(
          child: FutureBuilder<List<Surah>>(
            future: surahsFuture,
            builder: (BuildContext context,
                AsyncSnapshot<List<Surah>> snap) {
              if (!snap.hasData) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: CircularProgressIndicator(
                      color: s.accent,
                      strokeWidth: 2,
                    ),
                  ),
                );
              }
              final List<Surah> surahs = snap.data!;
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  RawTokens.sp5,
                  RawTokens.sp3,
                  RawTokens.sp5,
                  120,
                ),
                itemCount: surahs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 4),
                itemBuilder: (BuildContext context, int i) =>
                    _SurahRow(surah: surahs[i], onTap: () => onPickSurah(surahs[i].id)),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _LastReadResume extends StatelessWidget {
  const _LastReadResume({required this.bookmark, required this.onTap});

  final QuranBookmark bookmark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        RawTokens.sp5,
        RawTokens.sp3,
        RawTokens.sp5,
        0,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(RawTokens.radiusMd),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(RawTokens.radiusMd),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: s.bgRaised,
              borderRadius: BorderRadius.circular(RawTokens.radiusMd),
              boxShadow: s.shadowWhisper,
            ),
            child: Row(
              children: <Widget>[
                Icon(Icons.bookmark, size: 18, color: s.highlight),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'continue reading',
                        style: TextStyle(
                          fontFamily: RawTokens.fontUi,
                          fontSize: 11,
                          color: s.fg3,
                          letterSpacing: 0.04 * 11,
                        ),
                      ),
                      Text(
                        'sūrah ${bookmark.surahId} · āyah ${bookmark.ayahId}',
                        style: TextStyle(
                          fontFamily: RawTokens.fontDisplay,
                          fontSize: 16,
                          color: s.fg1,
                          letterSpacing: -0.01 * 16,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, size: 18, color: s.fg3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SurahRow extends StatelessWidget {
  const _SurahRow({required this.surah, required this.onTap});

  final Surah surah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(RawTokens.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(RawTokens.radiusMd),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 12,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              SizedBox(
                width: 40,
                child: Center(
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        CustomPaint(
                          size: const Size(38, 38),
                          painter: _OctagonBadgePainter(
                            color: s.fg3.withValues(alpha: 0.55),
                          ),
                        ),
                        Text(
                          '${surah.id}',
                          style: TextStyle(
                            fontFamily: RawTokens.fontUi,
                            fontSize: 12,
                            color: s.fg2,
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      surah.transliteration,
                      style: TextStyle(
                        fontFamily: RawTokens.fontDisplay,
                        fontSize: 18,
                        color: s.fg1,
                        letterSpacing: -0.015 * 18,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${surah.translation} · ${surah.totalVerses} āyāt · ${surah.type}',
                      style: TextStyle(
                        fontFamily: RawTokens.fontUi,
                        fontSize: 11,
                        color: s.fg3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  surah.name,
                  style: TextStyle(
                    fontFamily: RawTokens.fontArabicDisplay,
                    fontSize: 18,
                    color: s.fg2,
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

// ─── Surah reader (ayah list) ────────────────────────────────────────

class _SurahReader extends StatefulWidget {
  const _SurahReader({
    required this.surahId,
    required this.showTranslation,
    required this.sepia,
    required this.onBack,
    required this.onToggleTranslation,
    required this.onToggleSepia,
  });

  final int surahId;
  final bool showTranslation;
  final bool sepia;
  final VoidCallback onBack;
  final VoidCallback onToggleTranslation;
  final VoidCallback onToggleSepia;

  @override
  State<_SurahReader> createState() => _SurahReaderState();
}

class _SurahReaderState extends State<_SurahReader> {
  Future<FullSurah>? _future;
  final ScrollController _scroll = ScrollController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _future ??= SakinaServices.of(context).quran.surah(widget.surahId);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return FutureBuilder<FullSurah>(
      future: _future,
      builder: (BuildContext context, AsyncSnapshot<FullSurah> snap) {
        if (!snap.hasData) {
          return Center(
            child: CircularProgressIndicator(color: s.accent, strokeWidth: 2),
          );
        }
        final FullSurah surah = snap.data!;
        return Stack(
          children: <Widget>[
            Column(
              children: <Widget>[
                _ReaderHeader(surah: surah, onBack: widget.onBack),
                Expanded(
                  child: _AyahList(
                    surah: surah,
                    showTranslation: widget.showTranslation,
                    scrollController: _scroll,
                  ),
                ),
              ],
            ),
            Positioned(
              left: RawTokens.sp5,
              right: RawTokens.sp5,
              bottom: 80,
              child: _ReaderToolbar(
                sepia: widget.sepia,
                translate: widget.showTranslation,
                onToggleSepia: widget.onToggleSepia,
                onToggleTranslate: widget.onToggleTranslation,
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ReaderHeader extends StatelessWidget {
  const _ReaderHeader({required this.surah, required this.onBack});

  final FullSurah surah;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        RawTokens.sp4,
        RawTokens.sp4 + 2,
        RawTokens.sp4,
        RawTokens.sp3,
      ),
      child: Row(
        children: <Widget>[
          IconButton(
            icon: Icon(Icons.arrow_back, color: s.fg1, size: 22),
            onPressed: onBack,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              children: <Widget>[
                Text(
                  surah.transliteration,
                  style: TextStyle(
                    fontFamily: RawTokens.fontDisplay,
                    fontSize: 18,
                    color: s.fg1,
                    letterSpacing: -0.015 * 18,
                  ),
                ),
                Text(
                  '${surah.translation} · ${surah.verses.length} āyāt',
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: 11,
                    color: s.fg3,
                  ),
                ),
              ],
            ),
          ),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              surah.name,
              style: TextStyle(
                fontFamily: RawTokens.fontArabicDisplay,
                fontSize: 20,
                color: s.fg1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AyahList extends StatelessWidget {
  const _AyahList({
    required this.surah,
    required this.showTranslation,
    required this.scrollController,
  });

  final FullSurah surah;
  final bool showTranslation;
  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final SakinaServices services = SakinaServices.of(context);
    final QuranRepository repo = services.quran;
    final QuranAudioService audio = services.audio;
    // Render bismillah header for every surah except 1 (already begins
    // with it) and 9 (At-Tawbah does not).
    final bool showBismillah = surah.id != 1 && surah.id != 9;

    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[repo, audio]),
      builder: (BuildContext context, _) {
        return ListView.builder(
          controller: scrollController,
          padding: const EdgeInsets.fromLTRB(
            RawTokens.sp5,
            0,
            RawTokens.sp5,
            140,
          ),
          itemCount: surah.verses.length + (showBismillah ? 1 : 0),
          itemBuilder: (BuildContext context, int i) {
            if (showBismillah && i == 0) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 18),
                child: Center(
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      'بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                      style: TextStyle(
                        fontFamily: RawTokens.fontArabicDisplay,
                        fontSize: 22,
                        color: s.fg1,
                      ),
                    ),
                  ),
                ),
              );
            }
            final int idx = showBismillah ? i - 1 : i;
            final Ayah a = surah.verses[idx];
            return _AyahBlock(
              ayah: a,
              surahId: surah.id,
              showTranslation: showTranslation,
              isBookmarked: repo.isBookmarked(surah.id, a.id),
              isPlaying: audio.isPlayingAyah(surah.id, a.id),
              isAudioActive: audio.isThisAyahActive(surah.id, a.id),
              isAudioLoading:
                  audio.isLoading && audio.isThisAyahActive(surah.id, a.id),
              onTap: () {
                repo.setLastRead(surah.id, a.id);
              },
              onToggleBookmark: () => repo.toggleBookmark(surah.id, a.id),
              onPlayPause: () => audio.toggleAyah(surah.id, a.id),
            );
          },
        );
      },
    );
  }
}

class _AyahBlock extends StatelessWidget {
  const _AyahBlock({
    required this.ayah,
    required this.surahId,
    required this.showTranslation,
    required this.isBookmarked,
    required this.isPlaying,
    required this.isAudioActive,
    required this.isAudioLoading,
    required this.onTap,
    required this.onToggleBookmark,
    required this.onPlayPause,
  });

  final Ayah ayah;
  final int surahId;
  final bool showTranslation;
  final bool isBookmarked;
  final bool isPlaying;
  final bool isAudioActive;
  final bool isAudioLoading;
  final VoidCallback onTap;
  final VoidCallback onToggleBookmark;
  final VoidCallback onPlayPause;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 28, top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  CustomPaint(
                    size: const Size(18, 18),
                    painter: _AyahMarkerPainter(
                      color: isBookmarked ? s.highlight : s.fg3,
                      filled: isBookmarked,
                    ),
                  ),
                  const SizedBox(width: RawTokens.sp2),
                  Text(
                    'āyah ${ayah.id}',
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
                  if (isAudioLoading)
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: Center(
                        child: SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: s.accent,
                          ),
                        ),
                      ),
                    )
                  else
                    IconButton(
                      icon: Icon(
                        isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                        color: isAudioActive ? s.accent : s.fg3,
                        size: 18,
                      ),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      constraints:
                          const BoxConstraints(minWidth: 28, minHeight: 28),
                      onPressed: onPlayPause,
                    ),
                  IconButton(
                    icon: Icon(
                      isBookmarked
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                      color: isBookmarked ? s.highlight : s.fg3,
                      size: 18,
                    ),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 28, minHeight: 28),
                    onPressed: onToggleBookmark,
                  ),
                ],
              ),
              const SizedBox(height: RawTokens.sp3),
              Directionality(
                textDirection: TextDirection.rtl,
                child: Text(
                  ayah.text,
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
        ),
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
        boxShadow: s.shadowWhisper,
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

/// Octagonal frame for the surah-list number badge. No points / no
/// inflected vertices — just an even-sided octagon outline.
class _OctagonBadgePainter extends CustomPainter {
  _OctagonBadgePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.width / 2;
    final Path oct = Path();
    for (int i = 0; i < 8; i++) {
      final double a = i * math.pi / 4 - math.pi / 8;
      final Offset p = c + Offset(math.cos(a) * r, math.sin(a) * r);
      if (i == 0) {
        oct.moveTo(p.dx, p.dy);
      } else {
        oct.lineTo(p.dx, p.dy);
      }
    }
    oct.close();
    canvas.drawPath(
      oct,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _OctagonBadgePainter old) =>
      old.color != color;
}

/// Ayah end-mark — a delicate floral medallion in the spirit of
/// classical Quran manuscripts. Outer pleated ring + inner dot. No
/// pointed star.
class _AyahMarkerPainter extends CustomPainter {
  _AyahMarkerPainter({required this.color, required this.filled});
  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.width / 2 - 1;

    if (filled) {
      // Solid disc when bookmarked.
      canvas.drawCircle(c, r, Paint()..color = color);
      canvas.drawCircle(
        c,
        r * 0.45,
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
      return;
    }

    // Outline pleated medallion: two concentric circles + 8 short
    // radial dashes between them (no pointed apex).
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, stroke);
    canvas.drawCircle(c, r * 0.55, stroke);
    for (int i = 0; i < 8; i++) {
      final double a = i * math.pi / 4;
      final Offset inner =
          c + Offset(math.cos(a) * r * 0.55, math.sin(a) * r * 0.55);
      final Offset outer =
          c + Offset(math.cos(a) * r * 0.95, math.sin(a) * r * 0.95);
      canvas.drawLine(inner, outer, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _AyahMarkerPainter old) =>
      old.color != color || old.filled != filled;
}
