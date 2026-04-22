import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/sakina_tokens.dart';
import '../theme/tokens.dart';
import '../widgets/shell/sakina_top_bar.dart';

/// Qiblah compass — large dial, Kaaba at bearing, degree readout below.
/// Mirrors `TasbihQiblah.jsx` → `QiblahScreen`.
///
/// The bearing is hard-coded to 254° for now — sensor wiring
/// (`flutter_compass` + `geolocator` + great-circle calc) lands in the
/// Phase 1 services commit. This file owns the dial rendering only.
class QiblahScreen extends StatelessWidget {
  const QiblahScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Scaffold(
      backgroundColor: s.bg,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            SakinaTopBar(
              title: 'Qiblah',
              trailing: Icon(Icons.info_outline, color: s.fg2, size: 20),
            ),
            const Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(0, RawTokens.sp2, 0, 110),
                child: _QiblahBody(bearing: 254),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QiblahBody extends StatelessWidget {
  const _QiblahBody({required this.bearing});
  final double bearing;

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
              bearing: bearing,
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
          '${bearing.toStringAsFixed(0)}°',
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
          'Mecca · 6,842 km',
          style: TextStyle(
            fontFamily: RawTokens.fontUi,
            fontSize: 13,
            color: s.fg3,
          ),
        ),
      ],
    );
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

    // Outer dial plate.
    canvas.drawCircle(
      c,
      r * (140 / 150),
      Paint()..color = bg,
    );
    canvas.drawCircle(
      c,
      r * (140 / 150),
      Paint()
        ..color = divider
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    // Inner hairline ring.
    canvas.drawCircle(
      c,
      r * (110 / 150),
      Paint()
        ..color = divider
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.5,
    );

    // Tick marks every 5°; major every 90°.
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

    // Cardinal labels.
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
      tp.paint(
        canvas,
        pos - Offset(tp.width / 2, tp.height / 2 - 2),
      );
    }

    // Bearing line to Kaaba — saffron (the brief uses Saffron for
    // "mark / noted" moments).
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
    // Tip marker — the Kaaba disc.
    final Offset tip = const Offset(0, -130);
    canvas.drawCircle(
      tip,
      18,
      Paint()..color = bg,
    );
    canvas.drawCircle(
      tip,
      18,
      Paint()
        ..color = highlight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.restore();

    // Centre dot.
    canvas.drawCircle(c, 4, Paint()..color = fg1);
  }

  @override
  bool shouldRepaint(covariant _CompassPainter old) => old.bearing != bearing;
}
