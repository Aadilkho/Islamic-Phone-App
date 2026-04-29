import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../core/app_routes.dart';
import '../features/streaks/streak_rules.dart';
import '../services/habits_repository.dart';
import '../services/sakina_services.dart';
import '../theme/sakina_tokens.dart';
import '../theme/tokens.dart';

/// Habit dashboard — quiet metrics, 8-week dot grid, streak readout,
/// quick-log buttons for mosque visits and Quran pages.
///
/// Brief constraints encoded:
/// - No "streak" word in user-facing copy. We say "days in a row".
/// - No trophy / fire / confetti.
/// - No motivational language. Numbers stand on their own.
/// - Dot grid shows adherence, not escalation — colour does not grow
///   hotter with consecutive days.
class HabitsScreen extends StatefulWidget {
  const HabitsScreen({super.key});

  @override
  State<HabitsScreen> createState() => _HabitsScreenState();
}

class _HabitsScreenState extends State<HabitsScreen> {
  @override
  Widget build(BuildContext context) {
    final HabitsRepository habits = SakinaServices.of(context).habits;
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        habits,
        SakinaServices.of(context).onboarding,
      ]),
      builder: (BuildContext context, _) => SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const _HabitsHeader(),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  RawTokens.sp5,
                  RawTokens.sp2,
                  RawTokens.sp5,
                  100,
                ),
                children: <Widget>[
                  _StreakCard(streak: habits.streak),
                  const SizedBox(height: RawTokens.sp3 + 2),
                  _MetricRow(habits: habits),
                  const SizedBox(height: RawTokens.sp3 + 2),
                  _QuickLog(habits: habits),
                  const SizedBox(height: RawTokens.sp3 + 2),
                  _DotGrid(habits: habits),
                  const SizedBox(height: RawTokens.sp3 + 2),
                  const _RemindersCard(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HabitsHeader extends StatelessWidget {
  const _HabitsHeader();

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        RawTokens.sp5,
        RawTokens.sp4 + 2,
        RawTokens.sp5,
        RawTokens.sp2,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'this month',
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: RawTokens.fs12,
                    color: s.fg3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  DateFormat('MMMM').format(DateTime.now()),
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
          IconButton(
            tooltip: 'Settings',
            padding: EdgeInsets.zero,
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.settings_outlined, color: s.fg2, size: 22),
            onPressed: () => context.go(AppRoutes.settings),
          ),
        ],
      ),
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.streak});
  final StreakSnapshot streak;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Container(
      padding: const EdgeInsets.fromLTRB(
        RawTokens.sp6,
        RawTokens.sp4,
        RawTokens.sp6,
        RawTokens.sp4,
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
                Text(
                  'days in a row',
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: 11,
                    color: s.fg3,
                    letterSpacing: 0.04 * 11,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Text(
                      '${streak.current}',
                      style: TextStyle(
                        fontFamily: RawTokens.fontDisplay,
                        fontSize: 56,
                        color: s.fg1,
                        letterSpacing: -0.02 * 56,
                        height: 1.0,
                        fontFeatures: const <FontFeature>[
                          FontFeature.tabularFigures(),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        streak.current == 1 ? 'day' : 'days',
                        style: TextStyle(
                          fontFamily: RawTokens.fontUi,
                          fontSize: RawTokens.fs14,
                          color: s.fg3,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Text(
                  'longest',
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: 11,
                    color: s.fg3,
                    letterSpacing: 0.04 * 11,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${streak.longest}',
                  style: TextStyle(
                    fontFamily: RawTokens.fontDisplay,
                    fontSize: 22,
                    color: s.fg2,
                    letterSpacing: -0.015 * 22,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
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

class _MetricRow extends StatelessWidget {
  const _MetricRow({required this.habits});
  final HabitsRepository habits;

  @override
  Widget build(BuildContext context) {
    final bool showMosque =
        SakinaServices.of(context).onboarding.mosqueTrackingEnabled;
    return Row(
      children: <Widget>[
        Expanded(
          child: _HabitMetric(
            label: 'tasbīḥ',
            value: _formatThousands(habits.monthSum(HabitKind.tasbih)),
            unit: 'counts',
          ),
        ),
        if (showMosque) ...<Widget>[
          const SizedBox(width: 10),
          Expanded(
            child: _HabitMetric(
              label: 'mosque',
              value: '${habits.monthSum(HabitKind.mosque)}',
              unit: 'visits',
            ),
          ),
        ],
        const SizedBox(width: 10),
        Expanded(
          child: _HabitMetric(
            label: 'Quran',
            value: '${habits.monthSum(HabitKind.quran)}',
            unit: 'pages',
          ),
        ),
      ],
    );
  }

  static String _formatThousands(int n) {
    final String s = n.toString();
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) out.write(',');
      out.write(s[i]);
    }
    return out.toString();
  }
}

class _HabitMetric extends StatelessWidget {
  const _HabitMetric({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: s.bgRaised,
        borderRadius: BorderRadius.circular(RawTokens.radiusMd),
        boxShadow: s.shadowWhisper,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: TextStyle(
              fontFamily: RawTokens.fontUi,
              fontSize: 11,
              color: s.fg3,
              letterSpacing: 0.04 * 11,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontFamily: RawTokens.fontDisplay,
              fontSize: RawTokens.fs28,
              color: s.fg1,
              letterSpacing: -0.018 * RawTokens.fs28,
              height: 1.1,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            unit,
            style: TextStyle(
              fontFamily: RawTokens.fontUi,
              fontSize: 11,
              color: s.fg3,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickLog extends StatelessWidget {
  const _QuickLog({required this.habits});
  final HabitsRepository habits;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: RawTokens.sp4,
        vertical: RawTokens.sp4,
      ),
      decoration: BoxDecoration(
        color: s.bgRaised,
        borderRadius: BorderRadius.circular(RawTokens.radiusMd),
        boxShadow: s.shadowWhisper,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'log',
            style: TextStyle(
              fontFamily: RawTokens.fontUi,
              fontSize: 11,
              color: s.fg3,
              letterSpacing: 0.04 * 11,
            ),
          ),
          const SizedBox(height: 10),
          if (SakinaServices.of(context).onboarding.mosqueTrackingEnabled) ...<Widget>[
            _LogButton(
              label: '+1 mosque visit',
              onTap: () async {
                HapticFeedback.selectionClick();
                await habits.logMosqueVisit();
              },
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: <Widget>[
              Expanded(
                child: _LogButton(
                  label: '+1 page',
                  compact: true,
                  onTap: () async {
                    HapticFeedback.selectionClick();
                    await habits.logQuranPages(1);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _LogButton(
                  label: '+5 pages',
                  compact: true,
                  onTap: () async {
                    HapticFeedback.selectionClick();
                    await habits.logQuranPages(5);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _LogButton(
                  label: '+10 pages',
                  compact: true,
                  onTap: () async {
                    HapticFeedback.selectionClick();
                    await habits.logQuranPages(10);
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LogButton extends StatelessWidget {
  const _LogButton({
    required this.label,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(RawTokens.radiusSm),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 14,
            vertical: compact ? 10 : 12,
          ),
          decoration: BoxDecoration(
            color: s.bg,
            border: Border.all(color: s.divider, width: 1),
            borderRadius: BorderRadius.circular(RawTokens.radiusSm),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: compact ? 12 : RawTokens.fs14,
                color: s.fg1,
                fontWeight: RawTokens.fwMedium,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DotGrid extends StatelessWidget {
  const _DotGrid({required this.habits});
  final HabitsRepository habits;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final List<bool> last = habits.last(56);
    final int kept = last.where((bool v) => v).length;

    return Container(
      padding: const EdgeInsets.all(18),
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
                'last 8 weeks',
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 11,
                  color: s.fg3,
                  letterSpacing: 0.04 * 11,
                ),
              ),
              Text(
                '$kept / 56',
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
          const SizedBox(height: 10),
          // 8 columns × 7 rows. Oldest week leftmost; today at bottom-right.
          Row(
            children: <Widget>[
              for (int col = 0; col < 8; col++) ...<Widget>[
                Column(
                  children: <Widget>[
                    for (int row = 0; row < 7; row++) ...<Widget>[
                      _Dot(
                        on: last[col * 7 + row],
                        accent: s.accent,
                      ),
                      if (row < 6) const SizedBox(height: 6),
                    ],
                  ],
                ),
                if (col < 7) const SizedBox(width: 6),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.on, required this.accent});
  final bool on;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      decoration: BoxDecoration(
        color: on ? accent : RawTokens.creamedOat,
        borderRadius: BorderRadius.circular(3),
      ),
    );
  }
}

class _RemindersCard extends StatelessWidget {
  const _RemindersCard();

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: s.bgRaised,
        borderRadius: BorderRadius.circular(RawTokens.radiusMd),
        boxShadow: s.shadowWhisper,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 4),
            child: Text(
              'reminders',
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: 11,
                color: s.fg3,
                letterSpacing: 0.04 * 11,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Text(
              'Reminders coming in a future update.',
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: RawTokens.fs14,
                color: s.fg3,
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
