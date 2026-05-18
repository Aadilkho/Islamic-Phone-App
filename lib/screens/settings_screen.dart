import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../features/nearby_mosques/mosque.dart';
import '../features/nearby_mosques/mosque_service.dart';
import '../features/prayer_times/prayer_times_service.dart';
import '../services/location_service.dart';
import '../services/onboarding_state.dart';
import '../services/notification_service.dart';
import '../services/prayer_settings_controller.dart';
import '../services/sakina_services.dart';
import '../theme/sakina_tokens.dart';
import '../theme/theme_mode_controller.dart';
import '../theme/tokens.dart';
import '../widgets/shell/sakina_top_bar.dart';

/// Single settings screen for the whole app.
///
/// - Theme: light / dark / system
/// - Prayer calculation: madhhab + method
/// - Notifications: six per-prayer toggles
/// - Location: cached coordinates + a "use my current location" button
/// - About: version, attribution, brief credits
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  UserLocation? _location;
  bool _refreshingLocation = false;
  String? _locationError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _location ??= null; // hint to read async on first frame
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final UserLocation? cached =
          await SakinaServices.of(context).location.cached();
      if (!mounted) return;
      if (cached != null && _location == null) {
        setState(() => _location = cached);
      }
    });
  }

  Future<void> _refreshLocationAndReschedule() async {
    setState(() {
      _refreshingLocation = true;
      _locationError = null;
    });
    final SakinaServices services = SakinaServices.of(context);
    try {
      final UserLocation fresh = await services.location.refresh();
      if (!mounted) return;
      setState(() => _location = fresh);
      await _reschedule();
    } on LocationUnavailable catch (e) {
      if (!mounted) return;
      setState(() => _locationError = e.reason);
    } finally {
      if (mounted) setState(() => _refreshingLocation = false);
    }
  }

  Future<void> _reschedule() async {
    final SakinaServices services = SakinaServices.of(context);
    if (_location == null) return;
    await services.notifications.reschedule(
      latitude: _location!.latitude,
      longitude: _location!.longitude,
      method: services.prayerSettings.method,
      madhhab: services.prayerSettings.madhhab,
      quranGoalMetToday: services.quran.goalMetOn(DateTime.now()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final SakinaServices services = SakinaServices.of(context);

    return Scaffold(
      backgroundColor: s.bg,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            SakinaTopBar(
              title: 'Settings',
              onBack: () => context.go('/home'),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  RawTokens.sp5,
                  RawTokens.sp4,
                  RawTokens.sp5,
                  120,
                ),
                children: <Widget>[
                  _SectionHeader(label: 'Theme'),
                  AnimatedBuilder(
                    animation: services.themeMode,
                    builder: (BuildContext context, _) {
                      return _ThemeRow(
                        controller: services.themeMode,
                      );
                    },
                  ),
                  const SizedBox(height: RawTokens.sp6),

                  _SectionHeader(label: 'Prayer calculation'),
                  AnimatedBuilder(
                    animation: services.prayerSettings,
                    builder: (BuildContext context, _) =>
                        _CalculationRow(
                      controller: services.prayerSettings,
                      onChanged: _reschedule,
                    ),
                  ),
                  const SizedBox(height: RawTokens.sp6),

                  _SectionHeader(label: 'Daily Quran goal'),
                  AnimatedBuilder(
                    animation: services.onboarding,
                    builder: (BuildContext context, _) =>
                        _GoalRow(onboarding: services.onboarding),
                  ),
                  const SizedBox(height: RawTokens.sp6),

                  _SectionHeader(label: 'Profile'),
                  AnimatedBuilder(
                    animation: services.onboarding,
                    builder: (BuildContext context, _) =>
                        _ProfileRow(onboarding: services.onboarding),
                  ),
                  const SizedBox(height: RawTokens.sp6),

                  if (services.onboarding.mosqueTrackingEnabled) ...<Widget>[
                    _SectionHeader(label: 'Mosque'),
                    AnimatedBuilder(
                      animation: services.onboarding,
                      builder: (BuildContext context, _) => _MosqueRow(
                        onboarding: services.onboarding,
                        location: services.location,
                      ),
                    ),
                    const SizedBox(height: RawTokens.sp6),
                  ],

                  _SectionHeader(label: 'Notifications'),
                  AnimatedBuilder(
                    animation: services.notifications,
                    builder: (BuildContext context, _) => _NotificationsBlock(
                      service: services.notifications,
                      onChanged: _reschedule,
                    ),
                  ),
                  const SizedBox(height: RawTokens.sp6),

                  _SectionHeader(label: 'Location'),
                  _LocationBlock(
                    location: _location,
                    error: _locationError,
                    refreshing: _refreshingLocation,
                    onRefresh: _refreshLocationAndReschedule,
                  ),
                  const SizedBox(height: RawTokens.sp6),

                  _SectionHeader(label: 'About'),
                  _AboutBlock(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: RawTokens.fontUi,
          fontSize: 11,
          color: s.fg3,
          letterSpacing: 0.06 * 11,
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Container(
      decoration: BoxDecoration(
        color: s.bgRaised,
        borderRadius: BorderRadius.circular(RawTokens.radiusMd),
        boxShadow: s.shadowWhisper,
      ),
      child: child,
    );
  }
}

class _ThemeRow extends StatelessWidget {
  const _ThemeRow({required this.controller});
  final ThemeModeController controller;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        children: <Widget>[
          for (final SakinaThemeMode m in SakinaThemeMode.values)
            RadioListTile<SakinaThemeMode>(
              dense: true,
              title: Text(_label(m)),
              value: m,
              groupValue: controller.mode,
              onChanged: (SakinaThemeMode? v) {
                if (v != null) controller.set(v);
              },
            ),
        ],
      ),
    );
  }

  static String _label(SakinaThemeMode m) => switch (m) {
        SakinaThemeMode.system => 'Match system',
        SakinaThemeMode.light => 'Light (cream)',
        SakinaThemeMode.dark => 'Dark (walnut)',
      };
}

class _CalculationRow extends StatelessWidget {
  const _CalculationRow({
    required this.controller,
    required this.onChanged,
  });
  final PrayerSettingsController controller;
  final Future<void> Function() onChanged;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return _Card(
      child: Column(
        children: <Widget>[
          ListTile(
            dense: true,
            title: const Text('Madhhab'),
            subtitle: Text(
              _madhhabLabel(controller.madhhab),
              style: TextStyle(color: s.fg3),
            ),
            trailing: Icon(Icons.chevron_right, color: s.fg3, size: 20),
            onTap: () async {
              final MadhhabSchool? picked = await _showRadioSheet<MadhhabSchool>(
                context,
                title: 'Madhhab',
                values: MadhhabSchool.values,
                current: controller.madhhab,
                label: _madhhabLabel,
              );
              if (picked != null) {
                await controller.setMadhhab(picked);
                await onChanged();
              }
            },
          ),
          Divider(height: 1, color: s.divider),
          ListTile(
            dense: true,
            title: const Text('Calculation method'),
            subtitle: Text(
              _methodLabel(controller.method),
              style: TextStyle(color: s.fg3),
            ),
            trailing: Icon(Icons.chevron_right, color: s.fg3, size: 20),
            onTap: () async {
              final CalculationMethod? picked =
                  await _showRadioSheet<CalculationMethod>(
                context,
                title: 'Calculation method',
                values: CalculationMethod.values,
                current: controller.method,
                label: _methodLabel,
              );
              if (picked != null) {
                await controller.setMethod(picked);
                await onChanged();
              }
            },
          ),
        ],
      ),
    );
  }

  static String _madhhabLabel(MadhhabSchool m) => switch (m) {
        MadhhabSchool.shafi => 'Shāfiʿī / Mālikī / Ḥanbalī',
        MadhhabSchool.hanafi => 'Ḥanafī',
      };

  static String _methodLabel(CalculationMethod m) => switch (m) {
        CalculationMethod.muslimWorldLeague => 'Muslim World League',
        CalculationMethod.egyptian => 'Egyptian',
        CalculationMethod.karachi => 'Karachi',
        CalculationMethod.ummAlQura => 'Umm al-Qurā',
        CalculationMethod.dubai => 'Dubai',
        CalculationMethod.qatar => 'Qatar',
        CalculationMethod.kuwait => 'Kuwait',
        CalculationMethod.moonsightingCommittee => 'Moonsighting Committee',
        CalculationMethod.singapore => 'Singapore',
        CalculationMethod.turkey => 'Türkiye',
        CalculationMethod.tehran => 'Tehran',
        CalculationMethod.northAmerica => 'North America (ISNA)',
      };
}

