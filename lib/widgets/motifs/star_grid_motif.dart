import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../theme/sakina_tokens.dart';

/// The 16-point girih / zellige star grid used behind the Tasbih button
/// and on the Splash. Rendered from `assets/motifs/motif-star-grid.svg`
/// which is lifted verbatim from `design-system/project/assets/`.
///
/// Never filled — the brief is emphatic that motifs are line-only.
class StarGridMotif extends StatelessWidget {
  const StarGridMotif({
    super.key,
    this.opacity = 0.22,
    this.color,
  });

  /// 0..1. Default matches the design prototype's `opacity: 0.22`.
  final double opacity;

  /// Defaults to `context.sakina.fg3` (Desert Rock) on light mode — the
  /// "distant plasterwork" colour the README calls out.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final Color stroke = color ?? context.sakina.fg3;
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: SvgPicture.asset(
          'assets/motifs/motif-star-grid.svg',
          colorFilter: ColorFilter.mode(stroke, BlendMode.srcIn),
          fit: BoxFit.cover,
        ),
      ),
    );
  }
}
