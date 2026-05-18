import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Optional self-identification used to decide whether to show the
/// mosque-visit metric. Stored locally; never sent off device.
enum UserSex { male, female, preferNotToSay }

/// Persisted answers from the first-launch flow.
///
/// Kept tiny on purpose — anything richer (notifications, themes,
/// calculation method) lives in its own controller. This holds only
/// the data-shape choices the rest of the app needs to gate features.
class OnboardingState extends ChangeNotifier {
  OnboardingState._({
    required SharedPreferences prefs,
    required bool completed,
    required int dailyAyatGoal,
    required UserSex userSex,
    required ({double lat, double lng})? homeMosque,
    required double mosqueRadiusMeters,
    required bool mosqueAutoDetect,
  })  : _prefs = prefs,
        _completed = completed,
        _dailyAyatGoal = dailyAyatGoal,
        _userSex = userSex,
        _homeMosque = homeMosque,
        _mosqueRadiusMeters = mosqueRadiusMeters,
        _mosqueAutoDetect = mosqueAutoDetect;

  static const String _kCompleted = 'onboarding.completed';
  static const String _kDailyAyatGoal = 'onboarding.daily_ayat_goal';
  static const String _kUserSex = 'onboarding.user_sex';
  static const String _kMosqueLat = 'mosque.home_lat';
  static const String _kMosqueLng = 'mosque.home_lng';
  static const String _kMosqueRadius = 'mosque.radius_m';
  static const String _kMosqueAutoDetect = 'mosque.auto_detect';

  static const int defaultDailyAyatGoal = 10;
  static const double defaultMosqueRadiusMeters = 80;

  static Future<OnboardingState> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? sexRaw = prefs.getString(_kUserSex);
    final UserSex sex = UserSex.values.firstWhere(
      (UserSex v) => v.name == sexRaw,
      orElse: () => UserSex.preferNotToSay,
    );
    final double? lat = prefs.getDouble(_kMosqueLat);
    final double? lng = prefs.getDouble(_kMosqueLng);
    return OnboardingState._(
      prefs: prefs,
      completed: prefs.getBool(_kCompleted) ?? false,
      dailyAyatGoal: prefs.getInt(_kDailyAyatGoal) ?? defaultDailyAyatGoal,
      userSex: sex,
      homeMosque: (lat != null && lng != null)
          ? (lat: lat, lng: lng)
          : null,
      mosqueRadiusMeters:
          prefs.getDouble(_kMosqueRadius) ?? defaultMosqueRadiusMeters,
      mosqueAutoDetect: prefs.getBool(_kMosqueAutoDetect) ?? true,
    );
  }

  final SharedPreferences _prefs;
  bool _completed;
  int _dailyAyatGoal;
  UserSex _userSex;
  ({double lat, double lng})? _homeMosque;
  double _mosqueRadiusMeters;
  bool _mosqueAutoDetect;

  bool get completed => _completed;
  int get dailyAyatGoal => _dailyAyatGoal;
  UserSex get userSex => _userSex;
  ({double lat, double lng})? get homeMosque => _homeMosque;
  double get mosqueRadiusMeters => _mosqueRadiusMeters;
  bool get mosqueAutoDetectEnabled => _mosqueAutoDetect;

  /// True iff the mosque metric should be visible / auto-tracked.
  /// Currently keyed on `userSex == male` per the user's spec.
  bool get mosqueTrackingEnabled => _userSex == UserSex.male;

  Future<void> setDailyAyatGoal(int v) async {
    final int clamped = v.clamp(1, 50);
    if (clamped == _dailyAyatGoal) return;
    _dailyAyatGoal = clamped;
    await _prefs.setInt(_kDailyAyatGoal, clamped);
    notifyListeners();
  }

  Future<void> setUserSex(UserSex v) async {
    if (v == _userSex) return;
    _userSex = v;
    await _prefs.setString(_kUserSex, v.name);
    notifyListeners();
  }

  Future<void> setHomeMosque(double? lat, double? lng) async {
    if (lat == null || lng == null) {
      _homeMosque = null;
      await _prefs.remove(_kMosqueLat);
      await _prefs.remove(_kMosqueLng);
    } else {
      _homeMosque = (lat: lat, lng: lng);
      await _prefs.setDouble(_kMosqueLat, lat);
      await _prefs.setDouble(_kMosqueLng, lng);
    }
    notifyListeners();
  }

  Future<void> setMosqueAutoDetect(bool v) async {
    if (v == _mosqueAutoDetect) return;
    _mosqueAutoDetect = v;
    await _prefs.setBool(_kMosqueAutoDetect, v);
    notifyListeners();
  }

  Future<void> setMosqueRadiusMeters(double v) async {
    final double clamped = v.clamp(40, 250);
    if (clamped == _mosqueRadiusMeters) return;
    _mosqueRadiusMeters = clamped;
    await _prefs.setDouble(_kMosqueRadius, clamped);
    notifyListeners();
  }

  Future<void> markCompleted() async {
    if (_completed) return;
    _completed = true;
    await _prefs.setBool(_kCompleted, true);
    notifyListeners();
  }

  /// For the "reset onboarding" button we may add later.
  Future<void> reset() async {
    _completed = false;
    await _prefs.setBool(_kCompleted, false);
    notifyListeners();
  }
}
