import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/features/streaks/streak_rules.dart';

StreakSnapshot _snap({
  int current = 1,
  int longest = 1,
  DateTime? lastActive,
  int pausedDays = 0,
  bool weeklyRegainUsed = false,
  DateTime? weeklyRegainResetAt,
}) {
  final DateTime d = lastActive ?? DateTime(2025, 1, 1);
  return StreakSnapshot(
    current: current,
    longest: longest,
    lastActiveDate: d,
    pausedDays: pausedDays,
    weeklyRegainUsed: weeklyRegainUsed,
    weeklyRegainResetAt: weeklyRegainResetAt ?? d.add(const Duration(days: 7)),
  );
}

void main() {
  const StreakRules rules = StreakRules();

  group('StreakRules', () {
    test('consecutive day with activity increments current and longest', () {
      final StreakSnapshot prev = _snap(
        current: 5,
        longest: 5,
        lastActive: DateTime(2025, 1, 1),
      );
      final StreakSnapshot next = rules.evaluate(
        previous: prev,
        now: DateTime(2025, 1, 2),
        hadActivityToday: true,
        pauseActive: false,
      );
      expect(next.current, equals(6));
      expect(next.longest, equals(6));
      expect(next.lastActiveDate, equals(DateTime(2025, 1, 2)));
    });

    test('longest is not updated when current stays below it', () {
      final StreakSnapshot prev = _snap(
        current: 3,
        longest: 10,
        lastActive: DateTime(2025, 1, 1),
      );
      final StreakSnapshot next = rules.evaluate(
        previous: prev,
        now: DateTime(2025, 1, 2),
        hadActivityToday: true,
        pauseActive: false,
      );
      expect(next.current, equals(4));
      expect(next.longest, equals(10));
    });

    test('no activity today leaves snapshot unchanged', () {
      final StreakSnapshot prev = _snap(current: 3, lastActive: DateTime(2025, 1, 1));
      final StreakSnapshot next = rules.evaluate(
        previous: prev,
        now: DateTime(2025, 1, 2),
        hadActivityToday: false,
        pauseActive: false,
      );
      expect(next.current, equals(3));
    });

    test('same day as last-active returns snapshot unchanged', () {
      final StreakSnapshot prev = _snap(current: 4, lastActive: DateTime(2025, 1, 1, 9));
      final StreakSnapshot next = rules.evaluate(
        previous: prev,
        now: DateTime(2025, 1, 1, 20),
        hadActivityToday: true,
        pauseActive: false,
      );
      expect(next.current, equals(4));
    });

    test('pause freezes streak and increments pausedDays only', () {
      final StreakSnapshot prev = _snap(
        current: 10,
        pausedDays: 2,
        lastActive: DateTime(2025, 1, 1),
      );
      final StreakSnapshot next = rules.evaluate(
        previous: prev,
        now: DateTime(2025, 1, 5),
        hadActivityToday: false,
        pauseActive: true,
      );
      expect(next.current, equals(10));
      expect(next.pausedDays, equals(3));
    });

    test('one missed day with weekly regain available extends streak', () {
      final StreakSnapshot prev = _snap(
        current: 7,
        longest: 7,
        lastActive: DateTime(2025, 1, 1),
        weeklyRegainUsed: false,
      );
      final StreakSnapshot next = rules.evaluate(
        previous: prev,
        now: DateTime(2025, 1, 3),
        hadActivityToday: true,
        pauseActive: false,
      );
      expect(next.current, equals(8));
      expect(next.weeklyRegainUsed, isTrue);
    });

    test('one missed day when regain already used resets streak to 1', () {
      final StreakSnapshot prev = _snap(
        current: 7,
        lastActive: DateTime(2025, 1, 1),
        weeklyRegainUsed: true,
      );
      final StreakSnapshot next = rules.evaluate(
        previous: prev,
        now: DateTime(2025, 1, 3),
        hadActivityToday: true,
        pauseActive: false,
      );
      expect(next.current, equals(1));
      expect(next.weeklyRegainUsed, isFalse);
    });

    test('gap > 2 days with activity resets current to 1, preserves longest', () {
      final StreakSnapshot prev = _snap(
        current: 20,
        longest: 20,
        lastActive: DateTime(2025, 1, 1),
      );
      final StreakSnapshot next = rules.evaluate(
        previous: prev,
        now: DateTime(2025, 1, 6),
        hadActivityToday: true,
        pauseActive: false,
      );
      expect(next.current, equals(1));
      expect(next.longest, equals(20));
    });

    test('gap > 2 days with no activity returns previous unchanged', () {
      final StreakSnapshot prev = _snap(current: 20, lastActive: DateTime(2025, 1, 1));
      final StreakSnapshot next = rules.evaluate(
        previous: prev,
        now: DateTime(2025, 1, 10),
        hadActivityToday: false,
        pauseActive: false,
      );
      expect(next.current, equals(20));
    });
  });
}
