/// All UI strings in one place, ready for extraction to flutter's
/// intl / arb pipeline. Until the app ships in a second locale, these
/// are referenced directly — no `AppLocalizations.of(context)` ceremony
/// for ~40 strings.
///
/// **Brief non-negotiables encoded in the copy:**
/// - no emoji
/// - no exclamation marks (one per screen at most, per README, only
///   if it earns its place)
/// - no "streak," "level up," "unlock," "achievement," "XP"
/// - no "Welcome back, <name>!" — we don't know, don't ask, don't greet
///   by name
/// - sentence case only, never ALL CAPS
///
/// When adding a new string, run it past those rules first.
abstract final class AppStrings {
  // ─── Greetings / headers ────────────────────────────────────────
  static const String homeGreeting = 'As-salāmu ʿalaykum';

  // ─── Tab labels ─────────────────────────────────────────────────
  static const String tabHome = 'Home';
  static const String tabQiblah = 'Qiblah';
  static const String tabTasbih = 'Tasbih';
  static const String tabQuran = 'Quran';
  static const String tabHabits = 'Habits';

  // ─── Prayer card ────────────────────────────────────────────────
  static const String now = 'now';
  static String inMinutes(int m) => m == 1 ? 'in 1 minute' : 'in $m minutes';

  // ─── Dua card ───────────────────────────────────────────────────
  static const String duaOfTheDay = 'duʿāʾ of the day';

  // ─── Tasbih ─────────────────────────────────────────────────────
  static const String tapToCount = 'tap to count';
  static const String holdToReset = 'Hold to reset';
  static String ofTarget(int count, int target) => '$count of $target';

  // ─── Qiblah ─────────────────────────────────────────────────────
  static const String qiblahTitle = 'Qiblah';
  static String distanceToMecca(int km) =>
      'Mecca · ${_formatThousands(km)} km';

  // ─── Quran ──────────────────────────────────────────────────────
  static const String showTranslation = 'Show translation';
  static const String hideTranslation = 'Hide translation';
  static const String modeCream = 'Cream';
  static const String modeParchment = 'Parchment';
  static String ayahNumber(int n) => 'āyah $n';
  static const String lastRead = 'last read';

  // ─── Habits ─────────────────────────────────────────────────────
  static const String thisMonth = 'this month';
  static const String metricTasbih = 'tasbīḥ';
  static const String metricMosque = 'mosque';
  static const String metricQuran = 'Quran';
  static const String unitCounts = 'counts';
  static const String unitVisits = 'visits';
  static const String unitPages = 'pages';
  static const String remindersHeader = 'reminders';
  static const String fajrOnTime = 'fajr on time · 8 weeks';

  // ─── Nearby mosques ─────────────────────────────────────────────
  static const String nearbyMosquesTitle = 'Nearby mosques';
  static const String nearbyMosquesSubtitle = 'find a masjid near you';
  static const String mosqueSearching = 'Looking for mosques nearby…';
  static const String mosqueEmpty = 'No mosques found within this radius.';
  static const String mosqueError = 'Could not load mosques. Check your connection.';
  static const String mosqueRetry = 'Try again';
  static const String mosqueLogVisit = 'Log visit';
  static const String mosqueVisitLogged = 'Visit logged';
  static String mosqueDistanceKm(double km) =>
      km < 1 ? '${(km * 1000).round()} m' : '${km.toStringAsFixed(1)} km';

  // ─── Splash ─────────────────────────────────────────────────────
  static const String tapToBegin = 'tap to begin';

  // ─── Reminders (prayer-anchored) ───────────────────────────────
  //
  // Phrased as the brief requires — "after Fajr", not "05:30". The
  // absolute-time form is the exception for the azan itself, because
  // azan time is the anchor, not derived from it.
  static String afterPrayer(String prayer) => 'after $prayer';

  static String _formatThousands(int n) {
    final String s = n.toString();
    final StringBuffer out = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) out.write(',');
      out.write(s[i]);
    }
    return out.toString();
  }
}
