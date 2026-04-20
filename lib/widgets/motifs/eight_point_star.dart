import 'package:flutter/material.dart';

/// The 8-point star used as the ayah marker in the Quran reader and
/// scattered across the UI (see `Motifs.jsx` → `EightPointStar`).
///
/// Drawn directly rather than loaded as SVG — it's small and shows up a
/// lot. The path is the overlap of two 45°-rotated squares, which is the
/// canonical square-aligned octagram from `design-system/chats/chat1.md`.
class EightPointStar extends StatelessWidget {
  const EightPointStar({
    super.key,
    this.size = 14,
    this.color,
    this.filled = false,
  });

  final double size;
  final Color? color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final Color stroke = color ?? DefaultTextStyle.of(context).style.color!;
    return CustomPaint(
      size: Size.square(size),
      painter: _EightPointStarPainter(color: stroke, filled: filled),
    );
  }
}

class _EightPointStarPainter extends CustomPainter {
  _EightPointStarPainter({required this.color, required this.filled});

  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    // Coordinates from Motifs.jsx → EightPointStar. viewBox is -10..10,
    // so we scale by (size / 20).
    final double s = size.width / 20.0;
    final double cx = size.width / 2;
    final double cy = size.height / 2;

    const List<Offset> pts = <Offset>[
      Offset(0, -9),
      Offset(1.9, -3.7),
      Offset(7.4, -3.7),
      Offset(3.7, 0),
      Offset(7.4, 3.7),
      Offset(1.9, 3.7),
      Offset(0, 9),
      Offset(-1.9, 3.7),
      Offset(-7.4, 3.7),
      Offset(-3.7, 0),
      Offset(-7.4, -3.7),
      Offset(-1.9, -3.7),
    ];

    final Path path = Path()..moveTo(cx + pts.first.dx * s, cy + pts.first.dy * s);
    for (final Offset p in pts.skip(1)) {
      path.lineTo(cx + p.dx * s, cy + p.dy * s);
    }
    path.close();

    final Paint paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..strokeJoin = StrokeJoin.round
      ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _EightPointStarPainter old) =>
      old.color != color || old.filled != filled;
}
