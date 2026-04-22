import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/features/tasbih/tasbih_session.dart';

void main() {
  group('SessionLevel.forDuration', () {
    test('0 minutes → reflect', () {
      expect(SessionLevel.forDuration(Duration.zero), equals(SessionLevel.reflect));
    });

    test('1 min 59 sec → reflect', () {
      expect(
        SessionLevel.forDuration(const Duration(minutes: 1, seconds: 59)),
        equals(SessionLevel.reflect),
      );
    });

    test('exactly 2 minutes → reflect (threshold is exclusive lower bound for engage)', () {
      expect(
        SessionLevel.forDuration(const Duration(minutes: 2)),
        equals(SessionLevel.reflect),
      );
    });

    test('exactly 10 minutes → engage', () {
      expect(
        SessionLevel.forDuration(const Duration(minutes: 10)),
        equals(SessionLevel.engage),
      );
    });

    test('exactly 20 minutes → dwell', () {
      expect(
        SessionLevel.forDuration(const Duration(minutes: 20)),
        equals(SessionLevel.dwell),
      );
    });

    test('exactly 30 minutes → immerse', () {
      expect(
        SessionLevel.forDuration(const Duration(minutes: 30)),
        equals(SessionLevel.immerse),
      );
    });

    test('60 minutes → immerse', () {
      expect(
        SessionLevel.forDuration(const Duration(hours: 1)),
        equals(SessionLevel.immerse),
      );
    });
  });

  group('TasbihSession', () {
    test('count starts at 0', () {
      final TasbihSession s = TasbihSession(
        id: 'a',
        dhikr: 'Subḥān Allāh',
        startedAt: DateTime(2025),
      );
      expect(s.count, equals(0));
    });

    test('incrementBy adds to count', () {
      final TasbihSession s = TasbihSession(
        id: 'b',
        dhikr: 'Subḥān Allāh',
        startedAt: DateTime(2025),
      );
      s.incrementBy(33);
      s.incrementBy(33);
      s.incrementBy(34);
      expect(s.count, equals(100));
    });

    test('incrementBy defaults to 1', () {
      final TasbihSession s = TasbihSession(
        id: 'c',
        dhikr: 'Allāhu Akbar',
        startedAt: DateTime(2025),
      );
      s.incrementBy();
      expect(s.count, equals(1));
    });

    test('end sets endedAt and fixes duration', () {
      final DateTime start = DateTime(2025, 3, 1, 8, 0, 0);
      final DateTime finish = DateTime(2025, 3, 1, 8, 25, 0);
      final TasbihSession s = TasbihSession(
        id: 'd',
        dhikr: 'Al-ḥamdu lillāh',
        startedAt: start,
      );
      s.end(finish);
      expect(s.endedAt, equals(finish));
      expect(s.duration, equals(const Duration(minutes: 25)));
      expect(s.level, equals(SessionLevel.dwell));
    });

    test('level reflects live duration before end() is called', () {
      final DateTime start = DateTime.now().subtract(const Duration(minutes: 35));
      final TasbihSession s = TasbihSession(
        id: 'e',
        dhikr: 'Subḥān Allāh',
        startedAt: start,
      );
      expect(s.level, equals(SessionLevel.immerse));
    });
  });
}
