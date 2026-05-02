import 'package:flutter/material.dart';

import '../../theme/sakina_tokens.dart';
import '../../theme/tokens.dart';

/// The minimal top bar shown on sub-screens (Tasbih, Qiblah, Quran).
///
/// The Home and Habits screens build their own larger headers — they
/// have more to say (greeting, Hijri date, month name). Everywhere else,
/// this bar is enough: a back affordance, a centred serif title, one
/// trailing icon slot, and an optional one-line subtitle (e.g. the
/// dhikr's English meaning on the Tasbih screen).
class SakinaTopBar extends StatelessWidget {
  const SakinaTopBar({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final bool hasSubtitle = subtitle != null && subtitle!.isNotEmpty;
    return Container(
      height: hasSubtitle ? 64 : 52,
      padding: const EdgeInsets.symmetric(horizontal: RawTokens.sp4),
      decoration: BoxDecoration(
        color: s.bg,
        border: Border(bottom: BorderSide(color: s.hairline, width: 1)),
      ),
      // Stack keeps the title absolutely centred regardless of how wide the
    // trailing widget is (e.g. two icon buttons on the Qiblah screen).
    child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          // Title — always centred over the full bar width.
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: RawTokens.fontDisplay,
                    fontSize: RawTokens.fs18,
                    color: s.fg1,
                    letterSpacing: -0.01 * RawTokens.fs18,
                  ),
                ),
                if (hasSubtitle) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontFamily: RawTokens.fontUi,
                      fontSize: 11,
                      color: s.fg3,
                      letterSpacing: 0.02 * 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          // Back button — left edge.
          if (onBack != null)
            Align(
              alignment: Alignment.centerLeft,
              child: SizedBox(
                width: 40,
                child: IconButton(
                  onPressed: onBack,
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(Icons.arrow_back, color: s.fg1, size: 22),
                ),
              ),
            ),
          // Trailing widget — right edge, unconstrained width.
          if (trailing != null)
            Align(
              alignment: Alignment.centerRight,
              child: trailing,
            ),
        ],
      ),
    );
  }
}
