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

  // The five salah times used for Quran reminders and prayer check-ins.
  // Excludes Sunrise (not a salah).
  static const List<String> salah = <String>[
    fajr,
    dhuhr,
    asr,
    maghrib,
    isha,
  ];
}

/// Notification scheduler for prayer times, daily Quran reading reminders,
/// and post-prayer check-in prompts.
///
/// ID ranges (no overlap):
///   Prayer alerts      1   – 42   (7 days × 6 prayers)
///   Quran reminders    1000 – 1034 (7 days × 5 prayer-anchored slots)
///   Prayer check-ins   2000 – 2034 (7 days × 5 salah)
class NotificationService extends ChangeNotifier {
  NotificationService._({
    required FlutterLocalNotificationsPlugin plugin,
    required SharedPreferences prefs,
  })  : _plugin = plugin,
        _prefs = prefs;

  // ── Channel IDs ────────────────────────────────────────────────────────────
  static const String _kPrayerChannelId = 'prayer_times';
  static const String _kPrayerChannelName = 'Prayer times';
  static const String _kPrayerChannelDesc = 'Daily prayer-time reminders';

  static const String _kQuranChannelId = 'quran_reading';
  static const String _kQuranChannelName = 'Daily Quran reading';
  static const String _kQuranChannelDesc = 'Reminders to read your daily āyāt';

  static const String _kConfirmChannelId = 'prayer_confirm';
  static const String _kConfirmChannelName = 'Prayer check-in';
  static const String _kConfirmChannelDesc =
      'Gentle reminder to mark your prayer complete';

  // ── SharedPreferences key prefixes ─────────────────────────────────────────
  static const String _kPrefix = 'notif.';
  static const String _kQuranReminderKey = 'quran_reminders';
  static const String _kPrayerConfirmKey = 'prayer_confirm';

  // ── Notification ID bases ──────────────────────────────────────────────────
  static const int _kPrayerBase = 1;
  static const int _kQuranBase = 1000;
  static const int _kConfirmBase = 2000;

