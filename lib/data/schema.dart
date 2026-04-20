import 'package:drift/drift.dart';

/// Drift table definitions. Generating the `.g.dart` file requires
/// `dart run build_runner build` — we don't commit the generated file
/// (see .gitignore). The user runs the generator after `flutter pub get`.
///
/// Keep this file *intentionally flat*: no joins encoded here, no
/// computed columns. Reporting queries live in the DAOs. The design
/// voice rule applies to the database too — quiet, literate, no
/// gamification words. "streak" is a column name because it is the
/// honest shape of the data; no "xp", no "points", no "levelsEarned".

// ── User sessions ────────────────────────────────────────────────
class Sessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get kind => text()();              // 'tasbih' | 'quran' | 'mosque'
  TextColumn get dhikrOrSurah => text().nullable()();
  DateTimeColumn get startedAt => dateTime()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  IntColumn get count => integer().withDefault(const Constant(0))();
  IntColumn get startAyah => integer().nullable()();
  IntColumn get endAyah => integer().nullable()();
  IntColumn get pagesRead => integer().withDefault(const Constant(0))();
  IntColumn get hasanat => integer().withDefault(const Constant(0))();
}

// ── Bookmarks ────────────────────────────────────────────────────
class Bookmarks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get addedAt => dateTime()();
}

// ── Streaks (single-row table — current + longest) ───────────────
class Streaks extends Table {
  IntColumn get id => integer().autoIncrement()();   // always 1
  IntColumn get current => integer().withDefault(const Constant(0))();
  IntColumn get longest => integer().withDefault(const Constant(0))();
  DateTimeColumn get lastActiveDate => dateTime().nullable()();
  BoolColumn get weeklyRegainUsed =>
      boolean().withDefault(const Constant(false))();
  DateTimeColumn get weeklyRegainResetAt => dateTime().nullable()();
  BoolColumn get pauseActive =>
      boolean().withDefault(const Constant(false))();
  IntColumn get pausedDays => integer().withDefault(const Constant(0))();
}

// ── Reminder prefs ───────────────────────────────────────────────
class ReminderPrefs extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get key => text()();                // 'fajr_azan', 'evening_dhikr'
  BoolColumn get enabled => boolean().withDefault(const Constant(true))();
  TextColumn get anchor => text()();             // 'absolute' | 'after_fajr' | ...
  TextColumn get absoluteTime => text().nullable()(); // 'HH:MM' when anchor=absolute
}

// ── Quran cache ──────────────────────────────────────────────────
class CachedAyahs extends Table {
  IntColumn get surah => integer()();
  IntColumn get ayah => integer()();
  TextColumn get arabic => text()();
  TextColumn get translation => text().nullable()();
  IntColumn get hasanat => integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => <Column<Object>>{surah, ayah};
}

/// Aggregates all tables so the drift code generator emits a single
/// database class. Register in a later commit via:
///
///     @DriftDatabase(tables: [Sessions, Bookmarks, Streaks,
///                             ReminderPrefs, CachedAyahs])
///     class SakinaDatabase extends _$SakinaDatabase { ... }
const List<Type> allTables = <Type>[
  Sessions,
  Bookmarks,
  Streaks,
  ReminderPrefs,
  CachedAyahs,
];
