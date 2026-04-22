import 'package:flutter/material.dart';

/// Tiny state holder for the user's theme preference. Not a provider
/// package — ChangeNotifier is the smallest tool that fits.
///
/// Persisted to SharedPreferences in a later commit (Phase 4 polish).
class ThemeModeController extends ChangeNotifier {
  SakinaThemeMode _mode = SakinaThemeMode.system;

  SakinaThemeMode get mode => _mode;

  ThemeMode get materialMode => switch (_mode) {
        SakinaThemeMode.light => ThemeMode.light,
        SakinaThemeMode.dark => ThemeMode.dark,
        SakinaThemeMode.system => ThemeMode.system,
      };

  void set(SakinaThemeMode value) {
    if (value == _mode) return;
    _mode = value;
    notifyListeners();
  }
}

/// Sepia is a reader-local mode, not an app-wide theme mode — so it lives
/// in the Quran screen's own state rather than here. This enum is just
/// "what does MaterialApp think?"
enum SakinaThemeMode { light, dark, system }
