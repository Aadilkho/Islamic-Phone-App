import 'package:flutter/material.dart';

import '../theme/sakina_tokens.dart';
import '../theme/tokens.dart';

/// Habit dashboard — quiet metrics, 8-week dot grid, reminders.
/// Mirrors `QuranHabits.jsx` → `HabitsScreen`.
///
/// Critical brief rules encoded here:
/// - No "streak" word anywhere.
/// - No trophy / fire / confetti.
/// - Metric copy is observational ("1,284 counts") not motivational
///   ("1,284 🔥 amazing!").
/// - The dot grid shows adherence, not escalation — colour does not
///   grow hotter with consecutive days.
///
/// Real data comes from `SessionsDao` + `StreakService` in Phase 3. This
/// file owns layout only.
class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _HabitsHeader(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                RawTokens.sp5,
                RawTokens.sp2,
                RawTokens.sp5,
                100,
              ),
              children: <Widget>[
                const _MetricRow(),
                const SizedBox(height: RawTokens.sp3 + 2),
                const _DotGrid(),
                const SizedBox(height: RawTokens.sp3 + 2),
                const _RemindersCard(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HabitsHeader extends StatelessWidget {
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
                  'Shawwāl',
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
          Icon(Icons.settings_outlined, color: s.fg2, size: 22),
        ],
      ),
    );
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const <Widget>[
        Expanded(
          child: _HabitMetric(label: 'tasbīḥ', value: '1,284', unit: 'counts'),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _HabitMetric(label: 'mosque', value: '9', unit: 'visits'),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _HabitMetric(label: 'Quran', value: '42', unit: 'pages'),
        ),
      ],
    );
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

class _DotGrid extends StatelessWidget {
  const _DotGrid();

  // 8 weeks × 7 days of adherence. 1 = kept, 0 = missed. Placeholder
  // data shape; real values come from the sessions DB (Phase 3).
  static const List<List<int>> _pattern = <List<int>>[
    <int>[0, 1, 1, 0, 1, 1, 1],
    <int>[1, 1, 1, 1, 1, 0, 1],
    <int>[1, 0, 1, 1, 1, 1, 1],
    <int>[1, 1, 1, 1, 1, 1, 1],
    <int>[0, 1, 1, 1, 0, 1, 1],
    <int>[1, 1, 1, 1, 1, 1, 1],
    <int>[1, 1, 0, 1, 1, 1, 1],
    <int>[1, 1, 1, 1, 1, 1, 0],
  ];

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final int kept =
        _pattern.expand((List<int> w) => w).where((int v) => v == 1).length;
    final int total =
        _pattern.expand((List<int> w) => w).length;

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
                'fajr on time · 8 weeks',
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 11,
                  color: s.fg3,
                  letterSpacing: 0.04 * 11,
                ),
              ),
              Text(
                '$kept / $total',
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
          Row(
            children: <Widget>[
              for (int i = 0; i < _pattern.length; i++) ...<Widget>[
                Column(
                  children: <Widget>[
                    for (int j = 0; j < _pattern[i].length; j++) ...<Widget>[
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: _pattern[i][j] == 1
                              ? s.accent.withOpacity(0.85)
                              : RawTokens.creamedOat,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      if (j < _pattern[i].length - 1)
                        const SizedBox(height: 6),
                    ],
                  ],
                ),
                if (i < _pattern.length - 1) const SizedBox(width: 6),
              ],
            ],
          ),
        ],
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
          const _ReminderRow(title: 'Fajr azan', time: '4:52', on: true),
          const _ReminderRow(
            title: 'Quran — 2 pages',
            time: 'after Maghrib',
            on: true,
          ),
          const _ReminderRow(
            title: 'Evening dhikr',
            time: 'after ʿAṣr',
            on: false,
          ),
        ],
      ),
    );
  }
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    required this.title,
    required this.time,
    required this.on,
  });

  final String title;
  final String time;
  final bool on;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: <Widget>[
          Icon(Icons.notifications_none, color: s.fg2, size: 20),
          const SizedBox(width: RawTokens.sp3),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: RawTokens.fs14,
                    color: s.fg1,
                  ),
                ),
                Text(
                  time,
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
          ),
          _Toggle(on: on),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.on});
  final bool on;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return SizedBox(
      width: 40,
      height: 22,
      child: Stack(
        children: <Widget>[
          AnimatedContainer(
            duration: RawTokens.durFast,
            decoration: BoxDecoration(
              color: on ? s.accent : RawTokens.creamedOat,
              borderRadius: BorderRadius.circular(RawTokens.radiusPill),
            ),
          ),
          AnimatedPositioned(
            duration: RawTokens.durFast,
            curve: RawTokens.easeSettle,
            top: 2,
            left: on ? 20 : 2,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: s.bg,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Colors.black.withOpacity(0.14),
                    blurRadius: 2,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