  // ── Reminder offsets ───────────────────────────────────────────────────────
  static const Duration _kQuranOffset = Duration(minutes: 30);
  static const Duration _kConfirmOffset = Duration(minutes: 15);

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
        _kPrayerChannelId,
        _kPrayerChannelName,
        description: _kPrayerChannelDesc,
        importance: Importance.high,
        playSound: true,
      ),
    );

    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _kQuranChannelId,
        _kQuranChannelName,
        description: _kQuranChannelDesc,
        importance: Importance.defaultImportance,
        playSound: false,
      ),
    );

    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _kConfirmChannelId,
        _kConfirmChannelName,
        description: _kConfirmChannelDesc,
        importance: Importance.defaultImportance,
        playSound: false,
      ),
    );

    return NotificationService._(plugin: plugin, prefs: prefs);
  }

  final FlutterLocalNotificationsPlugin _plugin;
  final SharedPreferences _prefs;

  // ── Prayer alert toggles ───────────────────────────────────────────────────

  bool isEnabled(String prayerKey) =>
      _prefs.getBool('$_kPrefix$prayerKey') ?? false;

  Future<void> setEnabled(String prayerKey, bool enabled) async {
    await _prefs.setBool('$_kPrefix$prayerKey', enabled);
    notifyListeners();
  }

  // ── Quran reminder toggle ──────────────────────────────────────────────────

  bool isQuranReminderEnabled() =>
      _prefs.getBool('$_kPrefix$_kQuranReminderKey') ?? false;

  Future<void> setQuranReminderEnabled(bool enabled) async {
    await _prefs.setBool('$_kPrefix$_kQuranReminderKey', enabled);
    notifyListeners();
  }

  // ── Prayer check-in toggle ─────────────────────────────────────────────────

  bool isPrayerConfirmEnabled() =>
      _prefs.getBool('$_kPrefix$_kPrayerConfirmKey') ?? false;

  Future<void> setPrayerConfirmEnabled(bool enabled) async {
    await _prefs.setBool('$_kPrefix$_kPrayerConfirmKey', enabled);
    notifyListeners();
  }

  /// Asks the OS for permission to post notifications. Idempotent.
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

  /// Cancel only today's Quran reading reminder notifications (IDs 1000–1004).
  /// Safe to call mid-day — does not affect prayer alerts or check-ins.
  Future<void> cancelTodayQuranReminders() async {
    for (int slot = 0; slot < PrayerKey.salah.length; slot++) {
      await _plugin.cancel(_kQuranBase + slot);
    }
  }

  /// Schedule the next 7 days of notifications:
  ///   • Prayer time alerts (for each enabled prayer)
  ///   • Quran reading reminders (30 min after each salah, if enabled)
  ///   • Prayer check-in prompts (15 min after each salah, if enabled)
  ///
  /// [quranGoalMetToday]: pass `true` to skip today's Quran reminders when
  /// the daily reading goal has already been completed.
  Future<void> reschedule({
    required double latitude,
    required double longitude,
    required CalculationMethod method,
    required MadhhabSchool madhhab,
    bool quranGoalMetToday = false,
  }) async {
    await cancelAll();

    final tz.Location local = tz.local;
    const PrayerTimesService svc = PrayerTimesService();
    final DateTime now = DateTime.now();

    final List<String> enabledPrayers =
        PrayerKey.all.where(isEnabled).toList(growable: false);
    final bool quranOn = isQuranReminderEnabled();
    final bool confirmOn = isPrayerConfirmEnabled();

    if (enabledPrayers.isEmpty && !quranOn && !confirmOn) return;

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

      final Map<String, DateTime> allTimes = <String, DateTime>{
        PrayerKey.fajr: t.fajr,
        PrayerKey.sunrise: t.sunrise,
        PrayerKey.dhuhr: t.dhuhr,
        PrayerKey.asr: t.asr,
        PrayerKey.maghrib: t.maghrib,
        PrayerKey.isha: t.isha,
      };

      // ── Prayer alert notifications ──────────────────────────────────────
      for (int i = 0; i < PrayerKey.all.length; i++) {
        final String key = PrayerKey.all[i];
        if (!enabledPrayers.contains(key)) continue;
        final DateTime when = allTimes[key]!.toLocal();
        if (when.isBefore(now)) continue;
        final tz.TZDateTime tzWhen = tz.TZDateTime.from(when, local);
        await _plugin.zonedSchedule(
          _kPrayerBase + dayOffset * PrayerKey.all.length + i,
          _prayerTitle(key),
          _prayerBody(key, when),
          tzWhen,
          NotificationDetails(
            android: AndroidNotificationDetails(
              _kPrayerChannelId,
              _kPrayerChannelName,
              channelDescription: _kPrayerChannelDesc,
              importance: Importance.high,
              priority: Priority.high,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }

      // ── Quran reading reminders (30 min after each salah) ───────────────
      if (quranOn) {
        final bool skipToday = dayOffset == 0 && quranGoalMetToday;
        if (!skipToday) {
          for (int i = 0; i < PrayerKey.salah.length; i++) {
            final String key = PrayerKey.salah[i];
            final DateTime base = allTimes[key]!.toLocal();
            final DateTime when = base.add(_kQuranOffset);
            if (when.isBefore(now)) continue;
            final tz.TZDateTime tzWhen = tz.TZDateTime.from(when, local);
            await _plugin.zonedSchedule(
              _kQuranBase + dayOffset * PrayerKey.salah.length + i,
              'Daily reading',
              _quranBody(i),
              tzWhen,
              NotificationDetails(
                android: AndroidNotificationDetails(
                  _kQuranChannelId,
                  _kQuranChannelName,
                  channelDescription: _kQuranChannelDesc,
                  importance: Importance.defaultImportance,
                  priority: Priority.defaultPriority,
                ),
              ),
              androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
              uiLocalNotificationDateInterpretation:
                  UILocalNotificationDateInterpretation.absoluteTime,
            );
          }
        }
      }

      // ── Prayer check-in prompts (15 min after each salah) ───────────────
      if (confirmOn) {
        for (int i = 0; i < PrayerKey.salah.length; i++) {
          final String key = PrayerKey.salah[i];
          final DateTime base = allTimes[key]!.toLocal();
          final DateTime when = base.add(_kConfirmOffset);
          if (when.isBefore(now)) continue;
          final tz.TZDateTime tzWhen = tz.TZDateTime.from(when, local);
          await _plugin.zonedSchedule(
            _kConfirmBase + dayOffset * PrayerKey.salah.length + i,
            _prayerTitle(key),
            'Have you prayed ${_prayerTitle(key)}?',
            tzWhen,
            NotificationDetails(
              android: AndroidNotificationDetails(
                _kConfirmChannelId,
                _kConfirmChannelName,
                channelDescription: _kConfirmChannelDesc,
                importance: Importance.defaultImportance,
                priority: Priority.defaultPriority,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
          );
        }
      }
    }
  }

  /// Returns the count of currently-pending notifications. Shown in Settings.
  Future<int> pendingCount() async {
    final List<PendingNotificationRequest> pending =
        await _plugin.pendingNotificationRequests();
    return pending.length;
  }

  // ── Copy helpers ───────────────────────────────────────────────────────────

  static String _prayerTitle(String key) => switch (key) {
        PrayerKey.fajr => 'Fajr',
        PrayerKey.sunrise => 'Sunrise',
        PrayerKey.dhuhr => 'Ẓuhr',
        PrayerKey.asr => 'ʿAṣr',
        PrayerKey.maghrib => 'Maghrib',
        PrayerKey.isha => 'ʿIshāʾ',
        _ => 'Prayer',
      };

  static String _prayerBody(String key, DateTime at) {
    final String hh = at.hour.toString().padLeft(2, '0');
    final String mm = at.minute.toString().padLeft(2, '0');
    return 'It is time for ${_prayerTitle(key)} · $hh:$mm';
  }

  /// Per-slot body copy, anchored to the salah that precedes the reminder.
  static String _quranBody(int slotIndex) => switch (slotIndex) {
        0 => 'A good morning to read a few āyāt.',
        1 => 'Take a moment to continue your Qurʾān reading.',
        2 => 'Your daily āyāt are still waiting.',
        3 => 'A good time to read Qurʾān this evening.',
        4 => 'Read a few āyāt before you rest.',
        _ => 'Take a few moments to read your āyāt today.',
      };
}
