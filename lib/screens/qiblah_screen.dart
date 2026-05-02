import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../core/strings_en.dart';
import '../features/qiblah/country_bearings.dart';
import '../features/qiblah/qiblah_bearing.dart';
import '../services/location_service.dart';
import '../services/sakina_services.dart';
import '../theme/sakina_tokens.dart';
import '../theme/tokens.dart';
import '../widgets/shell/sakina_top_bar.dart';

/// Qiblah compass — large dial, live needle pointing at the Kaaba,
/// degree readout + great-circle distance below.
///
/// Phase 2: wired to real location + `flutter_compass`. The dial is
/// drawn with N at the top of the screen; the needle rotates to
/// `qiblahBearing − deviceHeading` so the tip always indicates the
/// direction to Mecca from the user's current facing.
///
/// The big readout shows the live *device heading* so the user can see
/// themselves rotating. The secondary line shows the static qiblah
/// bearing for their location + great-circle distance — useful for
/// cross-referencing with the country table (info icon, top right).
class QiblahScreen extends StatefulWidget {
  const QiblahScreen({super.key});

  @override
  State<QiblahScreen> createState() => _QiblahScreenState();
}

class _QiblahScreenState extends State<QiblahScreen> {
  UserLocation? _location;
  String? _locationError;

  StreamSubscription<CompassEvent>? _compassSub;
  double? _deviceHeading;
  bool _compassUnavailable = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadLocation();
      _subscribeCompass();
    });
  }

  @override
  void dispose() {
    _compassSub?.cancel();
    super.dispose();
  }

  Future<void> _loadLocation() async {
    final LocationService svc = SakinaServices.of(context).location;
    final UserLocation? cached = await svc.cached();
    if (!mounted) return;
    if (cached != null) {
      setState(() {
        _location = cached;
        _locationError = null;
      });
    }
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

  void _subscribeCompass() {
    final Stream<CompassEvent>? events = FlutterCompass.events;
    if (events == null) {
      setState(() => _compassUnavailable = true);
      return;
    }
    _compassSub = events.listen(
      (CompassEvent event) {
        if (!mounted) return;
        setState(() => _deviceHeading = event.heading);
      },
      onError: (Object _) {
        if (!mounted) return;
        setState(() => _compassUnavailable = true);
      },
    );
  }

  Future<void> _openInfoSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      isScrollControlled: true,
      builder: (BuildContext context) => const QiblahInfoSheet(),
    );
  }

  Future<void> _openCalibrationSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      isScrollControlled: true,
      builder: (BuildContext context) => const _QiblahCalibrationSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Scaffold(
      backgroundColor: s.bg,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            SakinaTopBar(
              title: AppStrings.qiblahTitle,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  InkWell(
                    onTap: _openCalibrationSheet,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(Icons.explore_outlined, color: s.fg2, size: 20),
                    ),
                  ),
                  const SizedBox(width: 4),
                  InkWell(
                    onTap: _openInfoSheet,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Icon(Icons.info_outline, color: s.fg2, size: 20),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  0,
                  RawTokens.sp2,
                  0,
                  110,
                ),
                child: _buildBody(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_location == null) {
      return _QiblahLocationGate(
        reason: _locationError,
        onRetry: _loadLocation,
      );
    }
    final double qiblah = QiblahBearing.forLocation(
      latitude: _location!.latitude,
      longitude: _location!.longitude,
    );
    final double distanceKm = QiblahBearing.distanceKmToMecca(
      latitude: _location!.latitude,
      longitude: _location!.longitude,
    );
    final double? heading = _deviceHeading;
    // Needle's on-screen angle: where Mecca is relative to the top of
    // the phone. When phone is facing Mecca, needle points straight up.
    final double needle =
        heading == null ? qiblah : (qiblah - heading + 360) % 360;

    // Aligned if the user is within 5° of facing Mecca.
    final bool aligned = heading != null &&
        _smallestAngle(heading, qiblah) <= 5.0;

    return _QiblahBody(
      deviceHeading: heading,
      absoluteBearing: qiblah,
      needleBearing: needle,
      distanceKm: distanceKm.round(),
      compassUnavailable: _compassUnavailable,
      aligned: aligned,
    );
  }

  /// Smallest absolute angular difference between two bearings in degrees.
  /// Handles the 359↔1 wrap.
  double _smallestAngle(double a, double b) {
    final double d = (a - b).abs() % 360;
    return d > 180 ? 360 - d : d;
  }
}

