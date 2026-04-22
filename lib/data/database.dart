import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'schema.dart';

part 'database.g.dart';

/// Single on-device SQLite database. Tables are declared in `schema.dart`
/// and kept intentionally flat — no joins encoded here, reporting queries
/// live in DAOs.
///
/// The generated `_$SakinaDatabase` class is produced by `drift_dev` via
/// `dart run build_runner build` and is not committed (see .gitignore).
@DriftDatabase(
  tables: <Type>[Sessions, Bookmarks, Streaks, ReminderPrefs, CachedAyahs],
)
class SakinaDatabase extends _$SakinaDatabase {
  SakinaDatabase() : super(_openConnection());

  /// Testing-only constructor that accepts an explicit executor
  /// (e.g. an in-memory database).
  SakinaDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final Directory dir = await getApplicationDocumentsDirectory();
    final File file = File(p.join(dir.path, 'sakina.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
