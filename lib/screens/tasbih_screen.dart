import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:go_router/go_router.dart';

import '../core/app_routes.dart';
import '../services/habits_repository.dart';
import '../services/sakina_services.dart';
import '../theme/sakina_tokens.dart';
import '../theme/tokens.dart';
import '../widgets/shell/sakina_top_bar.dart';

/// Tasbih counter — design-faithful re-implementation.
///
/// The "growing pattern" is the per-target tick ring that surrounds the
/// digit: one short stroke per unit of the dhikr's target (33 strokes
/// for Subḥān Allāh, 100 for Lā ilāha illa-llāh). Each tap lights one
/// stroke saffron and advances a teal progress arc clockwise. The ring
/// finishes filled when the dhikr's count completes.
///
/// Background is a static arabesque medallion: concentric rings + radial
/// spokes + small arc nodes. Arabesque, not hexagrammatic — see the
/// design chat for why.
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen>
    with SingleTickerProviderStateMixin {
  /// 10 easy dhikr — all authenticated from Sunnah. The first three follow
  /// the post-ṣalāh pattern (33/33/34); the rest are recommended wird.
  static const List<_Dhikr> _dhikrs = <_Dhikr>[
    _Dhikr(
      arabic: 'سُبْحَانَ ٱللَّٰه',
      transliterated: 'Subḥān Allāh',
      meaning: 'Glory be to Allāh',
      target: 33,
    ),
    _Dhikr(
      arabic: 'ٱلْحَمْدُ لِلَّٰه',
      transliterated: 'Alḥamdulillāh',
      meaning: 'All praise to Allāh',
      target: 33,
    ),
    _Dhikr(
      arabic: 'ٱللَّٰهُ أَكْبَر',
      transliterated: 'Allāhu akbar',
      meaning: 'Allāh is greatest',
      target: 34,
    ),
    _Dhikr(
      arabic: 'لَا إِلَٰهَ إِلَّا ٱللَّٰه',
      transliterated: 'Lā ilāha illa-llāh',
      meaning: 'There is no god but Allāh',
      target: 100,
    ),
    _Dhikr(
      arabic: 'أَسْتَغْفِرُ ٱللَّٰه',
      transliterated: 'Astaghfiru-llāh',
      meaning: "I seek Allāh's forgiveness",
      target: 100,
    ),
    _Dhikr(
      arabic: 'سُبْحَانَ ٱللَّٰهِ وَبِحَمْدِهِ',
      transliterated: 'Subḥāna-llāhi wa-biḥamdih',
      meaning: 'Glory and praise be to Allāh',
      target: 100,
    ),
    _Dhikr(
      arabic: 'سُبْحَانَ ٱللَّٰهِ ٱلْعَظِيم',
      transliterated: 'Subḥāna-llāhi l-ʿaẓīm',
      meaning: 'Glory be to Allāh the Magnificent',
      target: 100,
    ),
    _Dhikr(
      arabic: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِٱللَّٰهِ',
      transliterated: 'Lā ḥawla wa-lā quwwata illā bi-llāh',
      meaning: 'There is no power except with Allāh',
      target: 100,
    ),
    _Dhikr(
      arabic: 'ٱللَّٰهُمَّ صَلِّ عَلَىٰ مُحَمَّد',
      transliterated: 'Allāhumma ṣalli ʿalā Muḥammad',
      meaning: 'O Allāh, send blessings upon Muḥammad',
      target: 10,
    ),
    _Dhikr(
      arabic: 'حَسْبُنَا ٱللَّٰهُ وَنِعْمَ ٱلْوَكِيل',
      transliterated: 'Ḥasbunā-llāhu wa-niʿma l-wakīl',
      meaning: 'Allāh is sufficient for us — the best trustee',
      target: 100,
    ),
  ];

  int _index = 0;
  int _count = 0;

  late final AnimationController _tick;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _tick = AnimationController(
      vsync: this,
      duration: RawTokens.durBase,
    );
    _scale = TweenSequence<double>(<TweenSequenceItem<double>>[
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.0, end: 1.07),
        weight: 1,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.07, end: 1.0),
        weight: 1,
      ),
    ]).animate(CurvedAnimation(parent: _tick, curve: RawTokens.easeSettle));
    // Restore the dhikr the user was on and their in-progress count.
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreDraft());
  }

  void _restoreDraft() {
    if (!mounted) return;
    final HabitsRepository habits = SakinaServices.of(context).habits;
    final int savedIndex =
        habits.loadDraftIndex().clamp(0, _dhikrs.length - 1);
    final int savedCount =
        habits.loadDraftCount(_dhikrs[savedIndex].transliterated);
    if (savedIndex != _index || savedCount != _count) {
      setState(() {
        _index = savedIndex;
        _count = savedCount;
      });
    }
  }

  @override
  void dispose() {
    _tick.dispose();
    super.dispose();
  }

  Future<void> _increment() async {
    final _Dhikr current = _dhikrs[_index];
    final HabitsRepository habits = SakinaServices.of(context).habits;
    final int next = _count + 1;
    setState(() => _count = next);
    _tick.forward(from: 0);
    await habits.logTasbihTap();
    await habits.saveDraftCount(current.transliterated, next);
    if (next == current.target) {
      // Exactly at target — strongest haptic + session recorded.
      HapticFeedback.mediumImpact();
      await habits.completeTasbihSession(current.transliterated);
    } else if (next > current.target) {
      // Past target — lighter haptic so the user feels the difference.
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.selectionClick();
    }
  }

  void _reset() {
    final HabitsRepository habits = SakinaServices.of(context).habits;
    setState(() => _count = 0);
    habits.saveDraftCount(_dhikrs[_index].transliterated, 0);
    HapticFeedback.lightImpact();
  }

  void _selectDhikr(int i) {
    final HabitsRepository habits = SakinaServices.of(context).habits;
    final int savedCount = habits.loadDraftCount(_dhikrs[i].transliterated);
    setState(() {
      _index = i;
      _count = savedCount;
    });
    habits.saveDraftIndex(i);
  }

  void _previousDhikr() {
    final int next = (_index - 1 + _dhikrs.length) % _dhikrs.length;
    _selectDhikr(next);
  }

  void _nextDhikr() {
    final int next = (_index + 1) % _dhikrs.length;
    _selectDhikr(next);
  }

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final _Dhikr current = _dhikrs[_index];
    final HabitsRepository habits = SakinaServices.of(context).habits;
    final bool completed = _count >= current.target;

    return Scaffold(
      backgroundColor: s.bg,
      body: SafeArea(
        child: Stack(
          children: <Widget>[
            Column(
              children: <Widget>[
                SakinaTopBar(
                  title: 'Tasbīḥ',
                  subtitle: current.meaning,
                  trailing: IconButton(
                    tooltip: 'Settings',
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.settings_outlined,
                      color: s.fg2,
                      size: 20,
                    ),
                    onPressed: () => context.go(AppRoutes.settings),
                  ),
                ),
                const SizedBox(height: RawTokens.sp2),
                AnimatedBuilder(
                  animation: habits,
                  builder: (BuildContext context, _) => Column(
                    children: <Widget>[
                      _RunningTotals(
                        today: habits.countFor(
                          HabitKind.tasbih,
                          DateTime.now(),
                        ),
                        total: habits.lifetime(HabitKind.tasbih),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'sessions: today ${habits.tasbihSessionsToday()} · '
                        'total ${habits.tasbihSessionsLifetime()}',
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
                    ],
                  ),
                ),
                const SizedBox(height: RawTokens.sp3),
                _DhikrPicker(
                  dhikrs: _dhikrs,
                  selected: _index,
                  onSelect: _selectDhikr,
                ),
                Expanded(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: _increment,
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        // Static arabesque medallion behind the digit.
                        Positioned.fill(
                          child: Center(
                            child: SizedBox(
                              width: 360,
                              height: 360,
                              child: CustomPaint(
                                painter: _ArabesqueMedallionPainter(
                                  color: s.fg3,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Progress ring + per-target tick marks (the
                        // growing pattern). Sized so it sits inside the
                        // medallion with a clear margin.
                        Positioned.fill(
                          child: Center(
                            child: SizedBox(
                              width: 290,
                              height: 290,
                              child: CustomPaint(
                                painter: _TasbihRingPainter(
                                  count: _count,
                                  target: current.target,
                                  trackColor: s.divider,
                                  arcColor: s.accent,
                                  filledTickColor: s.highlight,
                                  emptyTickColor: s.fg3,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Centre stack: Arabic + counter + "X of Y".
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Directionality(
                              textDirection: TextDirection.rtl,
                              child: Text(
                                current.arabic,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: RawTokens.fontArabicDisplay,
                                  fontSize: 30,
                                  color: s.fg2,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            AnimatedBuilder(
                              animation: _scale,
                              builder: (_, Widget? child) => Transform.scale(
                                scale: _scale.value,
                                child: child,
                              ),
                              child: Text(
                                '$_count',
                                style: TextStyle(
                                  fontFamily: RawTokens.fontDisplay,
                                  fontSize: RawTokens.fs128,
                                  color: s.fg1,
                                  letterSpacing: -0.04 * RawTokens.fs128,
                                  height: 1.0,
                                  fontFeatures: const <FontFeature>[
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: <Widget>[
                                Text(
                                  '$_count of ${current.target}',
                                  style: TextStyle(
                                    fontFamily: RawTokens.fontUi,
                                    fontSize: RawTokens.fs12,
                                    color: s.fg3,
                                    fontFeatures: const <FontFeature>[
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                if (completed) ...<Widget>[
                                  const SizedBox(width: 8),
                                  Text(
                                    '· complete',
                                    style: TextStyle(
                                      fontFamily: RawTokens.fontUi,
                                      fontSize: RawTokens.fs12,
                                      color: s.success,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 110),
              ],
            ),
            // Bottom action row — prev / hold-to-reset / next.
            Positioned(
              left: 20,
              right: 20,
              bottom: 90,
              child: _BottomActions(
                onPrev: _previousDhikr,
                onNext: _nextDhikr,
                onReset: _reset,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dhikr {
  const _Dhikr({
    required this.arabic,
    required this.transliterated,
    required this.meaning,
    required this.target,
  });
  final String arabic;
  final String transliterated;
  final String meaning;
  final int target;
}

/// Today / total tasbih readout above the picker.
class _RunningTotals extends StatelessWidget {
  const _RunningTotals({required this.today, required this.total});
  final int today;
  final int total;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        _Pair(label: 'today', value: today, fg1: s.fg1, fg3: s.fg3),
        const SizedBox(width: RawTokens.sp6),
        Container(width: 1, height: 24, color: s.divider),
        const SizedBox(width: RawTokens.sp6),
        _Pair(label: 'total', value: total, fg1: s.fg1, fg3: s.fg3),
      ],
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair({
    required this.label,
    required this.value,
    required this.fg1,
    required this.fg3,
  });
  final String label;
  final int value;
  final Color fg1;
  final Color fg3;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Text(
          label,
          style: TextStyle(
            fontFamily: RawTokens.fontUi,
            fontSize: 11,
            color: fg3,
            letterSpacing: 0.04 * 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          _format(value),
          style: TextStyle(
            fontFamily: RawTokens.fontDisplay,
            fontSize: 22,
            color: fg1,
            letterSpacing: -0.015 * 22,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }

  static String _format(int n) {
    final String s = n.toString();
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) out.write(',');
      out.write(s[i]);
    }
    return out.toString();
  }
}

class _DhikrPicker extends StatelessWidget {
  const _DhikrPicker({
    required this.dhikrs,
    required this.selected,
    required this.onSelect,
  });

  final List<_Dhikr> dhikrs;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: RawTokens.sp4),
        itemCount: dhikrs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (BuildContext context, int i) {
          final bool isSelected = i == selected;
          return GestureDetector(
            onTap: () => onSelect(i),
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color:
                    isSelected ? RawTokens.midnightClay : Colors.transparent,
                border: isSelected
                    ? null
                    : Border.all(color: s.divider, width: 1),
                borderRadius: BorderRadius.circular(RawTokens.radiusPill),
              ),
              child: Center(
                child: Text(
                  dhikrs[i].transliterated,
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: 11.5,
                    color: isSelected ? RawTokens.darkFg1 : s.fg3,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  const _BottomActions({
    required this.onPrev,
    required this.onNext,
    required this.onReset,
  });

  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final ButtonStyle pillIcon = ButtonStyle(
      backgroundColor: WidgetStatePropertyAll<Color>(s.bgRaised),
      foregroundColor: WidgetStatePropertyAll<Color>(s.fg2),
      side: WidgetStatePropertyAll<BorderSide>(
        BorderSide(color: s.divider, width: 1),
      ),
      shape: const WidgetStatePropertyAll<OutlinedBorder>(StadiumBorder()),
      padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      minimumSize: const WidgetStatePropertyAll<Size>(Size(0, 0)),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
    return Row(
      children: <Widget>[
        IconButton(
          icon: const Icon(Icons.arrow_back, size: 16),
          onPressed: onPrev,
          style: pillIcon,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onLongPress: onReset,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: s.divider, width: 1),
                borderRadius: BorderRadius.circular(RawTokens.radiusPill),
              ),
              child: Center(
                child: Text(
                  'Hold to reset',
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: 12,
                    color: s.fg2,
                    letterSpacing: 0.04 * 12,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        IconButton(
          icon: const Icon(Icons.arrow_forward, size: 16),
          onPressed: onNext,
          style: pillIcon,
        ),
      ],
    );
  }
}

/// Static arabesque medallion: concentric circles + radial spokes +
/// small arc nodes at 8 cardinal-ish positions on the middle ring.
class _ArabesqueMedallionPainter extends CustomPainter {
  _ArabesqueMedallionPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final Paint stroke = Paint()
      ..color = color.withValues(alpha: 0.18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round;
    final Paint nodeStroke = Paint()
      ..color = color.withValues(alpha: 0.22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    // Concentric rings.
    for (final double r in <double>[170, 140, 110, 80, 50]) {
      canvas.drawCircle(c, r, stroke);
    }
    // 12 radial spokes from r=50 → r=170.
    for (int i = 0; i < 12; i++) {
      final double a = i * 30 * math.pi / 180;
      final double cosA = math.cos(a);
      final double sinA = math.sin(a);
      canvas.drawLine(
        c + Offset(cosA * 50, sinA * 50),
        c + Offset(cosA * 170, sinA * 170),
        stroke,
      );
    }
    // 8 small node circles on the 110 ring.
    for (int i = 0; i < 8; i++) {
      final double a = i * 45 * math.pi / 180;
      final Offset p = c + Offset(math.cos(a) * 110, math.sin(a) * 110);
      canvas.drawCircle(p, 12, nodeStroke);
    }
  }

  @override
  bool shouldRepaint(covariant _ArabesqueMedallionPainter old) =>
      old.color != color;
}

/// Progress arc (clockwise, starting at 12 o'clock) + per-target tick
/// marks. Each tap fills one tick saffron and extends the arc by
/// `1/target` of a full revolution.
class _TasbihRingPainter extends CustomPainter {
  _TasbihRingPainter({
    required this.count,
    required this.target,
    required this.trackColor,
    required this.arcColor,
    required this.filledTickColor,
    required this.emptyTickColor,
  });

  final int count;
  final int target;
  final Color trackColor;
  final Color arcColor;
  final Color filledTickColor;
  final Color emptyTickColor;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.width / 2 - 10;

    // Track ring.
    canvas.drawCircle(
      c,
      r,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Progress arc.
    final double progress = (count / target).clamp(0.0, 1.0);
    if (progress > 0) {
      canvas.drawArc(
        Rect.fromCircle(center: c, radius: r),
        -math.pi / 2,
        2 * math.pi * progress,
        false,
        Paint()
          ..color = arcColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }

    // Per-target tick marks just outside the ring.
    // Density-aware: very long targets (e.g. 100) use thinner strokes.
    final double tickInner = r + 6;
    final double tickOuter = r + 14;
    final double tickWidth = target > 50 ? 0.8 : 1.0;
    for (int i = 0; i < target; i++) {
      final double a = (i / target) * 2 * math.pi - math.pi / 2;
      final bool filled = i < count;
      final double cosA = math.cos(a);
      final double sinA = math.sin(a);
      canvas.drawLine(
        c + Offset(cosA * tickInner, sinA * tickInner),
        c + Offset(cosA * tickOuter, sinA * tickOuter),
        Paint()
          ..color = filled
              ? filledTickColor
              : emptyTickColor.withValues(alpha: 0.30)
          ..strokeWidth = tickWidth
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TasbihRingPainter old) =>
      old.count != count ||
      old.target != target ||
      old.arcColor != arcColor ||
      old.trackColor != trackColor ||
      old.filledTickColor != filledTickColor ||
      old.emptyTickColor != emptyTickColor;
}
