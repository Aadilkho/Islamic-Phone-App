import 'package:adhan_dart/adhan_dart.dart' as adhan;

/// Calculates the five daily prayer times for a given location + date.
///
/// Thin wrapper over `adhan_dart` so the rest of the app never imports
/// a third-party type. When (if) adhan_dart is ever swapped out, only
/// this file changes.
///
/// Pure domain — no Flutter import, no async I/O. Location is resolved
/// by the caller (Phase 1: geolocator; fallback: user-picked city from
/// a bundled list — see `assets/content/cities.json`, not yet shipped).
class PrayerTimesService {
  const PrayerTimesService();

  /// Returns today's times for the caller's location.
  DailyTimes forDate({
    required double latitude,
    required double longitude,
    required DateTime date,
    CalculationMethod method = CalculationMethod.muslimWorldLeague,
    MadhhabSchool madhhab = MadhhabSchool.shafi,
  }) {
    final adhan.Coordinates coords = adhan.Coordinates(latitude, longitude);
    final adhan.CalculationParameters params =
        _methodToParams(method, madhhab);
    final adhan.PrayerTimes t = adhan.PrayerTimes(
      coordinates: coords,
      date: date,
      calculationParameters: params,
    );
    return DailyTimes(
      fajr: t.fajr!,
      sunrise: t.sunrise!,
      dhuhr: t.dhuhr!,
      asr: t.asr!,
      maghrib: t.maghrib!,
      isha: t.isha!,
    );
  }

  adhan.CalculationParameters _methodToParams(
    CalculationMethod m,
    MadhhabSchool madhhab,
  ) {
    final adhan.CalculationParameters p = switch (m) {
      CalculationMethod.muslimWorldLeague =>
        adhan.CalculationMethodParameters.muslimWorldLeague(),
      CalculationMethod.egyptian =>
        adhan.CalculationMethodParameters.egyptian(),
      CalculationMethod.karachi => adhan.CalculationMethodParameters.karachi(),
      CalculationMethod.ummAlQura =>
        adhan.CalculationMethodParameters.ummAlQura(),
      CalculationMethod.dubai => adhan.CalculationMethodParameters.dubai(),
      CalculationMethod.qatar => adhan.CalculationMethodParameters.qatar(),
      CalculationMethod.kuwait => adhan.CalculationMethodParameters.kuwait(),
      CalculationMethod.moonsightingCommittee =>
        adhan.CalculationMethodParameters.moonsightingCommittee(),
      CalculationMethod.singapore =>
        adhan.CalculationMethodParameters.singapore(),
      CalculationMethod.turkey => adhan.CalculationMethodParameters.turkiye(),
      CalculationMethod.tehran => adhan.CalculationMethodParameters.tehran(),
      CalculationMethod.northAmerica =>
        adhan.CalculationMethodParameters.northAmerica(),
    };
    p.madhab = switch (madhhab) {
      MadhhabSchool.shafi => adhan.Madhab.shafi,
      MadhhabSchool.hanafi => adhan.Madhab.hanafi,
    };
    return p;
  }
}

/// Five prayer times + sunrise, for a single day.
class DailyTimes {
  const DailyTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;

  /// The *next* prayer after [now], with the time and name. If Isha has
  /// already passed, this returns tomorrow's Fajr via the caller's
  /// responsibility to re-query (we don't fetch tomorrow here — keeping
  /// this class pure).
  ({Prayer name, DateTime at})? nextAfter(DateTime now) {
    if (now.isBefore(fajr)) return (name: Prayer.fajr, at: fajr);
    if (now.isBefore(sunrise)) return (name: Prayer.sunrise, at: sunrise);
    if (now.isBefore(dhuhr)) return (name: Prayer.dhuhr, at: dhuhr);
    if (now.isBefore(asr)) return (name: Prayer.asr, at: asr);
    if (now.isBefore(maghrib)) return (name: Prayer.maghrib, at: maghrib);
    if (now.isBefore(isha)) return (name: Prayer.isha, at: isha);
    return null;
  }
}

enum Prayer { fajr, sunrise, dhuhr, asr, maghrib, isha }

enum CalculationMethod {
  muslimWorldLeague,
  egyptian,
  karachi,
  ummAlQura,
  dubai,
  qatar,
  kuwait,
  moonsightingCommittee,
  singapore,
  turkey,
  tehran,
  northAmerica,
}

enum MadhhabSchool { shafi, hanafi }
