/// Pure-domain model for a tasbih counting session.
///
/// No Flutter, no SQLite — plumbing to the database lives in
/// `lib/data/sessions_dao.dart`. Keeping this class clean lets the logic
/// be unit-tested without a test DB.
class TasbihSession {
  TasbihSession({
    required this.id,
    required this.dhikr,
    required this.startedAt,
    this.endedAt,
    this.count = 0,
  });

  final String id;
  final String dhikr;       // e.g. 'Subḥān Allāh'
  final DateTime startedAt;
  DateTime? endedAt;
  int count;

  Duration get duration =>
      (endedAt ?? DateTime.now()).difference(startedAt);

  /// Per the brief's session-level system: Reflect 2min / Engage 10min /
  /// Dwell 20min / Immerse 30min+. The names are lifted from the brief
  /// verbatim; rename via this single enum when the spec changes.
  SessionLevel get level => SessionLevel.forDuration(duration);

  void incrementBy([int n = 1]) => count += n;
  void end(DateTime at) => endedAt = at;
}

enum SessionLevel {
  reflect(minMinutes: 2),
  engage(minMinutes: 10),
  dwell(minMinutes: 20),
  immerse(minMinutes: 30);

  const SessionLevel({required this.minMinutes});
  final int minMinutes;

  static SessionLevel forDuration(Duration d) {
    final int m = d.inMinutes;
    if (m >= immerse.minMinutes) return immerse;
    if (m >= dwell.minMinutes) return dwell;
    if (m >= engage.minMinutes) return engage;
    return reflect;
  }
}
