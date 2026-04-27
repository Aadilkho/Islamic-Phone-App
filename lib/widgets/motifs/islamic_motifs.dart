import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Shared Islamic ornaments — pure CustomPainter widgets, no SVG runtime.
///
/// Rule for this catalog: **interlocking polygons, not stars.** The
/// classic Islamic geometric grammar is built from rhombi, pentagons,
/// hexagons and decagons that tessellate into a "rosette". They read
/// as star-shaped from a distance but every line is a polygon edge.
/// We avoid solid 5- or 6-point star icons entirely.

// ─── Shamsa (girih rosette, no inner star) ───────────────────────────

/// Big focal medallion. Built from concentric rings of polygons —
/// 16 outer leaf petals, 16 mid-ring rhombi, 8 inner trapezoids, and a
/// central octagon. No inner 8-point star; no hexagram-like overlap.
class Shamsa extends StatelessWidget {
  const Shamsa({
    super.key,
    this.size = 240,
    required this.color,
    required this.accent,
    this.opacity = 0.55,
  });

  final double size;
  final Color color;
  final Color accent;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _ShamsaPainter(color: color, accent: accent),
        ),
      ),
    );
  }
}

class _ShamsaPainter extends CustomPainter {
  _ShamsaPainter({required this.color, required this.accent});
  final Color color;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final Offset c = size.center(Offset.zero);
    final double r = size.width / 2;

    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint strokeAccent = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint fillAccent = Paint()
      ..color = accent.withValues(alpha: 0.55)
      ..style = PaintingStyle.fill;

    canvas.save();
    canvas.translate(c.dx, c.dy);

    // Far-outer thin ring (decorative).
    canvas.drawCircle(
      Offset.zero,
      r * 0.97,
      Paint()
        ..color = color.withValues(alpha: 0.30)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7,
    );
    canvas.drawCircle(
      Offset.zero,
      r * 0.92,
      Paint()
        ..color = color.withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );

    // 16 outer leaf petals — slim almond curves arranged radially.
    for (int i = 0; i < 16; i++) {
      canvas.save();
      canvas.rotate(i * math.pi / 8);
      final Path petal = Path()
        ..moveTo(0, -r * 0.92)
        ..quadraticBezierTo(r * 0.05, -r * 0.78, 0, -r * 0.66)
        ..quadraticBezierTo(-r * 0.05, -r * 0.78, 0, -r * 0.92);
      canvas.drawPath(petal, stroke);
      canvas.restore();
    }

    // Mid-ring guide circle.
    canvas.drawCircle(
      Offset.zero,
      r * 0.66,
      Paint()
        ..color = color.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7,
    );
    canvas.drawCircle(
      Offset.zero,
      r * 0.40,
      Paint()
        ..color = color.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7,
    );

    // Mid-ring rhombi: 16 thin diamonds laid radially between the
    // outer petals and the middle circle.
    for (int i = 0; i < 16; i++) {
      canvas.save();
      canvas.rotate(i * math.pi / 8);
      final Path diamond = Path()
        ..moveTo(0, -r * 0.62)
        ..lineTo(r * 0.06, -r * 0.53)
        ..lineTo(0, -r * 0.44)
        ..lineTo(-r * 0.06, -r * 0.53)
        ..close();
      canvas.drawPath(diamond, stroke);
      canvas.restore();
    }

    // Inner trapezoids: 8 wedges between the mid circle and the
    // central octagon. Form an 8-fold rosette without ever drawing a
    // star outline.
    for (int i = 0; i < 8; i++) {
      canvas.save();
      canvas.rotate(i * math.pi / 4 + math.pi / 8);
      final Path trap = Path()
        ..moveTo(-r * 0.06, -r * 0.40)
        ..lineTo(r * 0.06, -r * 0.40)
        ..lineTo(r * 0.10, -r * 0.20)
        ..lineTo(-r * 0.10, -r * 0.20)
        ..close();
      canvas.drawPath(trap, stroke);
      canvas.restore();
    }

