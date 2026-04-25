import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../core/app_routes.dart';
import '../core/branding.dart';
import '../core/strings_en.dart';
import '../features/prayer_times/prayer_times_service.dart';
import '../services/habits_repository.dart';
import '../services/location_service.dart';
import '../services/prayer_settings_controller.dart';
import '../services/sakina_services.dart';
import '../theme/sakina_tokens.dart';
import '../theme/tokens.dart';
import '../widgets/motifs/star_grid_motif.dart';

/// Home — next salah + duʿāʾ of the day + tasbih quick-access + last-read
/// Quran bookmark.
///
/// Phase 2 wires `_PrayerCard` to the real `PrayerTimesService` using the
/// user's location and persisted madhhab/method preferences. The other
/// cards (duʿāʾ, tasbih, bookmark) are still static and will light up in
/// later phases.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const PrayerTimesService _prayerSvc = PrayerTimesService();

  UserLocation? _location;
  String? _locationError;
  DateTime _now = DateTime.now();
  Timer? _minuteTicker;

  @override
  void initState() {
    super.initState();
    _startMinuteTicker();
    // Settings changes (madhhab / method) should recompute prayer times.
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadLocation());
  }

  @override
  void dispose() {
    _minuteTicker?.cancel();
    super.dispose();
  }

  void _startMinuteTicker() {
    _minuteTicker = Timer.periodic(const Duration(seconds: 30), (_) {
      if (!mounted) return;
      setState(() => _now = DateTime.now());
    });
  }

  Future<void> _loadLocation() async {
    final LocationService svc = SakinaServices.of(context).location;
    // Show the cached fix instantly if we have one.
    final UserLocation? cached = await svc.cached();
    if (!mounted) return;
    if (cached != null) {
      setState(() {
        _location = cached;
        _locationError = null;
      });
    }
    // Then try to refresh in the background.
    try {
      final UserLocation fresh = await svc.refresh();
      if (!mounted) return;
      setState(() {
        _location = fresh;
        _locationError = null;
      });
    } on LocationUnavailable catch (e) {
      if (!mounted) return;
      setState(() => _locationError = e.reason);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SakinaServices services = SakinaServices.of(context);
    final PrayerSettingsController settings = services.prayerSettings;

    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[settings, services.habits]),
      builder: (BuildContext context, _) {
        return SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _Header(now: _now, onTapSettings: _openSettings),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    RawTokens.sp5,
                    0,
                    RawTokens.sp5,
                    RawTokens.sp16,
                  ),
                  children: <Widget>[
                    _PrayerCard(
                      location: _location,
                      locationError: _location == null ? _locationError : null,
                      settings: settings,
                      service: _prayerSvc,
                      now: _now,
                      onRetryLocation: _loadLocation,
                    ),
                    const SizedBox(height: RawTokens.sp3 + 2),
                    const _DuaCard(),
                    const SizedBox(height: RawTokens.sp3 + 2),
                    _TasbihQuick(
                      onTap: () => context.go(AppRoutes.tasbih),
                      todayCount: SakinaServices.of(context)
                          .habits
                          .countFor(HabitKind.tasbih, _now),
                    ),
                    const SizedBox(height: RawTokens.sp3 + 2),
                    const _BookmarkCard(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _openSettings() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      isScrollControlled: true,
      builder: (BuildContext context) => const PrayerSettingsSheet(),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.now, required this.onTapSettings});

  final DateTime now;
  final VoidCallback onTapSettings;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final String dateLine = DateFormat('EEEE, d MMMM').format(now);
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        RawTokens.sp5,
        RawTokens.sp4 + 2,
        RawTokens.sp5,
        RawTokens.sp3 - 2,
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  Branding.greeting,
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: RawTokens.fs12,
                    color: s.fg3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  dateLine,
                  style: TextStyle(
                    fontFamily: RawTokens.fontDisplay,
                    fontSize: 26,
                    color: s.fg1,
                    letterSpacing: -0.015 * 26,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.tune, color: s.fg1, size: 22),
            tooltip: 'Prayer settings',
            onPressed: onTapSettings,
          ),
        ],
      ),
    );
  }
}

/// The current-prayer "now" pill + countdown card. Phase 2: wired to
/// real prayer-time calculation.
class _PrayerCard extends StatelessWidget {
  const _PrayerCard({
    required this.location,
    required this.locationError,
    required this.settings,
    required this.service,
    required this.now,
    required this.onRetryLocation,
  });

