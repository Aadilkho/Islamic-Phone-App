import 'package:flutter/widgets.dart';

import '../data/database.dart';
import '../features/quran/quran_repository.dart';
import '../theme/theme_mode_controller.dart';
import 'habits_repository.dart';
import 'location_service.dart';
import 'notification_service.dart';
import 'onboarding_state.dart';
import 'prayer_settings_controller.dart';
import 'quran_audio_service.dart';

/// Tiny service locator, surfaced via [InheritedWidget] so any descendant
/// can grab `SakinaServices.of(context).db` without a 3rd-party DI library.
///
/// Kept deliberately small — the app has <10 services and we'd rather read
/// them as properties on one object than wire up get_it.
class SakinaServices {
  const SakinaServices({
    required this.db,
    required this.location,
    required this.prayerSettings,
    required this.habits,
    required this.themeMode,
    required this.quran,
    required this.notifications,
    required this.onboarding,
    required this.audio,
  });

  final SakinaDatabase db;
  final LocationService location;
  final PrayerSettingsController prayerSettings;
  final HabitsRepository habits;
  final ThemeModeController themeMode;
  final QuranRepository quran;
  final NotificationService notifications;
  final OnboardingState onboarding;
  final QuranAudioService audio;

  /// Async factory — opens the DB connection and constructs service
  /// singletons. Call once from `main()` before `runApp`.
  static Future<SakinaServices> init() async {
    final PrayerSettingsController prayerSettings =
        await PrayerSettingsController.load();
    final HabitsRepository habits = await HabitsRepository.load();
    final ThemeModeController themeMode = await ThemeModeController.load();
    final QuranRepository quran = await QuranRepository.load();
    final NotificationService notifications = await NotificationService.init();
    final OnboardingState onboarding = await OnboardingState.load();
    return SakinaServices(
      db: SakinaDatabase(),
      location: LocationService(),
      prayerSettings: prayerSettings,
      habits: habits,
      themeMode: themeMode,
      quran: quran,
      notifications: notifications,
      onboarding: onboarding,
      audio: QuranAudioService(),
    );
  }

  Future<void> dispose() async {
    await db.close();
    prayerSettings.dispose();
    habits.dispose();
    themeMode.dispose();
    quran.dispose();
    notifications.dispose();
    onboarding.dispose();
    audio.dispose();
  }

  /// Retrieve the service bundle from the widget tree. Throws if no
  /// [SakinaServicesScope] is found above — that indicates the widget was
  /// built outside `SakinaApp`.
  static SakinaServices of(BuildContext context) {
    final _SakinaServicesScope? scope = context
        .dependOnInheritedWidgetOfExactType<_SakinaServicesScope>();
    assert(scope != null, 'SakinaServices not found in widget tree');
    return scope!.services;
  }
}

/// Host the services at the root of the widget tree. Use this, not
/// `SakinaServices` directly, when wrapping your app.
class SakinaServicesScope extends StatelessWidget {
  const SakinaServicesScope({
    required this.services,
    required this.child,
    super.key,
  });

  final SakinaServices services;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _SakinaServicesScope(services: services, child: child);
  }
}

class _SakinaServicesScope extends InheritedWidget {
  const _SakinaServicesScope({
    required this.services,
    required super.child,
  });

  final SakinaServices services;

  @override
  bool updateShouldNotify(_SakinaServicesScope oldWidget) =>
      !identical(oldWidget.services, services);
}