    // Central octagon.
    final Path octagon = Path();
    for (int i = 0; i < 8; i++) {
      final double a = i * math.pi / 4 - math.pi / 8;
      final Offset p = Offset(math.cos(a) * r * 0.18, math.sin(a) * r * 0.18);
      if (i == 0) {
        octagon.moveTo(p.dx, p.dy);
      } else {
        octagon.lineTo(p.dx, p.dy);
      }
    }
    octagon.close();
    canvas.drawPath(octagon, strokeAccent);

    // Tiny accent dot at the very centre — the only solid mark.
    canvas.drawCircle(Offset.zero, 2.5, fillAccent);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ShamsaPainter old) =>
      old.color != color || old.accent != accent;
}

// ─── Vine border (rumi/islimi) ───────────────────────────────────────

/// Repeating vine — used at top + bottom edges of the splash. No stars
/// or asterisks; just curving stems with small terminal dots.
class VineBorder extends StatelessWidget {
  const VineBorder({
    super.key,
    this.height = 22,
    required this.color,
    this.opacity = 0.55,
    this.flip = false,
  });

  final double height;
  final Color color;
  final double opacity;
  final bool flip;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Transform.scale(
        scaleY: flip ? -1 : 1,
        child: SizedBox(
          height: height,
          child: CustomPaint(
            size: Size.infinite,
            painter: _VineBorderPainter(color: color),
          ),
        ),
      ),
    );
  }
}

class _VineBorderPainter extends CustomPainter {
  _VineBorderPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint thin = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.5;

    final double midY = size.height / 2;
    canvas.drawLine(
        Offset(0, midY - 8), Offset(size.width, midY - 8), thin);
    canvas.drawLine(
        Offset(0, midY + 8), Offset(size.width, midY + 8), thin);

    final int units = (size.width / 40).ceil();
    for (int i = 0; i < units; i++) {
      final double x = i * 40.0;
      final Path top = Path()
        ..moveTo(x, midY - 5)
        ..cubicTo(x + 6, midY - 3, x + 10, midY + 3, x + 14, midY + 5)
        ..cubicTo(x + 18, midY + 3, x + 22, midY - 3, x + 28, midY - 5);
      canvas.drawPath(top, stroke);
      final Path bottom = Path()
        ..moveTo(x, midY + 5)
        ..cubicTo(x + 6, midY + 3, x + 10, midY - 3, x + 14, midY - 5)
        ..cubicTo(x + 18, midY - 3, x + 22, midY + 3, x + 28, midY + 5);
      canvas.drawPath(
        bottom,
        Paint()
          ..color = color.withValues(alpha: 0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.7
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
          Offset(x + 14, midY), 1.2, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _VineBorderPainter old) =>
      old.color != color;
}

// ─── Strap-weave rule with central diamond ───────────────────────────

/// Decorative horizontal rule — twin lines + a central accent diamond.
class StrapRule extends StatelessWidget {
  const StrapRule({
    super.key,
    this.height = 18,
    required this.color,
    required this.accent,
    this.opacity = 0.6,
  });

  final double height;
  final Color color;
  final Color accent;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: SizedBox(
        height: height,
        child: CustomPaint(
          size: Size.infinite,
          painter: _StrapRulePainter(color: color, accent: accent),
        ),
      ),
    );
  }
}

class _StrapRulePainter extends CustomPainter {
  _StrapRulePainter({required this.color, required this.accent});
  final Color color;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint line = Paint()
      ..color = color
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final double cx = size.width / 2;
    final double y1 = size.height * 0.4;
    final double y2 = size.height * 0.75;
    const double gapHalf = 50;
    canvas.drawLine(Offset(0, y1), Offset(cx - gapHalf, y1), line);
    canvas.drawLine(Offset(cx + gapHalf, y1), Offset(size.width, y1), line);
    canvas.drawLine(Offset(0, y2), Offset(cx - gapHalf, y2), line);
    canvas.drawLine(Offset(cx + gapHalf, y2), Offset(size.width, y2), line);

    void diamond(Offset o, double r, Paint p) {
      final Path d = Path()
        ..moveTo(o.dx, o.dy - r)
        ..lineTo(o.dx + r * 0.4, o.dy)
        ..lineTo(o.dx, o.dy + r)
        ..lineTo(o.dx - r * 0.4, o.dy)
        ..close();
      canvas.drawPath(d, p);
    }