Future<T?> _showRadioSheet<T>(
  BuildContext context, {
  required String title,
  required List<T> values,
  required T current,
  required String Function(T) label,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Theme.of(context).scaffoldBackgroundColor,
    isScrollControlled: true,
    builder: (BuildContext context) {
      final SakinaTokens s = context.sakina;
      return SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              RawTokens.sp5,
              RawTokens.sp4,
              RawTokens.sp5,
              RawTokens.sp4,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: RawTokens.sp3),
                    decoration: BoxDecoration(
                      color: s.divider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: RawTokens.fontDisplay,
                    fontSize: RawTokens.fs22,
                    color: s.fg1,
                    letterSpacing: -0.015 * RawTokens.fs22,
                  ),
                ),
                const SizedBox(height: RawTokens.sp3),
                for (final T v in values)
                  RadioListTile<T>(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(label(v)),
                    value: v,
                    groupValue: current,
                    onChanged: (T? picked) =>
                        Navigator.of(context).pop(picked),
                  ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _NotificationsBlock extends StatefulWidget {
  const _NotificationsBlock({
    required this.service,
    required this.onChanged,
  });
  final NotificationService service;
  final Future<void> Function() onChanged;

  @override
  State<_NotificationsBlock> createState() => _NotificationsBlockState();
}

class _NotificationsBlockState extends State<_NotificationsBlock> {
  Future<void> _onToggle(String key, bool v) async {
    if (v) {
      await widget.service.requestPermission();
    }
    await widget.service.setEnabled(key, v);
    await widget.onChanged();
  }

  Future<void> _onQuranToggle(bool v) async {
    if (v) await widget.service.requestPermission();
    await widget.service.setQuranReminderEnabled(v);
    await widget.onChanged();
  }

  Future<void> _onConfirmToggle(bool v) async {
    if (v) await widget.service.requestPermission();
    await widget.service.setPrayerConfirmEnabled(v);
    await widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // ── Reading reminders ───────────────────────────────────────────
          SwitchListTile(
            dense: true,
            title: const Text('Daily Quran reminders'),
            subtitle: Text(
              'Reminders throughout the day until your goal is met',
              style: TextStyle(fontSize: 12, color: s.fg3),
            ),
            value: widget.service.isQuranReminderEnabled(),
            onChanged: _onQuranToggle,
          ),
          Divider(height: 1, color: s.divider),
          // ── Dhikr reminders ─────────────────────────────────────────────
          SwitchListTile(
            dense: true,
            title: const Text('Dhikr reminders'),
            subtitle: Text(
              'Post-prayer dhikr & check-in prompts 15 min after each salah',
              style: TextStyle(fontSize: 12, color: s.fg3),
            ),
            value: widget.service.isPrayerConfirmEnabled(),
            onChanged: _onConfirmToggle,
          ),
          Divider(height: 1, color: s.divider),
          // ── Prayer time alerts ──────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Text(
              'PRAYER TIME ALERTS',
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: 10,
                color: s.fg3,
                letterSpacing: 0.08 * 10,
              ),
            ),
          ),
          for (int i = 0; i < PrayerKey.all.length; i++) ...<Widget>[
            SwitchListTile(
              dense: true,
              title: Text(_label(PrayerKey.all[i])),
              value: widget.service.isEnabled(PrayerKey.all[i]),
              onChanged: (bool v) => _onToggle(PrayerKey.all[i], v),
            ),
            if (i < PrayerKey.all.length - 1)
              Divider(height: 1, color: s.divider),
          ],
        ],
      ),
    );
  }

  static String _label(String key) => switch (key) {
        PrayerKey.fajr => 'Fajr',
        PrayerKey.sunrise => 'Sunrise',
        PrayerKey.dhuhr => 'Ẓuhr',
        PrayerKey.asr => 'ʿAṣr',
        PrayerKey.maghrib => 'Maghrib',
        PrayerKey.isha => 'ʿIshāʾ',
        _ => key,
      };
}

