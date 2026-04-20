/// Single source of truth for the brand name and tagline.
///
/// `Sakīna` is a placeholder from the Claude Design bundle
/// (`/design-system/project/README.md`). When a final name is chosen,
/// update this file and the wordmark SVG at
/// `assets/brand/wordmark.svg`. No other code should reference the name
/// directly.
abstract final class Branding {
  static const String appName = 'Sakīna';
  static const String arabicMark = 'سَكِينَة';
  static const String tagline = 'a settling of the heart';

  /// Greeting shown on Home. Intentionally not personalised — the app has
  /// no account, no name on file, and the brief forbids "Welcome back,
  /// Ahmed!"-style copy.
  static const String greeting = 'As-salāmu ʿalaykum';
}
