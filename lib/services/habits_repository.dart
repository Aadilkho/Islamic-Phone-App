import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/streaks/streak_rules.dart';

/// Activity kinds tracked by the habit dashboard. Persisted as strings.
class HabitKind {
  const HabitKind._();

  static const String tasbih = 'tasbih';
  static const String mosque = 'mosque';
  static const String quran = 'quran';

  static const List<String> all = <String>[tasbih, mosque, quran];
}

/// Single source of truth for the habit dashboard. Records per-day buckets
/// (one int per kind per ISO date) in SharedPreferences and runs the
/// pure-Dart [StreakRules] on app open / new activity.
///
/// Why SharedPreferences and not Drift? Phase 3 needs durability across
/// restarts and that's all. The data shape is "one int per (kind, day)";
/// pulling in build_runner / drift_dev for that would be overkill, and
/// it'd add a CI dependency we don't yet need. When Quran bookmarks +
/// audio cache arrive (Phases 4-5) we'll graduate the relevant tables to
/// Drift; until then this stays simple.
class HabitsRepository extends ChangeNotifier {
  HabitsRepository._(this._prefs);

  static const String _kPrefix = 'habits.';
  static const String _kStreakCurrent = 'habits.streak.current';
  static const String _kStreakLongest = 'habits.streak.longest';
  static const String _kStreakLastActive = 'habits.streak.last_active';
  static const String _kStreakPausedDays = 'habits.streak.paused_days';
  static const String _kStreakWeeklyRegainUsed = 'habits.streak.weekly_regain_used';
  static const String _kStreakWeeklyRegainResetAt = 'habits.streak.weekly_regain_reset_at';

