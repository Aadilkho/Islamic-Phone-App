import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:shared_preferences/shared_preferences.dart';

/// One surah from the bundled `index.json`. Lightweight — no verses.
class Surah {
  const Surah({
    required this.id,
    required this.name,
    required this.transliteration,
    required this.translation,
    required this.type,
    required this.totalVerses,
  });

  factory Surah.fromJson(Map<String, dynamic> j) => Surah(
        id: j['id'] as int,
        name: j['name'] as String,
        transliteration: j['transliteration'] as String,
        translation: j['translation'] as String,
        type: j['type'] as String,
        totalVerses: j['total_verses'] as int,
      );

  final int id;
  final String name; // Arabic
  final String transliteration;
  final String translation; // English meaning
  final String type; // meccan | medinan
  final int totalVerses;
}

/// One ayah with Arabic text + English translation.
class Ayah {
  const Ayah({
    required this.id,
    required this.text,
    required this.translation,
  });

  factory Ayah.fromJson(Map<String, dynamic> j) => Ayah(
        id: j['id'] as int,
        text: j['text'] as String,
        translation: j['translation'] as String,
      );

  final int id;
  final String text;
  final String translation;
}

/// A single surah with its full verses, decoded from the bundled
/// `quran.json`. Surahs are cached after first load.
class FullSurah {
  const FullSurah({
    required this.id,
    required this.name,
    required this.transliteration,
    required this.translation,
    required this.type,
    required this.verses,
  });

