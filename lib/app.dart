import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'core/app_routes.dart';
import 'services/sakina_services.dart';
import 'theme/app_theme.dart';
import 'theme/theme_mode_controller.dart';
import 'widgets/shell/app_shell.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/qiblah_screen.dart';
import 'screens/tasbih_screen.dart';
import 'screens/quran_screen.dart';
import 'screens/quran_today_screen.dart';
import 'screens/habits_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/nearby_mosques_screen.dart';

class SakinaApp extends StatefulWidget {
  const SakinaApp({required this.services, super.key});

  final SakinaServices services;

  @override
  State<SakinaApp> createState() => _SakinaAppState();
}

class _SakinaAppState extends State<SakinaApp> {
  late final ThemeModeController _themeController;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _themeController = widget.services.themeMode;
    _router = _buildRouter();
  }

  GoRouter _buildRouter() {
    return GoRouter(
      // First launch routes through onboarding; subsequent launches go
      // straight to splash → home.
      initialLocation: widget.services.onboarding.completed
          ? AppRoutes.splash
          : AppRoutes.onboarding,
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.splash,
          builder: (BuildContext c, _) => const SplashScreen(),
        ),
        GoRoute(
          path: AppRoutes.onboarding,
          builder: (BuildContext c, _) => const OnboardingScreen(),
        ),
        GoRoute(
          path: AppRoutes.quranToday,
          builder: (BuildContext c, _) => const QuranTodayScreen(),
        ),
        GoRoute(
          path: AppRoutes.settings,
          builder: (BuildContext c, _) => const SettingsScreen(),
        ),
        GoRoute(
          path: AppRoutes.nearbyMosques,
          builder: (BuildContext c, _) => const NearbyMosquesScreen(),
        ),
        ShellRoute(
          builder: (BuildContext c, GoRouterState s, Widget child) =>
              AppShell(location: s.uri.path, child: child),
          routes: <RouteBase>[
            GoRoute(
              path: AppRoutes.home,
              builder: (_, __) => const HomeScreen(),
            ),
            GoRoute(
              path: AppRoutes.qiblah,
              builder: (_, __) => const QiblahScreen(),
            ),
            GoRoute(
              path: AppRoutes.tasbih,
              builder: (_, __) => const TasbihScreen(),
            ),
            GoRoute(
              path: AppRoutes.quran,
              builder: (_, __) => const QuranScreen(),
            ),
            GoRoute(
              path: AppRoutes.habits,
              builder: (_, __) => const HabitsScreen(),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SakinaServicesScope(
      services: widget.services,
      child: AnimatedBuilder(
        animation: _themeController,
        builder: (BuildContext context, _) {
          return MaterialApp.router(
            title: 'Sakīna',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: _themeController.materialMode,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const <Locale>[
              Locale('en'),
              Locale('ar'),
            ],
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