    final Paint sideDiamond = Paint()
      ..color = color
      ..strokeWidth = 0.8
      ..style = PaintingStyle.stroke;
    diamond(Offset(cx - 40, size.height / 2), 5, sideDiamond);
    diamond(Offset(cx + 40, size.height / 2), 5, sideDiamond);

    final Paint accentStroke = Paint()
      ..color = accent
      ..strokeWidth = 0.9
      ..style = PaintingStyle.stroke;
    diamond(Offset(cx, size.height / 2), 8, accentStroke);
    canvas.drawCircle(
      Offset(cx, size.height / 2),
      2,
      Paint()..color = accent.withValues(alpha: 0.85),
    );
  }

  @override
  bool shouldRepaint(covariant _StrapRulePainter old) =>
      old.color != color || old.accent != accent;
}

// ─── Tazhib corner ───────────────────────────────────────────────────

/// Illuminated manuscript corner.
class TazhibCorner extends StatelessWidget {
  const TazhibCorner({
    super.key,
    this.size = 70,
    required this.color,
    required this.secondary,
  });

  final double size;
  final Color color;
  final Color secondary;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _TazhibCornerPainter(color: color, secondary: secondary),
      ),
    );
  }
}

class _TazhibCornerPainter extends CustomPainter {
  _TazhibCornerPainter({required this.color, required this.secondary});
  final Color color;
  final Color secondary;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 80, size.height / 80);

    final Paint primary = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint primaryFaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint sec = Paint()
      ..color = secondary.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final Path outer = Path()
      ..moveTo(2, 76)
      ..lineTo(2, 10)
      ..quadraticBezierTo(2, 4, 8, 4)
      ..lineTo(76, 4);
    canvas.drawPath(outer, primaryFaint);
    final Path inner = Path()
      ..moveTo(6, 76)
      ..lineTo(6, 14)
      ..quadraticBezierTo(6, 8, 12, 8)
      ..lineTo(76, 8);
    canvas.drawPath(inner, sec);
    final Path sweep = Path()
      ..moveTo(4, 76)
      ..cubicTo(14, 52, 32, 40, 56, 32)
      ..cubicTo(66, 28, 72, 22, 76, 14);
    canvas.drawPath(sweep, primary);
    canvas.save();
    canvas.translate(22, 56);
    canvas.rotate(-math.pi / 4);
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..cubicTo(-3, -6, -10, -7, -14, -3)
        ..cubicTo(-17, 0, -15, 4, -11, 5)
        ..cubicTo(-7, 6, -4, 3, -3, 0),
      primary,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..cubicTo(3, -6, 10, -7, 14, -3)
        ..cubicTo(17, 0, 15, 4, 11, 5)
        ..cubicTo(7, 6, 4, 3, 3, 0),
      primary,
    );
    canvas.drawLine(const Offset(0, 0), const Offset(0, -10), primary);
    canvas.restore();

    canvas.save();
    canvas.translate(50, 28);
    canvas.rotate(-20 * math.pi / 180);
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..cubicTo(-2, -4, -7, -5, -10, -2)
        ..cubicTo(-12, 1, -10, 4, -7, 4)
        ..cubicTo(-5, 4, -3, 2, -2, 0),
      primary,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 0)
        ..cubicTo(2, -4, 7, -5, 10, -2)
        ..cubicTo(12, 1, 10, 4, 7, 4)
        ..cubicTo(5, 4, 3, 2, 2, 0),
      primary,
    );
    canvas.drawLine(const Offset(0, 0), const Offset(0, -7), primary);
    canvas.restore();

    canvas.drawCircle(const Offset(12, 58), 1.4, Paint()..color = color);
    canvas.drawCircle(const Offset(66, 16), 1.4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _TazhibCornerPainter old) =>
      old.color != color || old.secondary != secondary;
}

// ─── Girih lattice — interlocking polygon screen ─────────────────────

/// Replaces the older star-heavy jali with a girih-style strapwork
/// pattern: octagons interlaced with diamonds, no embedded star icons.
/// Used as a faint background fill on cards.
class GirihLattice extends StatelessWidget {
  const GirihLattice({
    super.key,
    required this.color,
    this.opacity = 0.18,
  });

