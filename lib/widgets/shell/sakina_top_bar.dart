import 'package:flutter/material.dart';

import '../../theme/sakina_tokens.dart';
import '../../theme/tokens.dart';

/// The minimal top bar shown on sub-screens (Tasbih, Qiblah, Quran).
/// Mirrors `Shell.jsx` → `SakinaTopBar`.
///
/// The Home and Habits screens build their own larger headers — they
/// have more to say (greeting, Hijri date, month name). Everywhere else,
/// this bar is enough: a back affordance, a centred serif title, one
/// trailing icon slot.
class SakinaTopBar extends StatelessWidget {
  const SakinaTopBar({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: RawTokens.sp4),
      decoration: BoxDecoration(
        color: s.bg,
        border: Border(bottom: BorderSide(color: s.hairline, width: 1)),
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 40,
            child: onBack != null
                ? IconButton(
                    onPressed: onBack,
                    padding: EdgeInsets.zero,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.arrow_back, color: s.fg1, size: 22),
                  )
                : null,
          ),
          Expanded(
            child: Center(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: RawTokens.fontDisplay,
                  fontSize: RawTokens.fs18,
                  color: s.fg1,
                  letterSpacing: -0.01 * RawTokens.fs18,
                ),
              ),
            ),
          ),
          SizedBox(
            width: 40,
            child: Align(alignment: Alignment.centerRight, child: trailing),
          ),
        ],
      ),
    );
  }
}
