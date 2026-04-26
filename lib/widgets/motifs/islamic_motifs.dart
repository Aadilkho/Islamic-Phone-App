import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Shared Islamic ornaments — pure CustomPainter widgets, no SVG runtime.
///
/// Each motif here is a port of one component from the Sakīna design
/// bundle's `motifs.jsx`. Keeping them together makes it easy to scan
/// the catalog; if any one outgrows the file, split it out.

// ─── 16-point Shamsa rosette ─────────────────────────────────────────

/// Big focal rosette. Used behind the splash + Qiblah dial.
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
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint accentStroke = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.9
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint accentFill = Paint()
      ..color = accent.withValues(alpha: 0.7)
      ..style = PaintingStyle.fill;

    final double r = size.width / 2;
    // Scale relative to design's 240x240 viewBox.
    double s(double v) => v * (r / 120);

    // Outer ring petals (16 leaves).
    canvas.save();
    canvas.translate(c.dx, c.dy);
    for (int i = 0; i < 16; i++) {
      canvas.save();
      canvas.rotate(i * 22.5 * math.pi / 180);
      final Path petal = Path()
        ..moveTo(0, s(-110))
        ..cubicTo(s(4), s(-92), s(8), s(-80), 0, s(-66))
        ..cubicTo(s(-8), s(-80), s(-4), s(-92), 0, s(-110))
        ..close();
      canvas.drawPath(petal, stroke);
      canvas.restore();
    }
    canvas.restore();

    // Mid 16-point star (alternating r=80, r=50).
    final Path star = Path();
    for (int i = 0; i < 32; i++) {
      final double rr = i % 2 == 0 ? s(80) : s(50);
      final double a = i * math.pi / 16 - math.pi / 2;
      final Offset p = c + Offset(math.cos(a) * rr, math.sin(a) * rr);
      if (i == 0) {
        star.moveTo(p.dx, p.dy);
      } else {
        star.lineTo(p.dx, p.dy);
      }
    }
    star.close();
    canvas.drawPath(star, stroke);

    // Inner 8-point star — accent.
    final Path innerStar = Path()
      ..moveTo(c.dx + s(0), c.dy + s(-44))
      ..lineTo(c.dx + s(9), c.dy + s(-18))
      ..lineTo(c.dx + s(36), c.dy + s(-18))
      ..lineTo(c.dx + s(18), c.dy + s(0))
      ..lineTo(c.dx + s(36), c.dy + s(18))
      ..lineTo(c.dx + s(9), c.dy + s(18))
      ..lineTo(c.dx + s(0), c.dy + s(44))
      ..lineTo(c.dx + s(-9), c.dy + s(18))
      ..lineTo(c.dx + s(-36), c.dy + s(18))
      ..lineTo(c.dx + s(-18), c.dy + s(0))
      ..lineTo(c.dx + s(-36), c.dy + s(-18))
      ..lineTo(c.dx + s(-9), c.dy + s(-18))
      ..close();
    canvas.drawPath(innerStar, accentStroke);
    canvas.drawCircle(c, s(14), accentStroke);
    canvas.drawCircle(c, s(6), accentFill);

    // Outer rings.
    canvas.drawCircle(
      c,
      s(115),
      Paint()
        ..color = color.withValues(alpha: 0.4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
    canvas.drawCircle(
      c,
      s(118),
      Paint()
        ..color = color.withValues(alpha: 0.25)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
  }

  @override
  bool shouldRepaint(covariant _ShamsaPainter old) =>
      old.color != color || old.accent != accent;
}

// ─── Vine border (rumi/islimi) ───────────────────────────────────────

/// Repeating vine — used at top + bottom edges of the splash.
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
    // Top + bottom lines.
    canvas.drawLine(
      Offset(0, midY - 8),
      Offset(size.width, midY - 8),
      thin,
    );
    canvas.drawLine(
      Offset(0, midY + 8),
      Offset(size.width, midY + 8),
      thin,
    );

    // Repeating wave units, 28px wide, 40px stride.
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
      // Centre dot.
      canvas.drawCircle(
        Offset(x + 14, midY),
        1.2,
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VineBorderPainter old) => old.color != color;
}

// ─── Strap-weave rule with central diamond ───────────────────────────

/// Decorative horizontal rule — twin lines with diamond markers + a
/// central accent diamond. Used between header and content.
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

    // Two parallel lines (top + bottom strap), with a 100px central gap.
    final double cx = size.width / 2;
    final double y1 = size.height * 0.4;
    final double y2 = size.height * 0.75;
    final double gapHalf = 50;
    canvas.drawLine(Offset(0, y1), Offset(cx - gapHalf, y1), line);
    canvas.drawLine(Offset(cx + gapHalf, y1), Offset(size.width, y1), line);
    canvas.drawLine(Offset(0, y2), Offset(cx - gapHalf, y2), line);
    canvas.drawLine(Offset(cx + gapHalf, y2), Offset(size.width, y2), line);

    // Side diamond markers (small, color).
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

    // Central diamond — accent, slightly larger, with a small filled dot.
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