class _QiblahBody extends StatelessWidget {
  const _QiblahBody({
    required this.deviceHeading,
    required this.absoluteBearing,
    required this.needleBearing,
    required this.distanceKm,
    required this.compassUnavailable,
    required this.aligned,
  });

  final double? deviceHeading;
  final double absoluteBearing;
  final double needleBearing;
  final int distanceKm;
  final bool compassUnavailable;
  final bool aligned;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;

    final String bigReadout = deviceHeading == null
        ? '${absoluteBearing.toStringAsFixed(0)}°'
        : '${deviceHeading!.toStringAsFixed(0)}°';
    final String bigLabel = deviceHeading == null ? 'qiblah' : 'you face';

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        SizedBox(
          width: 240,
          height: 240,
          child: CustomPaint(
            painter: _CompassPainter(
              bearing: needleBearing,
              bg: s.bgRaised,
              divider: s.divider,
              fg1: s.fg1,
              fg3: s.fg3,
              accent: s.accent,
              highlight: aligned ? s.accent : s.highlight,
              aligned: aligned,
            ),
          ),
        ),
        const SizedBox(height: RawTokens.sp5),
        Text(
          bigLabel,
          style: TextStyle(
            fontFamily: RawTokens.fontUi,
            fontSize: 11,
            color: s.fg3,
            letterSpacing: 0.04 * 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          bigReadout,
          style: TextStyle(
            fontFamily: RawTokens.fontDisplay,
            fontSize: RawTokens.fs56,
            color: aligned ? s.accent : s.fg1,
            letterSpacing: -0.02 * RawTokens.fs56,
            height: 1.0,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Mecca · ${absoluteBearing.toStringAsFixed(0)}° · '
          '${AppStrings.distanceToMecca(distanceKm).replaceFirst('Mecca · ', '')}',
          style: TextStyle(
            fontFamily: RawTokens.fontUi,
            fontSize: 13,
            color: s.fg3,
          ),
        ),
        if (aligned) ...<Widget>[
          const SizedBox(height: RawTokens.sp3),
          Text(
            'facing Mecca',
            style: TextStyle(
              fontFamily: RawTokens.fontUi,
              fontSize: 12,
              color: s.accent,
              letterSpacing: 0.04 * 12,
            ),
          ),
        ],
        if (compassUnavailable) ...<Widget>[
          const SizedBox(height: RawTokens.sp3),
          Text(
            'Compass unavailable on this device — showing absolute bearing.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: RawTokens.fontUi,
              fontSize: 11,
              color: s.fg3,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ],
    );
  }
}

class _QiblahLocationGate extends StatelessWidget {
  const _QiblahLocationGate({required this.reason, required this.onRetry});

  final String? reason;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: RawTokens.sp8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Text(
              _messageFor(reason),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: RawTokens.fs14,
                color: s.fg2,
                height: 1.5,
              ),
            ),
            const SizedBox(height: RawTokens.sp4),
            TextButton(
              onPressed: onRetry,
              child: const Text('Enable location'),
            ),
          ],
        ),
      ),
    );
  }

  static String _messageFor(String? reason) {
    return switch (reason) {
      'service_disabled' =>
        'Turn on location to point to Mecca from where you are.',
      'permission_denied' =>
        'Grant location permission to calculate the qiblah bearing.',
      'permission_denied_forever' =>
        'Location is blocked. Enable it in Settings to point to Mecca.',
      _ => 'Finding your location to compute the qiblah bearing…',
    };
  }
}

