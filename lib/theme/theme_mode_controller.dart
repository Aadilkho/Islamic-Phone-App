import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// State holder for the user's theme preference, persisted to
/// SharedPreferences. Loaded once at app startup; changes are written
/// through immediately.
class ThemeModeController extends ChangeNotifier {
  ThemeModeController._({
    required SharedPreferences prefs,
    required SakinaThemeMode mode,
  })  : _prefs = prefs,
        _mode = mode;

  static const String _kKey = 'theme_mode';

  static Future<ThemeModeController> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_kKey);
    final SakinaThemeMode mode = SakinaThemeMode.values.firstWhere(
      (SakinaThemeMode m) => m.name == raw,
      orElse: () => SakinaThemeMode.system,
    );
    return ThemeModeController._(prefs: prefs, mode: mode);
  }

  final SharedPreferences _prefs;
  SakinaThemeMode _mode;

  SakinaThemeMode get mode => _mode;

  ThemeMode get materialMode => switch (_mode) {
        SakinaThemeMode.light => ThemeMode.light,
        SakinaThemeMode.dark => ThemeMode.dark,
        SakinaThemeMode.system => ThemeMode.system,
      };

  /// True iff the user's effective mode is dark (taking system into
  /// account when the mode is `system`).
  bool effectiveIsDark(Brightness platformBrightness) {
    return switch (_mode) {
      SakinaThemeMode.light => false,
      SakinaThemeMode.dark => true,
      SakinaThemeMode.system => platformBrightness == Brightness.dark,
    };
  }

  Future<void> set(SakinaThemeMode value) async {
    if (value == _mode) return;
    _mode = value;
    await _prefs.setString(_kKey, value.name);
    notifyListeners();
  }

  /// Flip between light and dark, predictably. If the user is on
  /// `system`, we read the current platform brightness and pick the
  /// opposite — so the toggle always *visibly* changes the theme.
  Future<void> toggle(Brightness platformBrightness) async {
    final bool currentlyDark = effectiveIsDark(platformBrightness);
    await set(currentlyDark ? SakinaThemeMode.light : SakinaThemeMode.dark);
  }
}

/// Sepia is a reader-local mode, not an app-wide theme mode — so it lives
/// in the Quran screen's own state rather than here. This enum is just
/// "what does MaterialApp think?"
enum SakinaThemeMode { light, dark, system }
