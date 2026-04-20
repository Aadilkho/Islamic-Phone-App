import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_routes.dart';
import '../../theme/sakina_tokens.dart';
import 'bottom_nav.dart';

/// Wraps the five tabbed screens (Home / Qiblah / Tasbih / Quran / Habits)
/// with a shared bottom-nav bar. Splash is outside this shell and has its
/// own chrome.
///
/// The top bar lives *inside* each screen, not here — the design gives
/// each screen a subtly different header (greeting on Home, compact title
/// on Tasbih, surah + juz on Quran), and a one-size-fits-all AppBar would
/// violate that.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child, required this.location});

  final Widget child;
  final String location;

  static const Map<String, int> _locationToIndex = <String, int>{
    AppRoutes.home: 0,
    AppRoutes.qiblah: 1,
    AppRoutes.tasbih: 2,
    AppRoutes.quran: 3,
    AppRoutes.habits: 4,
  };

  static const List<String> _indexToLocation = <String>[
    AppRoutes.home,
    AppRoutes.qiblah,
    AppRoutes.tasbih,
    AppRoutes.quran,
    AppRoutes.habits,
  ];

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final int currentIndex = _locationToIndex[location] ?? 0;

    return Scaffold(
      backgroundColor: s.bg,
      extendBody: true, // so the blurred nav can sit over the content
      body: child,
      bottomNavigationBar: SakinaBottomNav(
        currentIndex: currentIndex,
        onSelect: (int i) => context.go(_indexToLocation[i]),
      ),
    );
  }
}