class _LocationBlock extends StatelessWidget {
  const _LocationBlock({
    required this.location,
    required this.error,
    required this.refreshing,
    required this.onRefresh,
  });

  final UserLocation? location;
  final String? error;
  final bool refreshing;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final String body = error != null
        ? _errorText(error!)
        : location == null
            ? 'No location stored yet.'
            : '${_fmt(location!.latitude, 'N', 'S')}, '
                '${_fmt(location!.longitude, 'E', 'W')}';
    return _Card(
      child: Padding(
        padding: const EdgeInsets.all(RawTokens.sp4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(Icons.location_on_outlined, color: s.fg2, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    body,
                    style: TextStyle(
                      fontFamily: RawTokens.fontUi,
                      fontSize: RawTokens.fs14,
                      color: error != null ? s.warning : s.fg1,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: RawTokens.sp3),
            ElevatedButton.icon(
              icon: refreshing
                  ? SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: s.fg1,
                      ),
                    )
                  : const Icon(Icons.my_location, size: 16),
              label: Text(
                refreshing ? 'Locating…' : 'Use my current location',
              ),
              onPressed: refreshing ? null : onRefresh,
              style: ElevatedButton.styleFrom(
                backgroundColor: s.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(RawTokens.radiusSm),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _fmt(double v, String pos, String neg) {
    final String sign = v >= 0 ? pos : neg;
    return '${v.abs().toStringAsFixed(2)}°$sign';
  }

  static String _errorText(String reason) {
    return switch (reason) {
      'service_disabled' =>
        'Location services are off. Turn them on in your device settings.',
      'permission_denied' =>
        'Location permission denied. Tap the button to ask again.',
      'permission_denied_forever' =>
        'Location is permanently blocked. Enable it in app settings.',
      _ => 'Could not get a location fix.',
    };
  }
}

class _AboutBlock extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return _Card(
      child: Padding(
        padding: const EdgeInsets.all(RawTokens.sp4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Sakīna',
              style: TextStyle(
                fontFamily: RawTokens.fontDisplay,
                fontSize: RawTokens.fs22,
                color: s.fg1,
                letterSpacing: -0.015 * RawTokens.fs22,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Version 1.0 · privacy-first, no accounts, no telemetry',
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: 12,
                color: s.fg3,
              ),
            ),
            const SizedBox(height: RawTokens.sp3),
            _AttributionLine(label: 'Quran (Arabic)', value: 'Tanzil — public domain'),
            _AttributionLine(label: 'Translation', value: 'Saheeh International'),
            _AttributionLine(label: 'Prayer-time math', value: 'adhan_dart (Adhan)'),
            _AttributionLine(label: 'Compass', value: 'flutter_compass'),
          ],
        ),
      ),
    );
  }
}

