import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_compass/flutter_compass.dart';

import '../core/strings_en.dart';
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
              trailing: Icon(Icons.info_outline, color: s.fg2, size: 20),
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
    final double needle = heading == null ? qiblah : (qiblah - heading + 360) % 360;

    return _QiblahBody(
      absoluteBearing: qiblah,
      needleBearing: needle,
      distanceKm: distanceKm.round(),
      compassUnavailable: _compassUnavailable,
    );
  }
}

class _QiblahBody extends StatelessWidget {
  const _QiblahBody({
    required this.absoluteBearing,
    required this.needleBearing,
    required this.distanceKm,
    required this.compassUnavailable,
  });

  final double absoluteBearing;
  final double needleBearing;
  final int distanceKm;
  final bool compassUnavailable;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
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
              highlight: s.highlight,
            ),
          ),
        ),
        const SizedBox(height: RawTokens.sp5),
        Text(
          '${absoluteBearing.toStringAsFixed(0)}°',
          style: TextStyle(
            fontFamily: RawTokens.fontDisplay,
            fontSize: RawTokens.fs56,
            color: s.fg1,
            letterSpacing: -0.02 * RawTokens.fs56,
            height: 1.0,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          AppStrings.distanceToMecca(distanceKm),
          style: TextStyle(
            fontFamily: RawTokens.fontUi,
            fontSize: 13,
            color: s.fg3,
          ),
        ),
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

class _CompassPainter extends CustomPainter {
  _CompassPainter({
    required this.bearing,
    required this.bg,
    required this.divider,
    required this.fg1,
    required this.fg3,
    required this.accent,
    required this.highlight,
  });

  final double bearing;
  final Color bg;
  final Color divider;
  final Color fg1;
  final Color fg3;
  final Color accent;
  final Color highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.width / 2;

    canvas.drawCircle(c, r * (140 / 150), Paint()..color = bg);
    canvas.drawCircle(
      c,
      r * (140 / 150),
      Paint()
        ..color = divider
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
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
        ..strokeWidth = 1.5,
    );
    const Offset tip = Offset(0, -130);
    canvas.drawCircle(tip, 18, Paint()..color = bg);
    canvas.drawCircle(
      tip,
      18,
      Paint()
        ..color = highlight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.restore();

    canvas.drawCircle(c, 4, Paint()..color = fg1);
  }

  @override
  bool shouldRepaint(covariant _CompassPainter old) =>
      old.bearing != bearing ||
      old.bg != bg ||
      old.accent != accent ||
      old.highlight != highlight;
}