/// Illuminated manuscript corner — used on Quran header + Prayer card.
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
    // Working in 80x80 logical space; scale to actual.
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

    // Outer L.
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
    // Curved arabesque sweep.
    final Path sweep = Path()
      ..moveTo(4, 76)
      ..cubicTo(14, 52, 32, 40, 56, 32)
      ..cubicTo(66, 28, 72, 22, 76, 14);
    canvas.drawPath(sweep, primary);
    // Two small floral motifs.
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

    // Two small filled accent dots.
    canvas.drawCircle(
      const Offset(12, 58),
      1.4,
      Paint()..color = color,
    );
    canvas.drawCircle(
      const Offset(66, 16),
      1.4,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _TazhibCornerPainter old) =>
      old.color != color || old.secondary != secondary;
}

// ─── Jali lattice — pierced screen pattern ───────────────────────────

/// Repeating 8-point star + diamond lattice. Used as a faint background
/// inside the duʿāʾ + qiblah cards.
class JaliLattice extends StatelessWidget {
  const JaliLattice({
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
        painter: _JaliLatticePainter(color: color),
      ),
    );
  }
}

class _JaliLatticePainter extends CustomPainter {
  _JaliLatticePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Paint outer = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final Paint inner = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;
    final Paint corner = Paint()
      ..color = color.withValues(alpha: 0.4)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    const double cell = 48;
    final int cols = (size.width / cell).ceil() + 1;
    final int rows = (size.height / cell).ceil() + 1;
    for (int j = 0; j < rows; j++) {
      for (int i = 0; i < cols; i++) {
        final double ox = i * cell;
        final double oy = j * cell;
        // Outer 8-point.
        final Path outerStar = Path()
          ..moveTo(ox + 24, oy + 4)
          ..lineTo(ox + 30, oy + 18)
          ..lineTo(ox + 44, oy + 24)
          ..lineTo(ox + 30, oy + 30)
          ..lineTo(ox + 24, oy + 44)
          ..lineTo(ox + 18, oy + 30)
          ..lineTo(ox + 4, oy + 24)
          ..lineTo(ox + 18, oy + 18)
          ..close();
        canvas.drawPath(outerStar, outer);
        // Inner diamond.
        final Path innerStar = Path()
          ..moveTo(ox + 24, oy + 12)
          ..lineTo(ox + 28, oy + 20)
          ..lineTo(ox + 36, oy + 24)
          ..lineTo(ox + 28, oy + 28)
          ..lineTo(ox + 24, oy + 36)
          ..lineTo(ox + 20, oy + 28)
          ..lineTo(ox + 12, oy + 24)
          ..lineTo(ox + 20, oy + 20)
          ..close();
        canvas.drawPath(innerStar, inner);
        // Corner spurs.
        canvas.drawLine(
          Offset(ox, oy),
          Offset(ox + 8, oy + 8),
          corner,
        );
        canvas.drawLine(
          Offset(ox + cell, oy),
          Offset(ox + cell - 8, oy + 8),
          corner,
        );
        canvas.drawLine(
          Offset(ox, oy + cell),
          Offset(ox + 8, oy + cell - 8),
          corner,
        );
        canvas.drawLine(
          Offset(ox + cell, oy + cell),
          Offset(ox + cell - 8, oy + cell - 8),
          corner,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _JaliLatticePainter old) => old.color != color;
}

// ─── Crescent + small star ───────────────────────────────────────────

/// Calendar marker on Home — small crescent with a 5-point star.
class CrescentStar extends StatelessWidget {
  const CrescentStar({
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
        painter: _CrescentStarPainter(color: color),
      ),
    );
  }
}

class _CrescentStarPainter extends CustomPainter {
  _CrescentStarPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / 24;
    canvas.scale(scale, scale);
    final Paint stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // Crescent: outer arc - inner arc using even-odd.
    final Path crescent = Path()
      ..fillType = PathFillType.evenOdd
      ..addArc(const Rect.fromLTWH(2, 3, 18, 18), 0, 2 * math.pi)
      ..addArc(const Rect.fromLTWH(7, 5, 14, 14), 0, 2 * math.pi);
    canvas.drawPath(crescent, stroke);

    // Small 5-point star next to the crescent.
    final Path star = Path()
      ..moveTo(19, 12)
      ..lineTo(20, 14.5)
      ..lineTo(22.5, 15)
      ..lineTo(20.5, 16.5)
      ..lineTo(21, 19)
      ..lineTo(19, 17.5)
      ..lineTo(17, 19)
      ..lineTo(17.5, 16.5)
      ..lineTo(15.5, 15)
      ..lineTo(18, 14.5)
      ..close();
    canvas.drawPath(
      star,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9,
    );
  }

  @override
  bool shouldRepaint(covariant _CrescentStarPainter old) => old.color != color;
}