class _AttributionLine extends StatelessWidget {
  const _AttributionLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: 11,
                color: s.fg3,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: 11,
                color: s.fg2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalRow extends StatefulWidget {
  const _GoalRow({required this.onboarding});
  final OnboardingState onboarding;

  @override
  State<_GoalRow> createState() => _GoalRowState();
}

class _GoalRowState extends State<_GoalRow> {
  late int _value = widget.onboarding.dailyAyatGoal;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return _Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          RawTokens.sp4,
          RawTokens.sp4,
          RawTokens.sp4,
          RawTokens.sp3,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Text(
                  'Āyāt per day',
                  style: TextStyle(
                    fontFamily: RawTokens.fontUi,
                    fontSize: RawTokens.fs14,
                    color: s.fg1,
                  ),
                ),
                Text(
                  '$_value',
                  style: TextStyle(
                    fontFamily: RawTokens.fontDisplay,
                    fontSize: 28,
                    color: s.fg1,
                    letterSpacing: -0.018 * 28,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
            Slider(
              min: 1,
              max: 50,
              divisions: 49,
              value: _value.toDouble(),
              onChanged: (double v) =>
                  setState(() => _value = v.round()),
              onChangeEnd: (double v) =>
                  widget.onboarding.setDailyAyatGoal(v.round()),
              activeColor: s.accent,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileRow extends StatelessWidget {
  const _ProfileRow({required this.onboarding});
  final OnboardingState onboarding;

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        children: <Widget>[
          for (final UserSex v in UserSex.values)
            RadioListTile<UserSex>(
              dense: true,
              title: Text(_label(v)),
              value: v,
              groupValue: onboarding.userSex,
              onChanged: (UserSex? picked) {
                if (picked != null) onboarding.setUserSex(picked);
              },
            ),
        ],
      ),
    );
  }

  static String _label(UserSex v) => switch (v) {
        UserSex.male => 'I am male',
        UserSex.female => 'I am female',
        UserSex.preferNotToSay => 'Prefer not to say',
      };
}

class _MosqueRow extends StatefulWidget {
  const _MosqueRow({
    required this.onboarding,
    required this.location,
  });
  final OnboardingState onboarding;
  final LocationService location;

