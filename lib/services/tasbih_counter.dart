import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Running counters for the tasbih screen, persisted across app restarts.
///
/// - `total`: every tap ever, forever. Never resets.
/// - `today`: counts since midnight *local time*. Rolls over automatically
///   the first time the controller is touched on a new day.
///
/// Kept small — no per-dhikr history here. That belongs in the Sessions
/// table (Phase 3). These two numbers are enough to give the user a
/// sense of continuity between openings of the app.
class TasbihCounter extends ChangeNotifier {
  TasbihCounter._internal({
    required SharedPreferences prefs,
    required int total,
    required int today,
    required String todayDate,
  })  : _prefs = prefs,
        _total = total,
        _today = today,
        _todayDate = todayDate;

  static const String _kTotal = 'tasbih_total_count';
  static const String _kToday = 'tasbih_today_count';
  static const String _kTodayDate = 'tasbih_today_date';

  static Future<TasbihCounter> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int total = prefs.getInt(_kTotal) ?? 0;
    final String storedDate = prefs.getString(_kTodayDate) ?? '';
    final String todayIso = _isoDate(DateTime.now());
    int today = prefs.getInt(_kToday) ?? 0;
    if (storedDate != todayIso) {
      today = 0;
      await prefs.setInt(_kToday, 0);
      await prefs.setString(_kTodayDate, todayIso);
    }
    return TasbihCounter._internal(
      prefs: prefs,
      total: total,
      today: today,
      todayDate: todayIso,
    );
  }

  final SharedPreferences _prefs;
  int _total;
  int _today;
  String _todayDate;

  int get total => _total;
  int get today => _today;

  /// Record a single tap.
  Future<void> tap() async {
    _rollOverIfNewDay();
    _total += 1;
    _today += 1;
    await _prefs.setInt(_kTotal, _total);
    await _prefs.setInt(_kToday, _today);
    notifyListeners();
  }

  void _rollOverIfNewDay() {
    final String nowIso = _isoDate(DateTime.now());
    if (nowIso != _todayDate) {
      _today = 0;
      _todayDate = nowIso;
      _prefs.setString(_kTodayDate, nowIso);
      _prefs.setInt(_kToday, 0);
    }
  }

  static String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
