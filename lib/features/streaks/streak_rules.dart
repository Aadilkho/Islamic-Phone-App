/// Pure functions implementing the streak rules from the brief.
///
/// - Any tracked activity (tasbih, mosque, Quran) keeps the streak for
///   that day.
/// - Weekly automatic regain: forgives one missed day per rolling 7-day
///   window, without user action.
/// - Up to 3 missed days can be manually regained within 7 days of
///   breaking (not implemented yet; UI is Phase 3).
/// - Menstruation pause: when toggled on, the streak freezes rather
///   than breaks.
///
/// **Deliberate omissions the brief rules out:**
/// - No "streak anxiety" notifications. The streak is never surfaced
///   in a push notification.
/// - No "streak broken" animation or badge-strip. If a streak ends,
///   it is simply counted from zero next time.
/// - No leaderboard, no share card, no social surface.
///
/// This file is pure Dart. Persistence is handled by StreakRepository
/// (Phase 3 commit).
class StreakRules {
  const StreakRules();

  /// Decide what today's streak count should be, given yesterday's
  /// snapshot and whether the user registered any activity today.
  StreakSnapshot evaluate({
    required StreakSnapshot previous,
    required DateTime now,
    required bool hadActivityToday,
    required bool pauseActive,
  }) {
    // Pause trumps everything — same count, same "last active," but
    // mark the day as paused so the 7-day regain window doesn't tick.
    if (pauseActive) {
      return previous.copyWith(pausedDays: previous.pausedDays + 1);
    }

    final DateTime lastActive = previous.lastActiveDate;
    final int daysSinceLast = _daysBetween(lastActive, now);

    if (daysSinceLast == 0) {
      // Same day as last-active. Activity (or absence) doesn't change
      // the count; just carry through.
      return previous;
    }

    if (hadActivityToday && daysSinceLast == 1) {
      return previous.copyWith(
        current: previous.current + 1,
        longest:
            previous.current + 1 > previous.longest
                ? previous.current + 1
                : previous.longest,
        lastActiveDate: now,
      );
    }

    if (hadActivityToday && daysSinceLast == 2 && !previous.weeklyRegainUsed) {
      // One missed day, weekly auto-regain forgives it.
      return previous.copyWith(
        current: previous.current + 1,
        longest:
            previous.current + 1 > previous.longest
                ? previous.current + 1
                : previous.longest,
        lastActiveDate: now,
        weeklyRegainUsed: true,
        weeklyRegainResetAt: now.add(const Duration(days: 7)),
      );
    }

    if (hadActivityToday) {
      // Gap > 2 days (or regain already used). Streak restarts.
      return previous.copyWith(
        current: 1,
        lastActiveDate: now,
        weeklyRegainUsed: false,
      );
    }

    // No activity today, no pause. Leave the snapshot; evaluation
    // runs again tomorrow.
    return previous;
  }

  int _daysBetween(DateTime a, DateTime b) {
    final DateTime da = DateTime(a.year, a.month, a.day);
    final DateTime db = DateTime(b.year, b.month, b.day);
    return db.difference(da).inDays;
  }
}

class StreakSnapshot {
  const StreakSnapshot({
    required this.current,
    required this.longest,
    required this.lastActiveDate,
    required this.pausedDays,
    required this.weeklyRegainUsed,
    required this.weeklyRegainResetAt,
  });

  final int current;
  final int longest;
  final DateTime lastActiveDate;
  final int pausedDays;
  final bool weeklyRegainUsed;
  final DateTime weeklyRegainResetAt;

  StreakSnapshot copyWith({
    int? current,
    int? longest,
    DateTime? lastActiveDate,
    int? pausedDays,
    bool? weeklyRegainUsed,
    DateTime? weeklyRegainResetAt,
  }) {
    return StreakSnapshot(
      current: current ?? this.current,
      longest: longest ?? this.longest,
      lastActiveDate: lastActiveDate ?? this.lastActiveDate,
      pausedDays: pausedDays ?? this.pausedDays,
      weeklyRegainUsed: weeklyRegainUsed ?? this.weeklyRegainUsed,
      weeklyRegainResetAt: weeklyRegainResetAt ?? this.weeklyRegainResetAt,
    );
  }
}