  @override
  State<_MosqueRow> createState() => _MosqueRowState();
}

class _MosqueRowState extends State<_MosqueRow> {
  String? _error;

  Future<void> _findMosque() async {
    setState(() => _error = null);
    final UserLocation? loc = await widget.location.cached();
    if (!mounted) return;
    if (loc == null) {
      setState(() => _error = 'no_location');
      return;
    }
    final Mosque? picked = await showModalBottomSheet<Mosque>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      builder: (_) => _MosquePickerSheet(
        latitude: loc.latitude,
        longitude: loc.longitude,
      ),
    );
    if (picked != null && mounted) {
      await widget.onboarding.setHomeMosque(picked.lat, picked.lng);
    }
  }

  Future<void> _clear() async {
    await widget.onboarding.setHomeMosque(null, null);
  }

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final ({double lat, double lng})? pin = widget.onboarding.homeMosque;
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          // ── Auto-detect toggle ──────────────────────────────────────
          SwitchListTile(
            dense: true,
            title: Text(
              'Auto-detect mosque visits',
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: RawTokens.fs14,
                color: s.fg1,
              ),
            ),
            subtitle: Text(
              'Detects arrival at your mosque during prayer time',
              style: TextStyle(fontSize: 12, color: s.fg3),
            ),
            value: widget.onboarding.mosqueAutoDetectEnabled,
            onChanged: (bool v) => widget.onboarding.setMosqueAutoDetect(v),
          ),
          Divider(height: 1, color: s.divider),
          // ── Current pin ─────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(
              RawTokens.sp4,
              RawTokens.sp3,
              RawTokens.sp4,
              RawTokens.sp3,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(Icons.place_outlined, color: s.fg2, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        pin == null
                            ? 'No mosque pinned yet.'
                            : 'Pinned: '
                                '${pin.lat.toStringAsFixed(4)}°N, '
                                '${pin.lng.toStringAsFixed(4)}°E',
                        style: TextStyle(
                          fontFamily: RawTokens.fontUi,
                          fontSize: RawTokens.fs14,
                          color: s.fg1,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_error != null) ...<Widget>[
                  const SizedBox(height: 6),
                  Text(
                    _error == 'no_location'
                        ? 'Location not available — go to Location and update it first.'
                        : "Couldn't load nearby mosques.",
                    style: TextStyle(
                      fontFamily: RawTokens.fontUi,
                      fontSize: 12,
                      color: s.warning,
                    ),
                  ),
                ],
                const SizedBox(height: RawTokens.sp3),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.mosque_outlined, size: 16),
                        label: Text(
                          pin == null
                              ? 'Find nearby mosque'
                              : 'Change mosque',
                        ),
                        onPressed: _findMosque,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: s.accent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(RawTokens.radiusSm),
                          ),
                        ),
                      ),
                    ),
                    if (pin != null) ...<Widget>[
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: _clear,
                        child: const Text('Clear'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Mosque picker bottom sheet (shared with Settings) ─────────────────

class _MosquePickerSheet extends StatefulWidget {
  const _MosquePickerSheet({
    required this.latitude,
    required this.longitude,
  });

  final double latitude;
  final double longitude;

  @override
  State<_MosquePickerSheet> createState() => _MosquePickerSheetState();
}

class _MosquePickerSheetState extends State<_MosquePickerSheet> {
  final MosqueService _svc = MosqueService();
  final TextEditingController _search = TextEditingController();

  List<Mosque> _all = <Mosque>[];
  List<Mosque> _displayed = <Mosque>[];
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _search.addListener(_filter);
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _svc.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final List<Mosque> mosques = await _svc.fetchNearby(
        latitude: widget.latitude,
        longitude: widget.longitude,
        radiusMeters: 5000,
      );
      if (!mounted) return;
      setState(() {
        _all = mosques;
        _displayed = mosques.take(5).toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _filter() {
    final String q = _search.text.toLowerCase().trim();
    setState(() {
      _displayed = q.isEmpty
          ? _all.take(5).toList()
          : _all
              .where(
                (Mosque m) =>
                    m.name.toLowerCase().contains(q) ||
                    (m.address?.toLowerCase().contains(q) ?? false),
              )
              .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (BuildContext context, ScrollController scroll) {
        return Column(
          children: <Widget>[
            // Sheet handle
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: s.divider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                RawTokens.sp5,
                0,
                RawTokens.sp5,
                RawTokens.sp3,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Choose your mosque',
                    style: TextStyle(
                      fontFamily: RawTokens.fontDisplay,
                      fontSize: RawTokens.fs22,
                      color: s.fg1,
                      letterSpacing: -0.015 * RawTokens.fs22,
                    ),
                  ),
                  const SizedBox(height: RawTokens.sp3),
                  TextField(
                    controller: _search,
                    decoration: InputDecoration(
                      hintText: 'Search by name…',
                      hintStyle: TextStyle(
                        fontFamily: RawTokens.fontUi,
                        fontSize: RawTokens.fs14,
                        color: s.fg3,
                      ),
                      prefixIcon: Icon(Icons.search, size: 18, color: s.fg3),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      isDense: true,
                      filled: true,
                      fillColor: s.bgRaised,
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(RawTokens.radiusMd),
                        borderSide: BorderSide(color: s.divider),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(RawTokens.radiusMd),
                        borderSide: BorderSide(color: s.divider),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(RawTokens.radiusMd),
                        borderSide: BorderSide(color: s.accent),
                      ),
                    ),
                    style: TextStyle(
                      fontFamily: RawTokens.fontUi,
                      fontSize: RawTokens.fs14,
                      color: s.fg1,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: _loading
                  ? Center(
                      child: CircularProgressIndicator(
                        color: s.accent,
                        strokeWidth: 2,
                      ),
                    )
                  : _error != null
                      ? Padding(
                          padding: const EdgeInsets.all(RawTokens.sp5),
                          child: Column(
                            children: <Widget>[
                              Text(
                                "Couldn't load nearby mosques.",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: RawTokens.fontUi,
                                  fontSize: 13,
                                  color: s.warning,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _error!,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: RawTokens.fontUi,
                                  fontSize: 10,
                                  color: s.fg3,
                                ),
                              ),
                              TextButton(
                                onPressed: _load,
                                child: const Text('Try again'),
                              ),
                            ],
                          ),
                        )
                      : _displayed.isEmpty
                          ? Padding(
                              padding:
                                  const EdgeInsets.all(RawTokens.sp5),
                              child: Text(
                                'No mosques found nearby.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontFamily: RawTokens.fontUi,
                                  fontSize: 13,
                                  color: s.fg3,
                                ),
                              ),
                            )
                          : ListView.separated(
                              controller: scroll,
                              padding: const EdgeInsets.fromLTRB(
                                RawTokens.sp5,
                                0,
                                RawTokens.sp5,
                                RawTokens.sp6,
                              ),
                              itemCount: _displayed.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 8),
                              itemBuilder: (BuildContext context, int i) {
                                final Mosque m = _displayed[i];
                                return _MosqueTile(
                                  mosque: m,
                                  onTap: () =>
                                      Navigator.of(context).pop(m),
                                );
                              },
                            ),
            ),
          ],
        );
      },
    );
  }
}

class _MosqueTile extends StatelessWidget {
  const _MosqueTile({required this.mosque, required this.onTap});
  final Mosque mosque;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(RawTokens.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: RawTokens.sp3,
          vertical: RawTokens.sp2,
        ),
        decoration: BoxDecoration(
          color: s.bgRaised,
          borderRadius: BorderRadius.circular(RawTokens.radiusMd),
          border: Border.all(color: s.divider),
        ),
        child: Row(
          children: <Widget>[
            Icon(Icons.mosque_outlined, size: 18, color: s.fg3),
            const SizedBox(width: RawTokens.sp3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    mosque.name,
                    style: TextStyle(
                      fontFamily: RawTokens.fontUi,
                      fontSize: RawTokens.fs14,
                      color: s.fg1,
                    ),
                  ),
                  if (mosque.address != null)
                    Text(
                      mosque.address!,
                      style: TextStyle(
                        fontFamily: RawTokens.fontUi,
                        fontSize: 11,
                        color: s.fg3,
                      ),
                    ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, size: 18, color: s.fg3),
          ],
        ),
      ),
    );
  }
}