  final Color color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: CustomPaint(
        size: Size.infinite,
        painter: _GirihLatticePainter(color: color),
      ),
    );
  }
}

class _GirihLatticePainter extends CustomPainter {
  _GirihLatticePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint thin = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7;

    const double cell = 56;
    final int cols = (size.width / cell).ceil() + 1;
    final int rows = (size.height / cell).ceil() + 1;

    for (int j = 0; j < rows; j++) {
      for (int i = 0; i < cols; i++) {
        final double ox = i * cell;
        final double oy = j * cell;
        // Octagon centred in each cell.
        final Path oct = Path();
        for (int k = 0; k < 8; k++) {
          final double a = k * math.pi / 4 - math.pi / 8;
          final double x = ox + cell / 2 + math.cos(a) * cell * 0.30;
          final double y = oy + cell / 2 + math.sin(a) * cell * 0.30;
          if (k == 0) {
            oct.moveTo(x, y);
          } else {
            oct.lineTo(x, y);
          }
        }
        oct.close();
        canvas.drawPath(oct, stroke);

        // Four diamonds joining adjacent octagons (NE, SE, SW, NW
        // directions). Drawn only on the right + bottom of each cell
        // so they don't double up.
        final double cx = ox + cell / 2;
        final double cy = oy + cell / 2;
        // Right diamond.
        final Path right = Path()
          ..moveTo(cx + cell * 0.30, cy)
          ..lineTo(cx + cell * 0.50, cy - cell * 0.18)
          ..lineTo(cx + cell * 0.70, cy)
          ..lineTo(cx + cell * 0.50, cy + cell * 0.18)
          ..close();
        canvas.drawPath(right, thin);
        // Down diamond.
        final Path down = Path()
          ..moveTo(cx, cy + cell * 0.30)
          ..lineTo(cx + cell * 0.18, cy + cell * 0.50)
          ..lineTo(cx, cy + cell * 0.70)
          ..lineTo(cx - cell * 0.18, cy + cell * 0.50)
          ..close();
        canvas.drawPath(down, thin);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _GirihLatticePainter old) =>
      old.color != color;
}

// ─── Crescent (no inner star) ────────────────────────────────────────

/// Calendar marker — a single waning crescent. The earlier 5-point
/// star companion has been dropped to keep the iconography purely
/// Islamic.
class Crescent extends StatelessWidget {
  const Crescent({
    super.key,
    this.size = 22,
    required this.color,
  });

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _CrescentPainter(color: color),
      ),
    );
  }
}

class _CrescentPainter extends CustomPainter {
  _CrescentPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / 24;
    canvas.scale(scale, scale);
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // Crescent: outer disc minus offset disc, even-odd fill rule.
    final Path crescent = Path()
      ..fillType = PathFillType.evenOdd
      ..addArc(const Rect.fromLTWH(2, 3, 18, 18), 0, 2 * math.pi)
      ..addArc(const Rect.fromLTWH(7, 5, 14, 14), 0, 2 * math.pi);
    canvas.drawPath(crescent, stroke);
  }

  @override
  bool shouldRepaint(covariant _CrescentPainter old) => old.color != color;
}

/// Backwards-compatible alias for the old `CrescentStar` import path.
/// Renders the same as [Crescent] (no inner star).
typedef CrescentStar = Crescent;

// ─── Tiny diamond — used as a delicate accent marker ─────────────────

/// Small filled diamond, used wherever the old standalone star icon
/// was acting as a decorative accent (e.g. above the splash wordmark).
class AccentDiamond extends StatelessWidget {
  const AccentDiamond({super.key, this.size = 12, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _AccentDiamondPainter(color: color)),
    );
  }
}

class _AccentDiamondPainter extends CustomPainter {
  _AccentDiamondPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Path d = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(size.width / 2, size.height)
      ..lineTo(0, size.height / 2)
      ..close();
    canvas.drawPath(d, Paint()..color = color);
    canvas.drawPath(
      d,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _AccentDiamondPainter old) =>
      old.color != color;
}