  static Future<HabitsRepository> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final HabitsRepository repo = HabitsRepository._(prefs);
    // Run a quiet streak evaluation on cold start so the dashboard
    // reflects yesterday's state if the user opened today without
    // logging anything.
    await repo._evaluateStreak();
    return repo;
  }

  final SharedPreferences _prefs;

  // ── Per-day counters ────────────────────────────────────────────────

  /// Count for [kind] on [date]'s calendar day.
  int countFor(String kind, DateTime date) {
    return _prefs.getInt(_dayKey(kind, date)) ?? 0;
  }

  /// Sum of [kind] counts in the calendar month containing [at]
  /// (defaults to today).
  int monthSum(String kind, {DateTime? at}) {
    final DateTime now = at ?? DateTime.now();
    final DateTime first = DateTime(now.year, now.month, 1);
    final int days = _daysInMonth(now.year, now.month);
    int sum = 0;
    for (int i = 0; i < days; i++) {
      sum += countFor(kind, first.add(Duration(days: i)));
    }
    return sum;
  }

  /// Last [days] days, oldest first. Each entry tells whether the user
  /// recorded *any* tracked activity that day.
  List<bool> last(int days) {
    final DateTime today = _midnight(DateTime.now());
    return List<bool>.generate(days, (int i) {
      final DateTime d = today.subtract(Duration(days: days - 1 - i));
      return _hadActivityOn(d);
    });
  }

  // ── Logging ─────────────────────────────────────────────────────────

  Future<void> logTasbihTap() => _add(HabitKind.tasbih, 1);
  Future<void> logMosqueVisit() => _add(HabitKind.mosque, 1);
  Future<void> logQuranPages(int pages) => _add(HabitKind.quran, pages);

  // ── Tasbih sessions (one per (date, dhikr) tuple) ──────────────────

  static const String _kSessionPrefix = 'tasbih.session.';
  static const String _kSessionLifetimePrefix = 'tasbih.session.lifetime.';

  String _sessionKey(String dhikrKey, DateTime date) =>
      '$_kSessionPrefix${_iso(date)}.$dhikrKey';

  Future<void> completeTasbihSession(String dhikrKey) async {
    final DateTime today = DateTime.now();
    final String dayK = _sessionKey(dhikrKey, today);
    final String lifeK = '$_kSessionLifetimePrefix$dhikrKey';
    await _prefs.setInt(dayK, (_prefs.getInt(dayK) ?? 0) + 1);
    await _prefs.setInt(lifeK, (_prefs.getInt(lifeK) ?? 0) + 1);
    await _evaluateStreak();
    notifyListeners();
  }

  /// Total tasbih sessions completed today across all dhikr.
  int tasbihSessionsToday() {
    final DateTime today = DateTime.now();
    int sum = 0;
    final String prefix = '$_kSessionPrefix${_iso(today)}.';
    for (final String key in _prefs.getKeys()) {
      if (key.startsWith(prefix)) {
        sum += _prefs.getInt(key) ?? 0;
      }
    }
    return sum;
  }

  /// Total tasbih sessions completed ever.
  int tasbihSessionsLifetime() {
    int sum = 0;
    for (final String key in _prefs.getKeys()) {
      if (key.startsWith(_kSessionLifetimePrefix)) {
        sum += _prefs.getInt(key) ?? 0;
      }
    }
    return sum;
  }

  // ── Tasbih in-progress (draft) count ──────────────────────────────
  // Survives navigation so the user returns to where they left off.
  // Keyed per dhikr transliteration: "tasbih.draft.count.<dhikrKey>".
  // The selected dhikr index is stored separately.

  static const String _kDraftCountPrefix = 'tasbih.draft.count.';
  static const String _kDraftIndex = 'tasbih.draft.index';

  int loadDraftCount(String dhikrKey) =>
      _prefs.getInt('$_kDraftCountPrefix$dhikrKey') ?? 0;

  Future<void> saveDraftCount(String dhikrKey, int count) =>
      _prefs.setInt('$_kDraftCountPrefix$dhikrKey', count);

  int loadDraftIndex() => _prefs.getInt(_kDraftIndex) ?? 0;

  Future<void> saveDraftIndex(int index) =>
      _prefs.setInt(_kDraftIndex, index);

  // ── Quran daily-goal hook ──────────────────────────────────────────

  /// Set by [QuranRepository.advanceForToday] when the goal is met.
  /// Read here so it counts toward the streak even on days when the
  /// user only read the Quran (no tasbih taps, no mosque visit).
  bool _quranGoalMetOn(DateTime d) =>
      _prefs.getBool('quran.day_goal_met.${_iso(d)}') ?? false;

  /// Set by [MosqueDetector] when a visit is auto-logged. Cheap to
  /// read here so the streak engine credits the day even if no tasbih
  /// taps happened.
  bool _mosqueAutoOn(DateTime d) =>
      _prefs.getBool('mosque.auto_detected.${_iso(d)}') ?? false;

  Future<void> _add(String kind, int amount) async {
    if (amount == 0) return;
    final DateTime today = DateTime.now();
    final String dayK = _dayKey(kind, today);
    final String lifetimeK = _lifetimeKey(kind);
    final int currentDay = _prefs.getInt(dayK) ?? 0;
    final int currentLife = _prefs.getInt(lifetimeK) ?? 0;
    await _prefs.setInt(dayK, currentDay + amount);
    await _prefs.setInt(lifetimeK, currentLife + amount);
    await _evaluateStreak();
    notifyListeners();
  }

  /// Lifetime total for [kind]. O(1) — kept incrementally.
  int lifetime(String kind) => _prefs.getInt(_lifetimeKey(kind)) ?? 0;

  String _lifetimeKey(String kind) => '${_kPrefix}lifetime.$kind';

  // ── Streak ──────────────────────────────────────────────────────────

  StreakSnapshot get streak {
    final DateTime now = DateTime.now();
    return StreakSnapshot(
      current: _prefs.getInt(_kStreakCurrent) ?? 0,
      longest: _prefs.getInt(_kStreakLongest) ?? 0,
      lastActiveDate: _readDate(_kStreakLastActive) ?? _midnight(now),
      pausedDays: _prefs.getInt(_kStreakPausedDays) ?? 0,
      weeklyRegainUsed: _prefs.getBool(_kStreakWeeklyRegainUsed) ?? false,
      weeklyRegainResetAt:
          _readDate(_kStreakWeeklyRegainResetAt) ?? _midnight(now),
    );
  }

  Future<void> _evaluateStreak() async {
    const StreakRules rules = StreakRules();
    final DateTime now = DateTime.now();
    final DateTime today = _midnight(now);
    final StreakSnapshot prev = streak;
    final bool hadActivity = _hadActivityOn(today);
    final StreakSnapshot next = rules.evaluate(
      previous: prev,
      now: today,
      hadActivityToday: hadActivity,
      pauseActive: false,
    );
    if (next == prev) return;
    await _writeStreak(next);
  }

  Future<void> _writeStreak(StreakSnapshot s) async {
    await _prefs.setInt(_kStreakCurrent, s.current);
    await _prefs.setInt(_kStreakLongest, s.longest);
    await _writeDate(_kStreakLastActive, s.lastActiveDate);
    await _prefs.setInt(_kStreakPausedDays, s.pausedDays);
    await _prefs.setBool(_kStreakWeeklyRegainUsed, s.weeklyRegainUsed);
    await _writeDate(_kStreakWeeklyRegainResetAt, s.weeklyRegainResetAt);
  }

  // ── Helpers ─────────────────────────────────────────────────────────

  String _dayKey(String kind, DateTime date) =>
      '${_kPrefix}day.$kind.${_iso(date)}';

  bool _hadActivityOn(DateTime d) {
    for (final String kind in HabitKind.all) {
      if (countFor(kind, d) > 0) return true;
    }
    if (_quranGoalMetOn(d)) return true;
    if (_mosqueAutoOn(d)) return true;
    return false;
  }

  DateTime? _readDate(String key) {
    final String? raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  Future<void> _writeDate(String key, DateTime d) =>
      _prefs.setString(key, d.toIso8601String());

  static DateTime _midnight(DateTime d) => DateTime(d.year, d.month, d.day);

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static int _daysInMonth(int year, int month) {
    final DateTime first = DateTime(year, month, 1);
    final DateTime nextMonth = (month == 12)
        ? DateTime(year + 1, 1, 1)
        : DateTime(year, month + 1, 1);
    return nextMonth.difference(first).inDays;
  }
}
