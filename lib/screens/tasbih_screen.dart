import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/habits_repository.dart';
import '../services/sakina_services.dart';
import '../theme/sakina_tokens.dart';
import '../theme/tokens.dart';
import '../widgets/motifs/star_grid_motif.dart';
import '../widgets/shell/sakina_top_bar.dart';

/// Tasbih counter — giant centred digit, dhikr name above, reset below,
/// subtle star-grid behind.
///
/// Phase 2.1: taps are persisted through [TasbihCounter] so the running
/// totals (today + lifetime) survive app restarts and are visible at the
/// top of the screen. Expanded dhikr catalog: the core three on one row,
/// supplementary dhikr on a horizontal scroll.
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen>
    with SingleTickerProviderStateMixin {
  /// The dhikr catalog. Ordered: the traditional post-ṣalāh three first,
  /// then supplementary dhikr that appear in authenticated narrations.
  static const List<_Dhikr> _dhikrs = <_Dhikr>[
    _Dhikr('سُبْحَانَ ٱللَّٰه', 'Subḥān Allāh', 33),
    _Dhikr('ٱلْحَمْدُ لِلَّٰه', 'Alḥamdulillāh', 33),
    _Dhikr('ٱللَّٰهُ أَكْبَر', 'Allāhu akbar', 34),
    _Dhikr('لَا إِلَٰهَ إِلَّا ٱللَّٰه', 'Lā ilāha illā Allāh', 100),
    _Dhikr('أَسْتَغْفِرُ ٱللَّٰه', 'Astaghfirullāh', 100),
    _Dhikr(
      'سُبْحَانَ ٱللَّٰهِ وَبِحَمْدِهِ',
      'Subḥān Allāhi wa bi-ḥamdih',
      100,
    ),
    _Dhikr(
      'سُبْحَانَ ٱللَّٰهِ ٱلْعَظِيم',
      'Subḥān Allāhi al-ʿaẓīm',
      100,
    ),
    _Dhikr(
      'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِٱللَّٰه',
      'Lā ḥawla wa lā quwwata illā billāh',
      100,
    ),
    _Dhikr(
      'ٱللَّٰهُمَّ صَلِّ عَلَىٰ مُحَمَّد',
      'Allāhumma ṣalli ʿalā Muḥammad',
      100,
    ),
    _Dhikr(
      'حَسْبُنَا ٱللَّٰهُ وَنِعْمَ ٱلْوَكِيل',
      'Ḥasbunallāh wa niʿmal-wakīl',
      100,
    ),
    _Dhikr('رَبِّ ٱغْفِرْ لِي', 'Rabbighfir lī', 100),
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
        tween: Tween<double>(begin: 1.0, end: 1.06),
        weight: 1,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(begin: 1.06, end: 1.0),
        weight: 1,
      ),
    ]).animate(CurvedAnimation(parent: _tick, curve: RawTokens.easeSettle));
  }

  @override
  void dispose() {
    _tick.dispose();
    super.dispose();
  }

  Future<void> _increment() async {
    final HabitsRepository habits = SakinaServices.of(context).habits;
    setState(() => _count++);
    _tick.forward(from: 0);
    HapticFeedback.selectionClick();
    await habits.logTasbihTap();
  }

  void _reset() {
    setState(() => _count = 0);
    HapticFeedback.lightImpact();
  }

  void _selectDhikr(int i) {
    setState(() {
      _index = i;
      _count = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final _Dhikr current = _dhikrs[_index];
    final HabitsRepository habits = SakinaServices.of(context).habits;

    return Scaffold(
      backgroundColor: s.bg,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            SakinaTopBar(
              title: 'Tasbīḥ',
              trailing: Icon(Icons.settings_outlined, color: s.fg2, size: 20),
            ),
            const SizedBox(height: RawTokens.sp2),
            AnimatedBuilder(
              animation: habits,
              builder: (BuildContext context, _) => _RunningTotals(
                today: habits.countFor(HabitKind.tasbih, DateTime.now()),
                total: habits.lifetime(HabitKind.tasbih),
              ),
            ),
            const SizedBox(height: RawTokens.sp3),
            _DhikrPicker(
              dhikrs: _dhikrs,
              selected: _index,
              onSelect: _selectDhikr,
            ),
            const SizedBox(height: RawTokens.sp3 + 2),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  RawTokens.sp5,
                  0,
                  RawTokens.sp5,
                  100,
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(RawTokens.radiusLg),
                  child: InkWell(
                    onTap: _increment,
                    borderRadius: BorderRadius.circular(RawTokens.radiusLg),
                    child: Stack(
                      alignment: Alignment.center,
                      children: <Widget>[
                        Positioned.fill(
                          child: StarGridMotif(opacity: 0.18, color: s.fg3),
                        ),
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
                                  fontSize: RawTokens.fs28,
                                  color: s.fg2,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              current.transliterated,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: RawTokens.fontUi,
                                fontSize: RawTokens.fs12,
                                color: s.fg3,
                                letterSpacing: 0.02 * 12,
                              ),
                            ),
                            const SizedBox(height: RawTokens.sp2),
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
                            const SizedBox(height: RawTokens.sp3),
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
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 92),
              child: _ResetButton(onReset: _reset),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dhikr {
  const _Dhikr(this.arabic, this.transliterated, this.target);
  final String arabic;
  final String transliterated;
  final int target;
}

/// Today / total readout above the picker. Very restrained — labels
/// lowercased, tabular figures, nothing celebratory.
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
        _Pair(label: 'today', value: today, color1: s.fg1, color3: s.fg3),
        const SizedBox(width: RawTokens.sp6),
        Container(width: 1, height: 24, color: s.divider),
        const SizedBox(width: RawTokens.sp6),
        _Pair(label: 'total', value: total, color1: s.fg1, color3: s.fg3),
      ],
    );
  }
}

class _Pair extends StatelessWidget {
  const _Pair({
    required this.label,
    required this.value,
    required this.color1,
    required this.color3,
  });
  final String label;
  final int value;
  final Color color1;
  final Color color3;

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
            color: color3,
            letterSpacing: 0.04 * 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          _format(value),
          style: TextStyle(
            fontFamily: RawTokens.fontDisplay,
            fontSize: 22,
            color: color1,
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
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: RawTokens.sp5),
        itemCount: dhikrs.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (BuildContext context, int i) {
          final bool isSelected = i == selected;
          return GestureDetector(
            onTap: () => onSelect(i),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: RawTokens.sp3,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: isSelected ? RawTokens.midnightClay : s.bgRaised,
                borderRadius: BorderRadius.circular(RawTokens.radiusSm),
              ),
              child: Text(
                dhikrs[i].transliterated,
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: RawTokens.fs12,
                  color: isSelected ? RawTokens.darkFg1 : s.fg2,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// "Hold to reset." A single accidental tap must not erase a session.
class _ResetButton extends StatelessWidget {
  const _ResetButton({required this.onReset});
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Center(
      child: GestureDetector(
        onLongPress: onReset,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(RawTokens.radiusMd),
            border: Border.all(color: s.divider, width: 1),
          ),
          child: Text(
            'Hold to reset',
            style: TextStyle(
              fontFamily: RawTokens.fontUi,
              fontSize: 13,
              color: s.fg1,
              fontWeight: RawTokens.fwMedium,
            ),
          ),
        ),
      ),
    );
  }
}
