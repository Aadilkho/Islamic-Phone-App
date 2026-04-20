import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/sakina_tokens.dart';
import '../theme/tokens.dart';
import '../widgets/motifs/star_grid_motif.dart';
import '../widgets/shell/sakina_top_bar.dart';

/// Tasbih counter — giant centred digit, dhikr name above, reset below,
/// subtle star-grid behind. Mirrors `TasbihQiblah.jsx` → `TasbihScreen`.
///
/// Session logging to SQLite happens in a later commit (Phase 3). This
/// screen's state is in-memory only.
class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});

  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen>
    with SingleTickerProviderStateMixin {
  static const List<_Dhikr> _dhikrs = <_Dhikr>[
    _Dhikr('سُبْحَانَ ٱللَّٰه', 'Subḥān Allāh', 33),
    _Dhikr('ٱلْحَمْدُ لِلَّٰه', 'Alḥamdulillāh', 33),
    _Dhikr('ٱللَّٰهُ أَكْبَر', 'Allāhu akbar', 34),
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

  void _increment() {
    setState(() => _count++);
    _tick.forward(from: 0);
    // Subtle haptic — never aggressive. The brief uses `selectionClick`
    // as the implicit baseline.
    HapticFeedback.selectionClick();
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
                                style: TextStyle(
                                  fontFamily: RawTokens.fontArabicDisplay,
                                  fontSize: RawTokens.fs28,
                                  color: s.fg2,
                                ),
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
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        for (int i = 0; i < dhikrs.length; i++) ...<Widget>[
          GestureDetector(
            onTap: () => onSelect(i),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: RawTokens.sp3,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: i == selected ? RawTokens.midnightClay : s.bgRaised,
                borderRadius: BorderRadius.circular(RawTokens.radiusSm),
              ),
              child: Text(
                dhikrs[i].transliterated,
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: RawTokens.fs12,
                  color: i == selected ? RawTokens.darkFg1 : s.fg2,
                ),
              ),
            ),
          ),
          if (i < dhikrs.length - 1) const SizedBox(width: 6),
        ],
      ],
    );
  }
}

/// "Hold to reset." The label comes from the design's voice rules —
/// never "Tap to reset your counter." Hold is intentional: a single
/// accidental tap must not erase a session.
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
