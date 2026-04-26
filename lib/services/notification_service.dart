import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../features/prayer_times/prayer_times_service.dart';

/// Five prayers — and Sunrise — that the app can remind the user about.
class PrayerKey {
  const PrayerKey._();
  static const String fajr = 'fajr';
  static const String sunrise = 'sunrise';
  static const String dhuhr = 'dhuhr';
  static const String asr = 'asr';
  static const String maghrib = 'maghrib';
  static const String isha = 'isha';
  static const List<String> all = <String>[
    fajr,
    sunrise,
    dhuhr,
    asr,
    maghrib,
    isha,
  ];
}

/// Daily-prayer notification scheduler. Wraps `flutter_local_notifications`
/// + `timezone` and exposes a `reschedule(...)` entry point that the app
/// calls whenever location, settings, or per-prayer toggles change.
///
/// Scheduling is "next 7 days of enabled prayers". On every app open we
/// cancel + reschedule, so the queue never grows stale.
class NotificationService extends ChangeNotifier {
  NotificationService._({
    required FlutterLocalNotificationsPlugin plugin,
    required SharedPreferences prefs,
  })  : _plugin = plugin,
        _prefs = prefs;

  static const String _kChannelId = 'prayer_times';
  static const String _kChannelName = 'Prayer times';
  static const String _kChannelDesc = 'Daily prayer-time reminders';

  /// Persisted enable flags, one per prayer (default: off — user opts in).
  static const String _kPrefix = 'notif.';

  static Future<NotificationService> init() async {
    tzdata.initializeTimeZones();
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final FlutterLocalNotificationsPlugin plugin =
        FlutterLocalNotificationsPlugin();

    await plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@drawable/ic_launcher'),
      ),
    );

    final AndroidFlutterLocalNotificationsPlugin? android = plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _kChannelId,
        _kChannelName,
        description: _kChannelDesc,
        importance: Importance.high,
        playSound: true,
      ),
    );

    return NotificationService._(plugin: plugin, prefs: prefs);
  }

  final FlutterLocalNotificationsPlugin _plugin;
  final SharedPreferences _prefs;

  bool isEnabled(String prayerKey) =>
      _prefs.getBool('$_kPrefix$prayerKey') ?? false;

  Future<void> setEnabled(String prayerKey, bool enabled) async {
    await _prefs.setBool('$_kPrefix$prayerKey', enabled);
    notifyListeners();
  }

  /// Asks the OS for permission to post notifications. Idempotent.
  /// Returns true if the user granted (or had previously granted).
  Future<bool> requestPermission() async {
    final AndroidFlutterLocalNotificationsPlugin? android = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) return true;
    final bool? granted = await android.requestNotificationsPermission();
    return granted ?? false;
  }

  /// Cancel everything currently queued.
  Future<void> cancelAll() => _plugin.cancelAll();

  /// Schedule the next 7 days of enabled prayers for [latitude]/[longitude].
  /// Existing scheduled notifications are cleared first.
  Future<void> reschedule({
    required double latitude,
    required double longitude,
    required CalculationMethod method,
    required MadhhabSchool madhhab,
  }) async {
    await cancelAll();
    final List<String> enabled =
        PrayerKey.all.where(isEnabled).toList(growable: false);
    if (enabled.isEmpty) return;

    final tz.Location local = tz.local;
    const PrayerTimesService svc = PrayerTimesService();
    final DateTime now = DateTime.now();

    int notifId = 0;
    for (int dayOffset = 0; dayOffset < 7; dayOffset++) {
      final DateTime day = DateTime.utc(
        now.year,
        now.month,
        now.day + dayOffset,
      );
      final DailyTimes t = svc.forDate(
        latitude: latitude,
        longitude: longitude,
        date: day,
        method: method,
        madhhab: madhhab,
      );
      final Map<String, DateTime> times = <String, DateTime>{
        PrayerKey.fajr: t.fajr,
        PrayerKey.sunrise: t.sunrise,
        PrayerKey.dhuhr: t.dhuhr,
        PrayerKey.asr: t.asr,
        PrayerKey.maghrib: t.maghrib,
        PrayerKey.isha: t.isha,
      };

      for (final String key in enabled) {
        final DateTime when = times[key]!.toLocal();
        if (when.isBefore(now)) continue;
        final tz.TZDateTime tzWhen = tz.TZDateTime.from(when, local);
        await _plugin.zonedSchedule(
          ++notifId,
          _titleFor(key),
          _bodyFor(key, when),
          tzWhen,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              _kChannelId,
              _kChannelName,
              channelDescription: _kChannelDesc,
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }
    }
  }

  /// Returns the IDs/labels of currently-pending notifications. Useful for
  /// debug surfaces; the Settings screen uses it to show "X scheduled".
  Future<int> pendingCount() async {
    final List<PendingNotificationRequest> pending =
        await _plugin.pendingNotificationRequests();
    return pending.length;
  }

  static String _titleFor(String key) => switch (key) {
        PrayerKey.fajr => 'Fajr',
        PrayerKey.sunrise => 'Sunrise',
        PrayerKey.dhuhr => 'Ẓuhr',
        PrayerKey.asr => 'ʿAṣr',
        PrayerKey.maghrib => 'Maghrib',
        PrayerKey.isha => 'ʿIshāʾ',
        _ => 'Prayer',
      };

  static String _bodyFor(String key, DateTime at) {
    final String hh = at.hour.toString().padLeft(2, '0');
    final String mm = at.minute.toString().padLeft(2, '0');
    return 'It is time for ${_titleFor(key)} · $hh:$mm';
  }
}
