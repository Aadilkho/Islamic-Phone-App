import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../core/app_routes.dart';
import '../features/quran/quran_repository.dart';
import '../services/quran_audio_service.dart';
import '../services/sakina_services.dart';
import '../theme/sakina_tokens.dart';
import '../theme/tokens.dart';
import '../widgets/shell/sakina_top_bar.dart';

/// Focused "today's reading" mode: one ayah at a time, big swipeable
/// next button, progress bar at the top. Continues from the user's
/// last-read pointer. Each advance is a single ayah counted toward the
/// daily goal.
///
/// Distinct from the Quran tab's surah-list reader, which is for free
/// browsing and bookmarking. Both screens share the same underlying
/// pointer + counts.
class QuranTodayScreen extends StatefulWidget {
  const QuranTodayScreen({super.key});

  @override
  State<QuranTodayScreen> createState() => _QuranTodayScreenState();
}

class _QuranTodayScreenState extends State<QuranTodayScreen>
    with SingleTickerProviderStateMixin {
  final List<({int surahId, int ayahId})> _positions =
      <({int surahId, int ayahId})>[];
  int _posIdx = 0;
  FullSurah? _surah;
  Ayah? _ayah;
  bool _loading = true;

  bool get _canGoBack => _posIdx > 0;
  bool get _atLivePosition =>
      _positions.isEmpty || _posIdx == _positions.length - 1;

  late final AnimationController _slide = AnimationController(
    vsync: this,
    duration: RawTokens.durBase,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _init());
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  Future<void> _init() async {
    final QuranRepository repo = SakinaServices.of(context).quran;
    final ({int surahId, int ayahId}) at = repo.currentSessionAyah();
    _positions
      ..clear()
      ..add(at);
    _posIdx = 0;
    await _loadAt(at);
  }

  Future<void> _loadAt(({int surahId, int ayahId}) at) async {
    setState(() => _loading = true);
    final QuranRepository repo = SakinaServices.of(context).quran;
    final FullSurah surah = await repo.surah(at.surahId);
    final Ayah ayah = surah.verses.firstWhere(
      (Ayah a) => a.id == at.ayahId,
      orElse: () => surah.verses.first,
    );
    if (!mounted) return;
    setState(() {
      _surah = surah;
      _ayah = ayah;
      _loading = false;
    });
    _slide
      ..reset()
      ..forward();
  }

  Future<void> _previous() async {
    if (!_canGoBack) return;
    final QuranAudioService audio = SakinaServices.of(context).audio;
    await audio.stop();
    setState(() => _posIdx--);
    await _loadAt(_positions[_posIdx]);
  }

  Future<void> _next() async {
    final SakinaServices services = SakinaServices.of(context);
    HapticFeedback.selectionClick();

    if (!_atLivePosition) {
      await services.audio.stop();
      setState(() => _posIdx++);
      await _loadAt(_positions[_posIdx]);
      return;
    }

    final bool wasMet = services.quran.goalMetOn(DateTime.now());
    await services.quran.advanceForToday(services.onboarding.dailyAyatGoal);
    final bool isNowMet = services.quran.goalMetOn(DateTime.now());
    if (!wasMet && isNowMet) {
      await services.notifications.cancelTodayQuranReminders();
    }
    await services.audio.stop();

    final ({int surahId, int ayahId}) newAt =
        services.quran.currentSessionAyah();
    setState(() {
      _positions.add(newAt);
      _posIdx = _positions.length - 1;
    });
    await _loadAt(newAt);
  }

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final SakinaServices services = SakinaServices.of(context);
    final QuranRepository repo = services.quran;
    final QuranAudioService audio = services.audio;
    final int goal = services.onboarding.dailyAyatGoal;

    return Scaffold(
      backgroundColor: s.bg,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: Listenable.merge(<Listenable>[repo, audio]),
          builder: (BuildContext context, _) {
            final int count = repo.readCountToday();
            final bool met = count >= goal;
            return Column(
              children: <Widget>[
                SakinaTopBar(
                  title: "Today's reading",
                  subtitle: '$count of $goal',
                  onBack: () => context.go(AppRoutes.home),
                  trailing: IconButton(
                    tooltip: 'Restart today',
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.refresh,
                      color: s.fg2,
                      size: 20,
                    ),
                    onPressed: () async {
                      HapticFeedback.lightImpact();
                      await audio.stop();
                      await repo.resetSession();
                      await _init();
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: RawTokens.sp5,
                    vertical: RawTokens.sp2,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(2),
                    child: LinearProgressIndicator(
                      minHeight: 3,
                      value: goal == 0
                          ? 0
                          : (count / goal).clamp(0.0, 1.0),
                      backgroundColor: s.divider,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        met ? s.success : s.accent,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: _loading || _surah == null || _ayah == null
                      ? Center(
                          child: CircularProgressIndicator(
                            color: s.accent,
                            strokeWidth: 2,
                          ),
                        )
                      : _AyahPanel(
                          surah: _surah!,
                          ayah: _ayah!,
                          slide: _slide,
                          audio: audio,
                        ),
                ),
                _Footer(
                  met: met,
                  canGoBack: _canGoBack,
                  atLivePosition: _atLivePosition,
                  onPrevious: _previous,
                  onNext: _next,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _AyahPanel extends StatelessWidget {
  const _AyahPanel({
    required this.surah,
    required this.ayah,
    required this.slide,
    required this.audio,
  });

  final FullSurah surah;
  final Ayah ayah;
  final AnimationController slide;
  final QuranAudioService audio;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return AnimatedBuilder(
      animation: slide,
      builder: (BuildContext context, Widget? child) => Opacity(
        opacity: slide.value,
        child: Transform.translate(
          offset: Offset(0, (1 - slide.value) * 12),
          child: child,
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          RawTokens.sp6,
          RawTokens.sp4,
          RawTokens.sp6,
          RawTokens.sp6,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            // Surah header.
            Column(
              children: <Widget>[
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    surah.name,
                    style: TextStyle(
                      fontFamily: RawTokens.fontArabicDisplay,
                      fontSize: 22,
                      color: s.fg2,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${surah.transliteration} · āyah ${ayah.id}',
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: 11,
                    color: s.fg3,
                    letterSpacing: 0.06 * 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: RawTokens.sp6),
            // Big Arabic body.
            Directionality(
              textDirection: TextDirection.rtl,
              child: Text(
                ayah.text,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: RawTokens.fontArabicBody,
                  fontSize: 28,
                  color: s.fg1,
                  height: 2.0,
                ),
              ),
            ),
            const SizedBox(height: RawTokens.sp4),
            // Translation.
            Text(
              ayah.translation,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: 16,
                color: s.fg2,
                fontStyle: FontStyle.italic,
                height: 1.6,
              ),
            ),
            const SizedBox(height: RawTokens.sp5),
            // Audio play/pause button.
            AnimatedBuilder(
              animation: audio,
              builder: (BuildContext context, _) {
                final bool active =
                    audio.isThisAyahActive(surah.id, ayah.id);
                final bool playing =
                    audio.isPlayingAyah(surah.id, ayah.id);
                final bool loading = audio.isLoading && active;
                return IconButton(
                  iconSize: 48,
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 56, minHeight: 56),
                  icon: loading
                      ? SizedBox(
                          width: 32,
                          height: 32,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: s.accent,
                          ),
                        )
                      : Icon(
                          playing
                              ? Icons.pause_circle_filled_rounded
                              : Icons.play_circle_filled_rounded,
                          color: s.accent,
                          size: 48,
                        ),
                  onPressed: loading
                      ? null
                      : () => audio.toggleAyah(surah.id, ayah.id),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({
    required this.met,
    required this.canGoBack,
    required this.atLivePosition,
    required this.onPrevious,
    required this.onNext,
  });

  final bool met;
  final bool canGoBack;
  final bool atLivePosition;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final String nextLabel = !atLivePosition
        ? 'Forward'
        : met
            ? 'Read another'
            : 'Next āyah';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        RawTokens.sp5,
        RawTokens.sp3,
        RawTokens.sp5,
        RawTokens.sp4,
      ),
      child: Column(
        children: <Widget>[
          if (met && atLivePosition) ...<Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(Icons.check_circle, color: s.success, size: 16),
                const SizedBox(width: 6),
                Text(
                  "today's reading complete",
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: 12,
                    color: s.success,
                    letterSpacing: 0.04 * 12,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          GestureDetector(
            onHorizontalDragEnd: (DragEndDetails d) {
              if ((d.primaryVelocity ?? 0) < -200) onNext();
              if ((d.primaryVelocity ?? 0) > 200 && canGoBack) onPrevious();
            },
            child: Row(
              children: <Widget>[
                if (canGoBack) ...<Widget>[
                  SizedBox(
                    width: 52,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: onPrevious,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: s.bgRaised,
                        foregroundColor: s.fg1,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(RawTokens.radiusMd),
                        ),
                        elevation: 0,
                      ),
                      child: const Icon(Icons.arrow_back_rounded, size: 20),
                    ),
                  ),
                  const SizedBox(width: RawTokens.sp3),
                ],
                Expanded(
                  child: ElevatedButton(
                    onPressed: onNext,
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          (met && atLivePosition) ? s.bgRaised : s.accent,
                      foregroundColor:
                          (met && atLivePosition) ? s.fg1 : Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(RawTokens.radiusMd),
                      ),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          nextLabel,
                          style: const TextStyle(
                            fontFamily: RawTokens.fontUi,
                            fontSize: 15,
                            fontWeight: RawTokens.fwMedium,
                            letterSpacing: 0.02 * 15,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward, size: 18),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
