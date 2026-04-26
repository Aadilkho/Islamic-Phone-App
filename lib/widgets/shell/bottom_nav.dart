import 'dart:ui';

import 'package:flutter/material.dart';

import '../../theme/sakina_tokens.dart';
import '../../theme/tokens.dart';

/// The bottom tab bar — five tabs, Phosphor-style line icons, 82% white
/// overlay with a 20px backdrop blur.
///
/// Matches `Shell.jsx` → `SakinaBottomNav`. The design README specifies
/// that **this is the only place in the app** where backdrop blur is used.
/// Do not copy the pattern elsewhere.
class SakinaBottomNav extends StatelessWidget {
  const SakinaBottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelect,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;

  static const List<_Tab> _tabs = <_Tab>[
    _Tab(Icons.home_outlined, 'Home'),
    _Tab(Icons.explore_outlined, 'Qiblah'),
    _Tab(Icons.radio_button_unchecked, 'Tasbih'),
    _Tab(Icons.menu_book_outlined, 'Quran'),
    _Tab(Icons.bar_chart_outlined, 'Habits'),
  ];

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            RawTokens.sp3,
            RawTokens.sp2,
            RawTokens.sp3,
            RawTokens.sp6,
          ),
          decoration: BoxDecoration(
            color: s.bg.withValues(alpha: 0.82),
            border: Border(top: BorderSide(color: s.hairline, width: 1)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: <Widget>[
              for (int i = 0; i < _tabs.length; i++)
                _NavButton(
                  tab: _tabs[i],
                  isActive: i == currentIndex,
                  onTap: () => onSelect(i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tab {
  const _Tab(this.icon, this.label);
  final IconData icon;
  final String label;
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.tab,
    required this.isActive,
    required this.onTap,
  });

  final _Tab tab;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final Color fg = isActive ? s.fg1 : s.fg3;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(RawTokens.radiusSm),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: RawTokens.sp3,
          vertical: RawTokens.sp2,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(tab.icon, color: fg, size: 24),
            const SizedBox(height: 3),
            Text(
              tab.label,
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: 10,
                fontWeight:
                    isActive ? RawTokens.fwMedium : RawTokens.fwRegular,
                letterSpacing: 0.02 * 10,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