  factory FullSurah.fromJson(Map<String, dynamic> j) {
    final List<dynamic> rawVerses = j['verses'] as List<dynamic>;
    return FullSurah(
      id: j['id'] as int,
      name: j['name'] as String,
      transliteration: j['transliteration'] as String,
      translation: j['translation'] as String,
      type: j['type'] as String,
      verses: rawVerses
          .map((v) => Ayah.fromJson(v as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  final int id;
  final String name;
  final String transliteration;
  final String translation;
  final String type;
  final List<Ayah> verses;
}

/// Where the user left off, plus their bookmark list.
class QuranBookmark {
  const QuranBookmark({required this.surahId, required this.ayahId});

  final int surahId;
  final int ayahId;

  String get encoded => '$surahId:$ayahId';

  static QuranBookmark? tryDecode(String s) {
    final List<String> parts = s.split(':');
    if (parts.length != 2) return null;
    final int? a = int.tryParse(parts[0]);
    final int? b = int.tryParse(parts[1]);
    if (a == null || b == null) return null;
    return QuranBookmark(surahId: a, ayahId: b);
  }
}

/// Reads the bundled Quran (Arabic + English). Index loads instantly;
/// the full corpus loads lazily on first surah open and stays in memory
/// for the rest of the session.
class QuranRepository extends ChangeNotifier {
  QuranRepository._(this._prefs);

  static const String _kLastSurah = 'quran_last_surah';
  static const String _kLastAyah = 'quran_last_ayah';
  static const String _kBookmarks = 'quran_bookmarks';
  static const String _kReadLifetime = 'quran.read_lifetime';

  static String _kReadCountForDay(DateTime d) =>
      'quran.read_today_count.${_iso(d)}';
  static String _kGoalMetForDay(DateTime d) =>
      'quran.day_goal_met.${_iso(d)}';

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static const String _indexAsset = 'assets/quran/index.json';
  static const String _quranAsset = 'assets/quran/quran.json';

  static Future<QuranRepository> load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return QuranRepository._(prefs);
  }

  final SharedPreferences _prefs;

  List<Surah>? _surahs;
  Map<int, FullSurah>? _byId;

  /// Returns the 114-surah index. Cheap and idempotent.
  Future<List<Surah>> surahs() async {
    if (_surahs != null) return _surahs!;
    final String raw = await rootBundle.loadString(_indexAsset);
    final List<dynamic> arr = json.decode(raw) as List<dynamic>;
    _surahs = arr
        .map((dynamic m) => Surah.fromJson(m as Map<String, dynamic>))
        .toList(growable: false);
    return _surahs!;
  }

  /// Loads the full corpus from `quran.json` once and indexes it.
  Future<FullSurah> surah(int id) async {
    if (_byId == null) {
      final String raw = await rootBundle.loadString(_quranAsset);
      final List<dynamic> arr = json.decode(raw) as List<dynamic>;
      _byId = <int, FullSurah>{
        for (final dynamic m in arr)
          (m as Map<String, dynamic>)['id'] as int:
              FullSurah.fromJson(m),
      };
    }
    final FullSurah? s = _byId![id];
    if (s == null) {
      throw StateError('No surah with id $id');
    }
    return s;
  }

  // ── Last-read pointer ────────────────────────────────────────────

  QuranBookmark? get lastRead {
    final int? sid = _prefs.getInt(_kLastSurah);
    final int? aid = _prefs.getInt(_kLastAyah);
    if (sid == null || aid == null) return null;
    return QuranBookmark(surahId: sid, ayahId: aid);
  }

  Future<void> setLastRead(int surahId, int ayahId) async {
    await _prefs.setInt(_kLastSurah, surahId);
    await _prefs.setInt(_kLastAyah, ayahId);
    notifyListeners();
  }

  // ── Daily reading session ────────────────────────────────────────

  /// Number of ayahs the user has advanced through today (via
  /// `advanceForToday` on the focused reading screen).
  int readCountToday() {
    return _prefs.getInt(_kReadCountForDay(DateTime.now())) ?? 0;
  }

  /// Was the daily goal hit on [date]? Used by the streak engine.
  bool goalMetOn(DateTime date) =>
      _prefs.getBool(_kGoalMetForDay(date)) ?? false;

  /// Lifetime ayah-advance count.
  int readLifetime() => _prefs.getInt(_kReadLifetime) ?? 0;

  /// Where today's session is currently sitting. Defaults to the
  /// last-read pointer; falls back to (1, 1) if the user has never
  /// opened the reader before.
  ({int surahId, int ayahId}) currentSessionAyah() {
    final QuranBookmark? lr = lastRead;
    if (lr == null) return (surahId: 1, ayahId: 1);
    return (surahId: lr.surahId, ayahId: lr.ayahId);
  }

  /// Advance the pointer to the next ayah (wrapping across surahs and
  /// the end of the Quran), increment today's + lifetime counts, and
  /// flip `day_goal_met.<today>` if the goal has just been met.
  ///
  /// Requires the surah index to already be loaded so we know each
  /// surah's `totalVerses`.
  Future<void> advanceForToday(int dailyGoal) async {
    final List<Surah> idx = await surahs();
    final ({int surahId, int ayahId}) at = currentSessionAyah();
    final Surah currentSurah =
        idx.firstWhere((Surah s) => s.id == at.surahId, orElse: () => idx.first);

    int nextSurah;
    int nextAyah;
    if (at.ayahId < currentSurah.totalVerses) {
      nextSurah = at.surahId;
      nextAyah = at.ayahId + 1;
    } else if (at.surahId < idx.last.id) {
      nextSurah = at.surahId + 1;
      nextAyah = 1;
    } else {
      // Wrap from 114:6 back to 1:1.
      nextSurah = 1;
      nextAyah = 1;
    }

    await _prefs.setInt(_kLastSurah, nextSurah);
    await _prefs.setInt(_kLastAyah, nextAyah);

    final DateTime today = DateTime.now();
    final String dayK = _kReadCountForDay(today);
    final int prev = _prefs.getInt(dayK) ?? 0;
    final int next = prev + 1;
    await _prefs.setInt(dayK, next);
    await _prefs.setInt(_kReadLifetime, readLifetime() + 1);

    final String goalK = _kGoalMetForDay(today);
    final bool wasMet = _prefs.getBool(goalK) ?? false;
    if (!wasMet && next >= dailyGoal) {
      await _prefs.setBool(goalK, true);
    }

    notifyListeners();
  }

  /// Restart today's session (resets count + clears the goal-met flag
  /// for today). Keeps the last-read pointer where it is.
  Future<void> resetSession() async {
    final DateTime today = DateTime.now();
    await _prefs.remove(_kReadCountForDay(today));
    await _prefs.remove(_kGoalMetForDay(today));
    notifyListeners();
  }

  // ── Bookmarks ────────────────────────────────────────────────────

  List<QuranBookmark> get bookmarks {
    final List<String> raw = _prefs.getStringList(_kBookmarks) ?? <String>[];
    return raw
        .map(QuranBookmark.tryDecode)
        .whereType<QuranBookmark>()
        .toList(growable: false);
  }

  bool isBookmarked(int surahId, int ayahId) {
    final List<String> raw = _prefs.getStringList(_kBookmarks) ?? <String>[];
    return raw.contains('$surahId:$ayahId');
  }

  Future<void> toggleBookmark(int surahId, int ayahId) async {
    final List<String> raw =
        List<String>.from(_prefs.getStringList(_kBookmarks) ?? <String>[]);
    final String key = '$surahId:$ayahId';
    if (raw.contains(key)) {
      raw.remove(key);
    } else {
      raw.add(key);
    }
    await _prefs.setStringList(_kBookmarks, raw);
    notifyListeners();
  }
}

/// Public-domain attribution for the bundled corpus. Surfaced in the
/// Quran header subtitle.
@immutable
class QuranSource {
  const QuranSource._();
  static const String arabicLicense = 'Tanzil — Public Domain';
  static const String englishTranslation = 'Saheeh International';
}
