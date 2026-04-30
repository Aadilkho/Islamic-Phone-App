import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/prayer_times/prayer_times_service.dart';

/// Persisted user preferences that influence prayer-time calculation.
/// Loaded once at startup; changes are written through immediately.
class PrayerSettingsController extends ChangeNotifier {
  PrayerSettingsController._internal({
    required SharedPreferences prefs,
    required MadhhabSchool madhhab,
    required CalculationMethod method,
  })  : _prefs = prefs,
        _madhhab = madhhab,
        _method = method;

  static const String _kMadhhab = 'prayer_madhhab';
  static const String _kMethod = 'prayer_method';

  static Future<PrayerSettingsController> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return PrayerSettingsController._internal(
      prefs: prefs,
      madhhab: _readEnum(
        prefs,
        _kMadhhab,
        MadhhabSchool.values,
        MadhhabSchool.shafi,
      ),
      method: _readEnum(
        prefs,
        _kMethod,
        CalculationMethod.values,
        CalculationMethod.muslimWorldLeague,
      ),
    );
  }

  final SharedPreferences _prefs;
  MadhhabSchool _madhhab;
  CalculationMethod _method;

  MadhhabSchool get madhhab => _madhhab;
  CalculationMethod get method => _method;

  Future<void> setMadhhab(MadhhabSchool v) async {
    if (v == _madhhab) return;
    _madhhab = v;
    await _prefs.setString(_kMadhhab, v.name);
    notifyListeners();
  }

  Future<void> setMethod(CalculationMethod v) async {
    if (v == _method) return;
    _method = v;
    await _prefs.setString(_kMethod, v.name);
    notifyListeners();
  }

  static T _readEnum<T extends Enum>(
    SharedPreferences prefs,
    String key,
    List<T> values,
    T fallback,
  ) {
    final String? name = prefs.getString(key);
    if (name == null) return fallback;
    for (final T v in values) {
      if (v.name == name) return v;
    }
    return fallback;
  }
}