  final UserLocation? location;
  final String? locationError;
  final PrayerSettingsController settings;
  final PrayerTimesService service;
  final DateTime now;
  final VoidCallback onRetryLocation;

  @override
  Widget build(BuildContext context) {
    if (location == null) {
      return _LocationGate(
        reason: locationError,
        onRetry: onRetryLocation,
      );
    }

    final DailyTimes today = service.forDate(
      latitude: location!.latitude,
      longitude: location!.longitude,
      // Must be UTC-anchored so adhan_dart computes the correct calendar
      // day. A local-anchored DateTime for e.g. Cape Town (UTC+2) would
      // arrive at the library as April 21 22:00 UTC when the user means
      // April 22 local, producing an off-by-one-day set of times.
      date: DateTime.utc(now.year, now.month, now.day),
      method: settings.method,
      madhhab: settings.madhhab,
    );

    final ({Prayer name, DateTime at})? next = today.nextAfter(now) ??
        // All prayers done → peek at tomorrow's Fajr for the countdown.
        _peekTomorrowFajr();

    if (next == null) {
      return const SizedBox.shrink();
    }

    final Duration until = next.at.difference(now);
    final bool isNow = until.inMinutes <= 0;
    final String nameLabel = _labelFor(next.name);
    final String timeLabel = DateFormat('h:mm a').format(next.at.toLocal());
    final String countdownLabel =
        isNow ? AppStrings.now : AppStrings.inMinutes(until.inMinutes);
    final String coordLabel = _formatCoords(location!);

    final SakinaTokens s = context.sakina;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(RawTokens.radiusMd),
      child: InkWell(
        onTap: () => _openAllTimesSheet(context, today, now, next.name),
        borderRadius: BorderRadius.circular(RawTokens.radiusMd),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: RawTokens.sp6,
            vertical: 22,
          ),
          decoration: BoxDecoration(
            color: s.bgRaised,
            borderRadius: BorderRadius.circular(RawTokens.radiusMd),
            boxShadow: s.shadowWhisper,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (isNow)
                      _NowPill(color: s.accent)
                    else
                      _NextPill(color: s.fg3),
                    const SizedBox(height: 6),
                    Text(
                      nameLabel,
                      style: TextStyle(
                        fontFamily: RawTokens.fontDisplay,
                        fontSize: 32,
                        color: s.fg1,
                        letterSpacing: -0.018 * 32,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      coordLabel,
                      style: TextStyle(
                        fontFamily: RawTokens.fontUi,
                        fontSize: RawTokens.fs12,
                        color: s.fg3,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: <Widget>[
                  Text(
                    timeLabel,
                    style: TextStyle(
                      fontFamily: RawTokens.fontDisplay,
                      fontSize: 36,
                      color: s.fg1,
                      letterSpacing: -0.02 * 36,
                      height: 1.0,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    countdownLabel,
                    style: TextStyle(
                      fontFamily: RawTokens.fontUi,
                      fontSize: RawTokens.fs12,
                      color: s.fg3,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'see all',
                        style: TextStyle(
                          fontFamily: RawTokens.fontUi,
                          fontSize: 11,
                          color: s.fg3,
                          letterSpacing: 0.04 * 11,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Icon(Icons.chevron_right, size: 14, color: s.fg3),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  ({Prayer name, DateTime at})? _peekTomorrowFajr() {
    if (location == null) return null;
    final DateTime tomorrow = DateTime.utc(now.year, now.month, now.day + 1);
    final DailyTimes t = service.forDate(
      latitude: location!.latitude,
      longitude: location!.longitude,
      date: tomorrow,
      method: settings.method,
      madhhab: settings.madhhab,
    );
    return (name: Prayer.fajr, at: t.fajr);
  }

  void _openAllTimesSheet(
    BuildContext context,
    DailyTimes today,
    DateTime now,
    Prayer highlight,
  ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      isScrollControlled: true,
      builder: (BuildContext context) => _AllTimesSheet(
        today: today,
        now: now,
        highlight: highlight,
      ),
    );
  }

  static String _labelFor(Prayer p) => switch (p) {
        Prayer.fajr => 'Fajr',
        Prayer.sunrise => 'Sunrise',
        Prayer.dhuhr => 'Ẓuhr',
        Prayer.asr => 'ʿAṣr',
        Prayer.maghrib => 'Maghrib',
        Prayer.isha => 'ʿIshāʾ',
      };

  static String _formatCoords(UserLocation loc) {
    final String lat =
        '${loc.latitude.abs().toStringAsFixed(1)}°${loc.latitude >= 0 ? 'N' : 'S'}';
    final String lng =
        '${loc.longitude.abs().toStringAsFixed(1)}°${loc.longitude >= 0 ? 'E' : 'W'}';
    return '$lat, $lng';
  }
}

class _LocationGate extends StatelessWidget {
  const _LocationGate({required this.reason, required this.onRetry});

  final String? reason;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final String message = _messageFor(reason);
    return Container(
      padding: const EdgeInsets.all(RawTokens.sp6),
      decoration: BoxDecoration(
        color: s.bgRaised,
        borderRadius: BorderRadius.circular(RawTokens.radiusMd),
        boxShadow: s.shadowWhisper,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'next prayer',
            style: TextStyle(
              fontFamily: RawTokens.fontUi,
              fontSize: 11,
              color: s.fg3,
              letterSpacing: 0.04 * 11,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            style: TextStyle(
              fontFamily: RawTokens.fontDisplay,
              fontSize: RawTokens.fs22,
              color: s.fg1,
              letterSpacing: -0.015 * RawTokens.fs22,
              height: 1.3,
            ),
          ),
          const SizedBox(height: RawTokens.sp3),
          TextButton(
            onPressed: onRetry,
            child: const Text('Enable location'),
          ),
        ],
      ),
    );
  }

  static String _messageFor(String? reason) {
    return switch (reason) {
      'service_disabled' => 'Turn on location to see your prayer times.',
      'permission_denied' =>
        'Grant location permission to see prayer times for your area.',
      'permission_denied_forever' =>
        'Location is blocked. Enable it in Settings to calculate prayer times.',
      _ => 'Finding your location to calculate prayer times…',
    };
  }
}

class _NowPill extends StatelessWidget {
  const _NowPill({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(RawTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const <Widget>[
          _Dot(color: RawTokens.darkFg1),
          SizedBox(width: 6),
          Text(
            'now',
            style: TextStyle(
              fontFamily: RawTokens.fontUi,
              color: RawTokens.darkFg1,
              fontSize: 11,
              fontWeight: RawTokens.fwMedium,
              letterSpacing: 0.02 * 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _NextPill extends StatelessWidget {
  const _NextPill({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 0.8),
        borderRadius: BorderRadius.circular(RawTokens.radiusPill),
      ),
      child: Text(
        'next',
        style: TextStyle(
          fontFamily: RawTokens.fontUi,
          color: color,
          fontSize: 11,
          fontWeight: RawTokens.fwMedium,
          letterSpacing: 0.02 * 11,
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        width: 5,
        height: 5,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      );
}

class _DuaCard extends StatelessWidget {
  const _DuaCard();

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: s.bgRaised,
        borderRadius: BorderRadius.circular(RawTokens.radiusMd),
        boxShadow: s.shadowWhisper,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'duʿāʾ of the day',
            style: TextStyle(
              fontFamily: RawTokens.fontUi,
              fontSize: 11,
              color: s.fg3,
              letterSpacing: 0.04 * 11,
            ),
          ),
          const SizedBox(height: 10),
          Directionality(
            textDirection: TextDirection.rtl,
            child: Text(
              'رَبِّ زِدْنِي عِلْمًا',
              style: TextStyle(
                fontFamily: RawTokens.fontArabicBody,
                fontSize: RawTokens.fs22,
                color: s.fg1,
                height: RawTokens.lhLoose,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'My Lord, increase me in knowledge.',
            style: TextStyle(
              fontFamily: RawTokens.fontUi,
              fontSize: RawTokens.fs14,
              color: s.fg2,
              fontStyle: FontStyle.italic,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Ṭā Hā · 20 : 114',
            style: TextStyle(
              fontFamily: 'monospace',
              fontSize: 11,
              color: s.fg3,
            ),
          ),
        ],
      ),
    );
  }
}

class _TasbihQuick extends StatelessWidget {
  const _TasbihQuick({required this.onTap, required this.todayCount});
  final VoidCallback onTap;
  final int todayCount;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Material(
      color: s.bgRaised,
      borderRadius: BorderRadius.circular(RawTokens.radiusLg),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(RawTokens.radiusLg),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(RawTokens.radiusLg),
            boxShadow: s.shadowWhisper,
          ),
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: <Widget>[
              Positioned(
                right: -30,
                top: -20,
                width: 160,
                height: 160,
                child: StarGridMotif(opacity: 0.22, color: s.fg3),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'tap to count',
                          style: TextStyle(
                            fontFamily: RawTokens.fontUi,
                            fontSize: 11,
                            color: s.fg3,
                            letterSpacing: 0.04 * 11,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Subḥān Allāh',
                          style: TextStyle(
                            fontFamily: RawTokens.fontDisplay,
                            fontSize: RawTokens.fs28,
                            color: s.fg1,
                            letterSpacing: -0.015 * RawTokens.fs28,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '$todayCount',
                    style: TextStyle(
                      fontFamily: RawTokens.fontDisplay,
                      fontSize: 48,
                      color: s.fg1,
                      letterSpacing: -0.04 * 48,
                      height: 1.0,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BookmarkCard extends StatelessWidget {
  const _BookmarkCard();

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: s.bgRaised,
        borderRadius: BorderRadius.circular(RawTokens.radiusMd),
        boxShadow: s.shadowWhisper,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text(
                'last read',
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 11,
                  color: s.fg3,
                  letterSpacing: 0.04 * 11,
                ),
              ),
              Text(
                '2 : 255',
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: RawTokens.fs12,
                  color: s.fg3,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Āyat al-Kursī',
            style: TextStyle(
              fontFamily: RawTokens.fontDisplay,
              fontSize: RawTokens.fs22,
              color: s.fg1,
              letterSpacing: -0.015 * RawTokens.fs22,
            ),
          ),
          const SizedBox(height: RawTokens.sp3),
          Row(
            children: <Widget>[
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    minHeight: 3,
                    value: 0.38,
                    backgroundColor: RawTokens.creamedOat,
                    valueColor: AlwaysStoppedAnimation<Color>(s.accent),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'juz 3',
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 11,
                  color: s.fg3,
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Bottom sheet listing today's five prayer times + sunrise, with the
/// current "next" prayer highlighted. Opened by tapping the Home prayer
/// card.
class _AllTimesSheet extends StatelessWidget {
  const _AllTimesSheet({
    required this.today,
    required this.now,
    required this.highlight,
  });

  final DailyTimes today;
  final DateTime now;
  final Prayer highlight;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final List<({Prayer name, DateTime at})> rows = <({Prayer name, DateTime at})>[
      (name: Prayer.fajr, at: today.fajr),
      (name: Prayer.sunrise, at: today.sunrise),
      (name: Prayer.dhuhr, at: today.dhuhr),
      (name: Prayer.asr, at: today.asr),
      (name: Prayer.maghrib, at: today.maghrib),
      (name: Prayer.isha, at: today.isha),
    ];

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            RawTokens.sp5,
            RawTokens.sp3,
            RawTokens.sp5,
            RawTokens.sp5,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: RawTokens.sp3),
                  decoration: BoxDecoration(
                    color: s.divider,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              Text(
                DateFormat('EEEE, d MMMM').format(now),
                style: TextStyle(
                  fontFamily: RawTokens.fontDisplay,
                  fontSize: RawTokens.fs22,
                  color: s.fg1,
                  letterSpacing: -0.015 * RawTokens.fs22,
                ),
              ),
              const SizedBox(height: RawTokens.sp3),
              for (final ({Prayer name, DateTime at}) row in rows)
                _TimeRow(
                  label: _prayerLabel(row.name),
                  at: row.at,
                  isHighlighted: row.name == highlight,
                  hasPassed: row.at.isBefore(now),
                  divider: s.divider,
                  fg1: s.fg1,
                  fg2: s.fg2,
                  fg3: s.fg3,
                  accent: s.accent,
                ),
            ],
          ),
        ),
      ),
    );
  }

  static String _prayerLabel(Prayer p) => switch (p) {
        Prayer.fajr => 'Fajr',
        Prayer.sunrise => 'Sunrise',
        Prayer.dhuhr => 'Ẓuhr',
        Prayer.asr => 'ʿAṣr',
        Prayer.maghrib => 'Maghrib',
        Prayer.isha => 'ʿIshāʾ',
      };
}

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.at,
    required this.isHighlighted,
    required this.hasPassed,
    required this.divider,
    required this.fg1,
    required this.fg2,
    required this.fg3,
    required this.accent,
  });

  final String label;
  final DateTime at;
  final bool isHighlighted;
  final bool hasPassed;
  final Color divider;
  final Color fg1;
  final Color fg2;
  final Color fg3;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final Color nameColor = isHighlighted ? accent : (hasPassed ? fg3 : fg1);
    final Color timeColor = isHighlighted ? accent : (hasPassed ? fg3 : fg2);
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: divider, width: 0.5)),
      ),
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: <Widget>[
          if (isHighlighted) ...<Widget>[
            Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 10),
          ] else
            const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: RawTokens.fontDisplay,
                fontSize: 20,
                color: nameColor,
                letterSpacing: -0.015 * 20,
              ),
            ),
          ),
          Text(
            DateFormat('h:mm a').format(at.toLocal()),
            style: TextStyle(
              fontFamily: RawTokens.fontDisplay,
              fontSize: 20,
              color: timeColor,
              letterSpacing: -0.015 * 20,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom-sheet picker for madhhab + calculation method.
/// Reached from the Home header's tune icon.
class PrayerSettingsSheet extends StatelessWidget {
  const PrayerSettingsSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final PrayerSettingsController settings =
        SakinaServices.of(context).prayerSettings;
    final SakinaTokens s = context.sakina;

    return AnimatedBuilder(
      animation: settings,
      builder: (BuildContext context, _) {
        return SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                RawTokens.sp5,
                RawTokens.sp4,
                RawTokens.sp5,
                RawTokens.sp5,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                Text(
                  'Prayer calculation',
                  style: TextStyle(
                    fontFamily: RawTokens.fontDisplay,
                    fontSize: RawTokens.fs22,
                    color: s.fg1,
                    letterSpacing: -0.015 * RawTokens.fs22,
                  ),
                ),
                const SizedBox(height: RawTokens.sp4),
                Text(
                  'Madhhab',
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: 11,
                    color: s.fg3,
                    letterSpacing: 0.04 * 11,
                  ),
                ),
                const SizedBox(height: 6),
                for (final MadhhabSchool m in MadhhabSchool.values)
                  RadioListTile<MadhhabSchool>(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(_madhhabLabel(m)),
                    value: m,
                    groupValue: settings.madhhab,
                    onChanged: (MadhhabSchool? v) {
                      if (v != null) settings.setMadhhab(v);
                    },
                  ),
                const SizedBox(height: RawTokens.sp3),
                Text(
                  'Method',
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: 11,
                    color: s.fg3,
                    letterSpacing: 0.04 * 11,
                  ),
                ),
                const SizedBox(height: 6),
                for (final CalculationMethod m in CalculationMethod.values)
                  RadioListTile<CalculationMethod>(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(_methodLabel(m)),
                    value: m,
                    groupValue: settings.method,
                    onChanged: (CalculationMethod? v) {
                      if (v != null) settings.setMethod(v);
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static String _madhhabLabel(MadhhabSchool m) => switch (m) {
        MadhhabSchool.shafi => 'Shāfiʿī / Mālikī / Ḥanbalī',
        MadhhabSchool.hanafi => 'Ḥanafī',
      };

  static String _methodLabel(CalculationMethod m) => switch (m) {
        CalculationMethod.muslimWorldLeague => 'Muslim World League',
        CalculationMethod.egyptian => 'Egyptian',
        CalculationMethod.karachi => 'Karachi',
        CalculationMethod.ummAlQura => 'Umm al-Qurā',
        CalculationMethod.dubai => 'Dubai',
        CalculationMethod.qatar => 'Qatar',
        CalculationMethod.kuwait => 'Kuwait',
        CalculationMethod.moonsightingCommittee => 'Moonsighting Committee',
        CalculationMethod.singapore => 'Singapore',
        CalculationMethod.turkey => 'Türkiye',
        CalculationMethod.tehran => 'Tehran',
        CalculationMethod.northAmerica => 'North America (ISNA)',
      };
}