/// Bottom sheet showing qiblah bearing + distance for every supported
/// country. Doubles as a reference card so the user can sanity-check
/// their own bearing against a known one.
class QiblahInfoSheet extends StatefulWidget {
  const QiblahInfoSheet({super.key});

  @override
  State<QiblahInfoSheet> createState() => _QiblahInfoSheetState();
}

class _QiblahInfoSheetState extends State<QiblahInfoSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final String q = _query.trim().toLowerCase();
    final List<CountryBearing> rows = q.isEmpty
        ? countryBearings
        : countryBearings
            .where(
              (CountryBearing b) =>
                  b.country.toLowerCase().contains(q) ||
                  b.city.toLowerCase().contains(q),
            )
            .toList(growable: false);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (BuildContext context, ScrollController scroll) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(
            RawTokens.sp5,
            RawTokens.sp3,
            RawTokens.sp5,
            RawTokens.sp4,
          ),
          child: Column(
            children: <Widget>[
              // Sheet grabber.
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: RawTokens.sp3),
                decoration: BoxDecoration(
                  color: s.divider,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'qiblah by country',
                  style: TextStyle(
                    fontFamily: RawTokens.fontDisplay,
                    fontSize: RawTokens.fs22,
                    color: s.fg1,
                    letterSpacing: -0.015 * RawTokens.fs22,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'bearing clockwise from true north · great-circle distance',
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: 11,
                    color: s.fg3,
                  ),
                ),
              ),
              const SizedBox(height: RawTokens.sp3),
              TextField(
                onChanged: (String v) => setState(() => _query = v),
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.search, color: s.fg3, size: 18),
                  hintText: 'Search country or city',
                  hintStyle: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    color: s.fg3,
                    fontSize: RawTokens.fs14,
                  ),
                  isDense: true,
                  filled: true,
                  fillColor: s.bgRaised,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(RawTokens.radiusSm),
                    borderSide: BorderSide(color: s.divider),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(RawTokens.radiusSm),
                    borderSide: BorderSide(color: s.divider),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(RawTokens.radiusSm),
                    borderSide: BorderSide(color: s.accent),
                  ),
                ),
              ),
              const SizedBox(height: RawTokens.sp3),
              Expanded(
                child: rows.isEmpty
                    ? Center(
                        child: Text(
                          'No match.',
                          style: TextStyle(
                            fontFamily: RawTokens.fontUi,
                            fontSize: RawTokens.fs14,
                            color: s.fg3,
                          ),
                        ),
                      )
                    : ListView.separated(
                        controller: scroll,
                        itemCount: rows.length,
                        separatorBuilder: (_, __) =>
                            Divider(height: 1, color: s.divider),
                        itemBuilder: (BuildContext context, int i) {
                          final CountryBearing b = rows[i];
                          return _CountryRow(b: b);
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CountryRow extends StatelessWidget {
  const _CountryRow({required this.b});
  final CountryBearing b;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  b.country,
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: RawTokens.fs14,
                    color: s.fg1,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  b.city,
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: 11,
                    color: s.fg3,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${b.bearingDeg.toStringAsFixed(0)}°',
            style: TextStyle(
              fontFamily: RawTokens.fontDisplay,
              fontSize: 18,
              color: s.fg1,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(width: RawTokens.sp3),
          SizedBox(
            width: 72,
            child: Text(
              AppStrings.distanceToMecca(b.distanceKm).replaceFirst(
                'Mecca · ',
                '',
              ),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: 11,
                color: s.fg3,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compass calibration guidance sheet.
///
/// The device magnetometer can drift, causing the displayed direction to be
/// wrong by tens of degrees. The standard fix is a figure-8 hand motion that
/// re-sweeps the magnetic field around all axes — no API call required.
class _QiblahCalibrationSheet extends StatelessWidget {
  const _QiblahCalibrationSheet();

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.55,
      minChildSize: 0.45,
      maxChildSize: 0.75,
      builder: (BuildContext context, ScrollController scroll) {
        return SingleChildScrollView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(
            RawTokens.sp5,
            RawTokens.sp3,
            RawTokens.sp5,
            RawTokens.sp6,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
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
                'Calibrate compass',
                style: TextStyle(
                  fontFamily: RawTokens.fontDisplay,
                  fontSize: RawTokens.fs22,
                  color: s.fg1,
                  letterSpacing: -0.015 * RawTokens.fs22,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'your device magnetometer may have drifted',
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 11,
                  color: s.fg3,
                ),
              ),
              const SizedBox(height: RawTokens.sp6),
              // Figure-8 animation.
              Center(
                child: SizedBox(
                  width: 240,
                  height: 120,
                  child: CustomPaint(
                    painter: _Figure8Painter(color: s.accent),
                  ),
                ),
              ),
              const SizedBox(height: RawTokens.sp5),
              Text(
                'Hold your phone flat and trace a slow figure‑8 several times until the compass stabilises.',
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: RawTokens.fs14,
                  color: s.fg2,
                  height: RawTokens.lhNormal,
                ),
              ),
              const SizedBox(height: RawTokens.sp4),
              Container(
                padding: const EdgeInsets.all(RawTokens.sp4),
                decoration: BoxDecoration(
                  color: s.bgRaised,
                  borderRadius: BorderRadius.circular(RawTokens.radiusMd),
                  border: Border.all(color: s.divider),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(Icons.tips_and_updates_outlined,
                        color: s.highlight, size: 16),
                    const SizedBox(width: RawTokens.sp3),
                    Expanded(
                      child: Text(
                        'If the direction remains off after calibrating, '
                        'open your phone\'s Settings → Location → enable '
                        'High Accuracy mode.',
                        style: TextStyle(
                          fontFamily: RawTokens.fontUi,
                          fontSize: 12,
                          color: s.fg3,
                          height: RawTokens.lhNormal,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: RawTokens.sp5),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Done'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Draws a static figure-8 (∞) path to illustrate the calibration motion.
/// Two Bézier loops, stroked in the accent colour with arrow heads at the
/// midpoint to suggest direction of movement.
class _Figure8Painter extends CustomPainter {
  _Figure8Painter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double cx = size.width / 2;
    final double cy = size.height / 2;
    final double rx = size.width * 0.38; // horizontal radius of each lobe
    final double ry = size.height * 0.38; // vertical radius

    final Paint stroke = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Left lobe: starts at centre, loops left, returns to centre.
    final Path left = Path()
      ..moveTo(cx, cy)
      ..cubicTo(
        cx - rx * 0.5, cy - ry * 1.6,
        cx - rx * 1.8, cy - ry * 1.6,
        cx - rx * 1.8, cy,
      )
      ..cubicTo(
        cx - rx * 1.8, cy + ry * 1.6,
        cx - rx * 0.5, cy + ry * 1.6,
        cx, cy,
      );

    // Right lobe: starts at centre, loops right, returns to centre.
    final Path right = Path()
      ..moveTo(cx, cy)
      ..cubicTo(
        cx + rx * 0.5, cy + ry * 1.6,
        cx + rx * 1.8, cy + ry * 1.6,
        cx + rx * 1.8, cy,
      )
      ..cubicTo(
        cx + rx * 1.8, cy - ry * 1.6,
        cx + rx * 0.5, cy - ry * 1.6,
        cx, cy,
      );

    canvas.drawPath(left, stroke);
    canvas.drawPath(right, stroke);

    // Direction arrows at the top of each lobe.
    _drawArrow(canvas, stroke,
        tip: Offset(cx - rx * 1.0, cy - ry * 1.55),
        angle: math.pi * 0.15);
    _drawArrow(canvas, stroke,
        tip: Offset(cx + rx * 1.0, cy + ry * 1.55),
        angle: math.pi * 1.15);

    // Centre dot.
    canvas.drawCircle(
      Offset(cx, cy),
      4,
      Paint()..color = color.withValues(alpha: 0.6),
    );
  }

  void _drawArrow(Canvas canvas, Paint stroke,
      {required Offset tip, required double angle}) {
    const double len = 8.0;
    const double spread = 0.45;
    canvas.drawLine(
      tip,
      tip + Offset(math.cos(angle + spread) * len,
          math.sin(angle + spread) * len),
      stroke,
    );
    canvas.drawLine(
      tip,
      tip + Offset(math.cos(angle - spread) * len,
          math.sin(angle - spread) * len),
      stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _Figure8Painter old) => old.color != color;
}

class _CompassPainter extends CustomPainter {
  _CompassPainter({
    required this.bearing,
    required this.bg,
    required this.divider,
    required this.fg1,
    required this.fg3,
    required this.accent,
    required this.highlight,
    required this.aligned,
  });

  final double bearing;
  final Color bg;
  final Color divider;
  final Color fg1;
  final Color fg3;
  final Color accent;
  final Color highlight;
  final bool aligned;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.width / 2;

    canvas.drawCircle(c, r * (140 / 150), Paint()..color = bg);
    canvas.drawCircle(
      c,
      r * (140 / 150),
      Paint()
        ..color = aligned ? accent : divider
        ..style = PaintingStyle.stroke
        ..strokeWidth = aligned ? 1.5 : 1,
    );
    canvas.drawCircle(
      c,
      r * (110 / 150),
      Paint()
        ..color = divider
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5,
    );

    for (int i = 0; i < 72; i++) {
      final double a = (i * 5) * math.pi / 180;
      final bool major = i % 18 == 0;
      final double r1 = r * (140 / 150);
      final double r2 = r * ((major ? 124 : 132) / 150);
      final Paint p = Paint()
        ..color = major ? fg1 : fg3
        ..strokeWidth = major ? 1.5 : 0.6;
      canvas.drawLine(
        c + Offset(math.sin(a) * r1, -math.cos(a) * r1),
        c + Offset(math.sin(a) * r2, -math.cos(a) * r2),
        p,
      );
    }

    const List<String> cardinals = <String>['N', 'E', 'S', 'W'];
    for (int i = 0; i < 4; i++) {
      final double a = (i * 90) * math.pi / 180;
      final double labelR = r * (100 / 150);
      final Offset pos = c + Offset(math.sin(a) * labelR, -math.cos(a) * labelR);
      final TextPainter tp = TextPainter(
        text: TextSpan(
          text: cardinals[i],
          style: TextStyle(
            fontFamily: RawTokens.fontDisplay,
            fontSize: 16,
            color: cardinals[i] == 'N' ? accent : fg3,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2 - 2));
    }

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(bearing * math.pi / 180);
    canvas.drawLine(
      Offset.zero,
      const Offset(0, -130),
      Paint()
        ..color = highlight
        ..strokeWidth = aligned ? 2.5 : 1.5,
    );
    const Offset tip = Offset(0, -130);
    canvas.drawCircle(tip, 18, Paint()..color = bg);
    canvas.drawCircle(
      tip,
      18,
      Paint()
        ..color = highlight
        ..style = PaintingStyle.stroke
        ..strokeWidth = aligned ? 2 : 1,
    );
    canvas.restore();

    canvas.drawCircle(c, 4, Paint()..color = fg1);
  }

  @override
  bool shouldRepaint(covariant _CompassPainter old) =>
      old.bearing != bearing ||
      old.bg != bg ||
      old.accent != accent ||
      old.highlight != highlight ||
      old.aligned != aligned;
}
