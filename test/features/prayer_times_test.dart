import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/features/prayer_times/prayer_times_service.dart';

void main() {
  const PrayerTimesService service = PrayerTimesService();

  group('PrayerTimesService.forDate', () {
    // London, 21 March 2025 (equinox — easy to reason about).
    late DailyTimes times;

    setUpAll(() {
      times = service.forDate(
        latitude: 51.5074,
        longitude: -0.1278,
        date: DateTime.utc(2025, 3, 21),
      );
    });

    test('times are in strict chronological order', () {
      expect(times.fajr.isBefore(times.sunrise), isTrue);
      expect(times.sunrise.isBefore(times.dhuhr), isTrue);
      expect(times.dhuhr.isBefore(times.asr), isTrue);
      expect(times.asr.isBefore(times.maghrib), isTrue);
      expect(times.maghrib.isBefore(times.isha), isTrue);
    });

    test('all times fall on the requested date (UTC)', () {
      for (final DateTime t in [
        times.fajr,
        times.sunrise,
        times.dhuhr,
        times.asr,
        times.maghrib,
        times.isha,
      ]) {
        final DateTime utc = t.toUtc();
        expect(utc.year, equals(2025), reason: 'year mismatch for $t');
        expect(utc.month, equals(3), reason: 'month mismatch for $t');
        expect(utc.day, equals(21), reason: 'day mismatch for $t');
      }
    });

    test('fajr is before 06:00 UTC for London in March', () {
      expect(times.fajr.toUtc().hour, lessThan(6));
    });

    test('dhuhr is around noon UTC for London in March', () {
      final int h = times.dhuhr.toUtc().hour;
      expect(h, greaterThanOrEqualTo(11));
      expect(h, lessThanOrEqualTo(13));
    });

    test('Hanafi asr is later than Shafi asr', () {
      final DailyTimes shafi = service.forDate(
        latitude: 51.5074,
        longitude: -0.1278,
        date: DateTime.utc(2025, 3, 21),
        madhhab: MadhhabSchool.shafi,
      );
      final DailyTimes hanafi = service.forDate(
        latitude: 51.5074,
        longitude: -0.1278,
        date: DateTime.utc(2025, 3, 21),
        madhhab: MadhhabSchool.hanafi,
      );
      expect(hanafi.asr.isAfter(shafi.asr), isTrue);
    });
  });

  group('DailyTimes.nextAfter', () {
    final DateTime base = DateTime(2025, 3, 21);
    final DailyTimes t = DailyTimes(
      fajr: base.add(const Duration(hours: 4)),
      sunrise: base.add(const Duration(hours: 6)),
      dhuhr: base.add(const Duration(hours: 12)),
      asr: base.add(const Duration(hours: 15)),
      maghrib: base.add(const Duration(hours: 18)),
      isha: base.add(const Duration(hours: 20)),
    );

    test('before fajr → fajr', () {
      expect(
        t.nextAfter(base.add(const Duration(hours: 2)))?.name,
        equals(Prayer.fajr),
      );
    });

    test('between fajr and sunrise → sunrise', () {
      expect(
        t.nextAfter(base.add(const Duration(hours: 5)))?.name,
        equals(Prayer.sunrise),
      );
    });

    test('between sunrise and dhuhr → dhuhr', () {
      expect(
        t.nextAfter(base.add(const Duration(hours: 9)))?.name,
        equals(Prayer.dhuhr),
      );
    });

    test('between dhuhr and asr → asr', () {
      expect(
        t.nextAfter(base.add(const Duration(hours: 13)))?.name,
        equals(Prayer.asr),
      );
    });

    test('between asr and maghrib → maghrib', () {
      expect(
        t.nextAfter(base.add(const Duration(hours: 16)))?.name,
        equals(Prayer.maghrib),
      );
    });

    test('between maghrib and isha → isha', () {
      expect(
        t.nextAfter(base.add(const Duration(hours: 19)))?.name,
        equals(Prayer.isha),
      );
    });

    test('after isha → null (caller re-queries for tomorrow)', () {
      expect(t.nextAfter(base.add(const Duration(hours: 22))), isNull);
    });
  });
}
