import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../core/app_routes.dart';
import '../core/branding.dart';
import '../features/prayer_times/prayer_times_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/onboarding_state.dart';
import '../services/prayer_settings_controller.dart';
import '../services/sakina_services.dart';
import '../theme/sakina_tokens.dart';
import '../theme/tokens.dart';
import '../widgets/motifs/islamic_motifs.dart';

/// First-launch flow. Captures the data the rest of the app needs to
/// gate features:
/// - Foreground location (for prayer times + qiblah)
/// - Madhhab + calculation method
/// - Daily Quran reading goal (1–50 ayat)
/// - Optional self-identification (drives mosque tracking visibility)
/// - Mosque pin (males only) — uses the current GPS fix
/// - Prayer-time notification toggles
///
/// Skip is allowed on every step except the goal slider; skipping a
/// step leaves the matching service at its default and the user can
/// revisit the choice in Settings.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pages = PageController();
  int _index = 0;
  static const int _totalSteps = 6;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int i) {
    setState(() => _index = i);
    _pages.animateToPage(
      i,
      duration: RawTokens.durBase,
      curve: RawTokens.easeSettle,
    );
  }

  void _next() {
    if (_index < _totalSteps - 1) {
      _go(_index + 1);
    } else {
      _finish();
    }
  }

  void _back() {
    if (_index > 0) _go(_index - 1);
  }

  Future<void> _finish() async {
    final SakinaServices services = SakinaServices.of(context);
    await services.onboarding.markCompleted();
    if (!mounted) return;
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    final SakinaServices services = SakinaServices.of(context);
    final bool isMale = services.onboarding.userSex == UserSex.male;
    return Scaffold(
      backgroundColor: s.bg,
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _OnboardingHeader(
              index: _index,
              total: _totalSteps,
              onBack: _index > 0 ? _back : null,
              onSkip: _index >= 1 && _index <= 5 && _index != 3
                  ? _next
                  : null,
            ),
            Expanded(
              child: PageView(
                controller: _pages,
                physics: const NeverScrollableScrollPhysics(),
                children: <Widget>[
                  _StepWelcome(onNext: _next),
                  _StepLocation(onNext: _next),
                  _StepCalculation(
                    settings: services.prayerSettings,
                    onNext: _next,
                  ),
                  _StepGoal(
                    onboarding: services.onboarding,
                    onNext: _next,
                  ),
                  _StepProfile(
                    onboarding: services.onboarding,
                    onNext: _next,
                  ),
                  // Step 5 = mosque pin (males only) OR notifications.
                  isMale
                      ? _StepMosque(onNext: _next)
                      : _StepNotifications(
                          notifications: services.notifications,
                          onFinish: _finish,
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingHeader extends StatelessWidget {
  const _OnboardingHeader({
    required this.index,
    required this.total,
    required this.onBack,
    required this.onSkip,
  });

  final int index;
  final int total;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        RawTokens.sp4,
        RawTokens.sp4,
        RawTokens.sp4,
        RawTokens.sp2,
      ),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 40,
            child: onBack == null
                ? null
                : IconButton(
                    padding: EdgeInsets.zero,
                    icon: Icon(Icons.arrow_back, color: s.fg2, size: 22),
                    onPressed: onBack,
                  ),
          ),
          Expanded(
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  for (int i = 0; i < total; i++) ...<Widget>[
                    Container(
                      width: i == index ? 18 : 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: i == index
                            ? s.accent
                            : (i < index
                                ? s.fg3.withValues(alpha: 0.4)
                                : s.divider),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    if (i < total - 1) const SizedBox(width: 5),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(
            width: 56,
            child: onSkip == null
                ? null
                : Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: onSkip,
                      child: Text(
                        'Skip',
                        style: TextStyle(
                          fontFamily: RawTokens.fontUi,
                          fontSize: 13,
                          color: s.fg3,
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

// ─── Step 0 — Welcome ────────────────────────────────────────────────

class _StepWelcome extends StatelessWidget {
  const _StepWelcome({required this.onNext});
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return _StepScaffold(
      title: Branding.appName,
      arabic: 'بِسْمِ ٱللَّٰهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
      subtitle: Branding.tagline,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: RawTokens.sp4),
        child: Text(
          'A quiet companion for prayer, dhikr, and Quran. '
          'Local-only — no accounts, no telemetry.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: RawTokens.fontUi,
            fontSize: RawTokens.fs14,
            color: s.fg2,
            height: 1.55,
          ),
        ),
      ),
      cta: 'Begin',
      onCta: onNext,
    );
  }
}

// ─── Step 1 — Location ───────────────────────────────────────────────

class _StepLocation extends StatefulWidget {
  const _StepLocation({required this.onNext});
  final VoidCallback onNext;

  @override
  State<_StepLocation> createState() => _StepLocationState();
}

class _StepLocationState extends State<_StepLocation> {
  bool _busy = false;
  String? _error;
  bool _granted = false;

  Future<void> _request() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final LocationService svc = SakinaServices.of(context).location;
    try {
      await svc.refresh();
      if (!mounted) return;
      setState(() => _granted = true);
      // Small delay so the user sees the "granted" state before moving on.
      await Future<void>.delayed(const Duration(milliseconds: 600));
      if (!mounted) return;
      widget.onNext();
    } on LocationUnavailable catch (e) {
      if (!mounted) return;
      setState(() => _error = e.reason);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return _StepScaffold(
      eyebrow: 'Location',
      title: 'Where are you praying from?',
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: RawTokens.sp4),
        child: Column(
          children: <Widget>[
            Text(
              'Your location is used on-device to compute prayer '
              'times and the qiblah bearing. It never leaves the phone.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: RawTokens.fs14,
                color: s.fg2,
                height: 1.55,
              ),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: RawTokens.sp4),
              Text(
                _errorText(_error!),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 12,
                  color: s.warning,
                ),
              ),
            ],
            if (_granted) ...<Widget>[
              const SizedBox(height: RawTokens.sp4),
              Icon(Icons.check_circle, color: s.success, size: 28),
            ],
          ],
        ),
      ),
      cta: _busy ? 'Locating…' : 'Allow location',
      onCta: _busy ? null : _request,
    );
  }

  static String _errorText(String reason) {
    return switch (reason) {
      'service_disabled' =>
        'Location services are off. Turn them on in your device settings.',
      'permission_denied' => 'Permission denied — tap to ask again.',
      'permission_denied_forever' =>
        'Location is permanently blocked. Enable it in app settings.',
      _ => "Couldn't get a location fix.",
    };
  }
}

// ─── Step 2 — Calculation ────────────────────────────────────────────

class _StepCalculation extends StatelessWidget {
  const _StepCalculation({
    required this.settings,
    required this.onNext,
  });

  final PrayerSettingsController settings;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return _StepScaffold(
      eyebrow: 'Prayer times',
      title: 'How should we calculate?',
      body: AnimatedBuilder(
        animation: settings,
        builder: (BuildContext context, _) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: RawTokens.sp4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Madhhab',
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 11,
                  color: s.fg3,
                  letterSpacing: 0.06 * 11,
                ),
              ),
              const SizedBox(height: 6),
              for (final MadhhabSchool m in MadhhabSchool.values)
                RadioListTile<MadhhabSchool>(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(_madhhab(m)),
                  value: m,
                  groupValue: settings.madhhab,
                  onChanged: (MadhhabSchool? v) {
                    if (v != null) settings.setMadhhab(v);
                  },
                ),
              const SizedBox(height: RawTokens.sp3),
              Text(
                'Method',
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 11,
                  color: s.fg3,
                  letterSpacing: 0.06 * 11,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                height: 200,
                child: SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      for (final CalculationMethod m
                          in CalculationMethod.values)
                        RadioListTile<CalculationMethod>(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(_method(m)),
                          value: m,
                          groupValue: settings.method,
                          onChanged: (CalculationMethod? v) {
                            if (v != null) settings.setMethod(v);
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      cta: 'Continue',
      onCta: onNext,
    );
  }

  static String _madhhab(MadhhabSchool m) => switch (m) {
        MadhhabSchool.shafi => 'Shāfiʿī / Mālikī / Ḥanbalī',
        MadhhabSchool.hanafi => 'Ḥanafī',
      };

  static String _method(CalculationMethod m) => switch (m) {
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

// ─── Step 3 — Goal ───────────────────────────────────────────────────

class _StepGoal extends StatefulWidget {
  const _StepGoal({required this.onboarding, required this.onNext});

  final OnboardingState onboarding;
  final VoidCallback onNext;

  @override
  State<_StepGoal> createState() => _StepGoalState();
}

class _StepGoalState extends State<_StepGoal> {
  late int _value = widget.onboarding.dailyAyatGoal;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return _StepScaffold(
      eyebrow: 'Daily Quran',
      title: 'How many āyāt a day?',
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: RawTokens.sp5),
        child: Column(
          children: <Widget>[
            Text(
              'Even one āyah a day adds up. Pick a number you can keep.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: RawTokens.fs14,
                color: s.fg2,
                height: 1.55,
              ),
            ),
            const SizedBox(height: RawTokens.sp6),
            Text(
              '$_value',
              style: TextStyle(
                fontFamily: RawTokens.fontDisplay,
                fontSize: 88,
                color: s.fg1,
                letterSpacing: -0.025 * 88,
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
              ),
            ),
            Text(
              _value == 1 ? 'āyah a day' : 'āyāt a day',
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: 12,
                color: s.fg3,
                letterSpacing: 0.06 * 12,
              ),
            ),
            const SizedBox(height: RawTokens.sp4),
            Slider(
              min: 1,
              max: 50,
              divisions: 49,
              value: _value.toDouble(),
              onChanged: (double v) {
                HapticFeedback.selectionClick();
                setState(() => _value = v.round());
              },
              activeColor: s.accent,
            ),
          ],
        ),
      ),
      cta: 'Set my goal',
      onCta: () async {
        await widget.onboarding.setDailyAyatGoal(_value);
        widget.onNext();
      },
    );
  }
}

// ─── Step 4 — Profile (sex) ──────────────────────────────────────────

class _StepProfile extends StatelessWidget {
  const _StepProfile({
    required this.onboarding,
    required this.onNext,
  });

  final OnboardingState onboarding;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return _StepScaffold(
      eyebrow: 'Profile (optional)',
      title: 'Mosque visit tracking',
      body: AnimatedBuilder(
        animation: onboarding,
        builder: (BuildContext context, _) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: RawTokens.sp4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Used only to decide whether to show the mosque visit '
                'metric and offer the auto-detect feature. Stored '
                'locally; never sent.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 12,
                  color: s.fg3,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: RawTokens.sp4),
              for (final UserSex v in UserSex.values)
                RadioListTile<UserSex>(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(_label(v)),
                  value: v,
                  groupValue: onboarding.userSex,
                  onChanged: (UserSex? picked) {
                    if (picked != null) onboarding.setUserSex(picked);
                  },
                ),
            ],
          ),
        ),
      ),
      cta: 'Continue',
      onCta: onNext,
    );
  }

  static String _label(UserSex v) => switch (v) {
        UserSex.male => 'I am male',
        UserSex.female => 'I am female',
        UserSex.preferNotToSay => 'Prefer not to say',
      };
}

// ─── Step 5a — Mosque pin (males only) ───────────────────────────────

class _StepMosque extends StatefulWidget {
  const _StepMosque({required this.onNext});
  final VoidCallback onNext;

  @override
  State<_StepMosque> createState() => _StepMosqueState();
}

class _StepMosqueState extends State<_StepMosque> {
  bool _busy = false;
  String? _error;

  Future<void> _capture() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final SakinaServices services = SakinaServices.of(context);
    try {
      final UserLocation fresh = await services.location.refresh();
      await services.onboarding.setHomeMosque(fresh.latitude, fresh.longitude);
      if (!mounted) return;
      widget.onNext();
    } on LocationUnavailable catch (e) {
      if (!mounted) return;
      setState(() => _error = e.reason);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return _StepScaffold(
      eyebrow: 'Mosque',
      title: 'Pin your mosque',
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: RawTokens.sp4),
        child: Column(
          children: <Widget>[
            Text(
              'Tap the button below while you are at your mosque. '
              "We'll save its coordinates locally so the app can mark "
              'your visits automatically when you arrive within prayer '
              'time.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: RawTokens.fs14,
                color: s.fg2,
                height: 1.55,
              ),
            ),
            const SizedBox(height: RawTokens.sp4),
            Text(
              'You can also skip and add it later in Settings.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: RawTokens.fontUi,
                fontSize: 12,
                color: s.fg3,
              ),
            ),
            if (_error != null) ...<Widget>[
              const SizedBox(height: RawTokens.sp4),
              Text(
                _errorText(_error!),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 12,
                  color: s.warning,
                ),
              ),
            ],
          ],
        ),
      ),
      cta: _busy ? 'Capturing…' : 'Save current location',
      onCta: _busy ? null : _capture,
    );
  }

  static String _errorText(String reason) {
    return switch (reason) {
      'service_disabled' =>
        'Location services are off. Turn them on in your device settings.',
      'permission_denied' => 'Permission denied — tap to ask again.',
      'permission_denied_forever' =>
        'Location is permanently blocked. Enable it in app settings.',
      _ => "Couldn't get a location fix.",
    };
  }
}

// ─── Step 5b — Notifications (also the final step for non-males) ─────

class _StepNotifications extends StatefulWidget {
  const _StepNotifications({
    required this.notifications,
    required this.onFinish,
  });

  final NotificationService notifications;
  final VoidCallback onFinish;

  @override
  State<_StepNotifications> createState() => _StepNotificationsState();
}

class _StepNotificationsState extends State<_StepNotifications> {
  Future<void> _toggle(String key, bool v) async {
    if (v) await widget.notifications.requestPermission();
    await widget.notifications.setEnabled(key, v);
  }

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return _StepScaffold(
      eyebrow: 'Reminders (optional)',
      title: 'Which prayers should we remind you of?',
      body: AnimatedBuilder(
        animation: widget.notifications,
        builder: (BuildContext context, _) => Padding(
          padding: const EdgeInsets.symmetric(horizontal: RawTokens.sp4),
          child: Column(
            children: <Widget>[
              for (final String key in PrayerKey.all)
                SwitchListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(_label(key)),
                  value: widget.notifications.isEnabled(key),
                  onChanged: (bool v) => _toggle(key, v),
                ),
              const SizedBox(height: RawTokens.sp3),
              Text(
                'You can change these any time in Settings.',
                style: TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 11,
                  color: s.fg3,
                ),
              ),
            ],
          ),
        ),
      ),
      cta: "I'm done",
      onCta: widget.onFinish,
    );
  }

  static String _label(String k) => switch (k) {
        PrayerKey.fajr => 'Fajr',
        PrayerKey.sunrise => 'Sunrise',
        PrayerKey.dhuhr => 'Ẓuhr',
        PrayerKey.asr => 'ʿAṣr',
        PrayerKey.maghrib => 'Maghrib',
        PrayerKey.isha => 'ʿIshāʾ',
        _ => k,
      };
}

// ─── Shared scaffold ─────────────────────────────────────────────────

class _StepScaffold extends StatelessWidget {
  const _StepScaffold({
    this.eyebrow,
    required this.title,
    this.arabic,
    this.subtitle,
    required this.body,
    required this.cta,
    required this.onCta,
  });

  final String? eyebrow;
  final String title;
  final String? arabic;
  final String? subtitle;
  final Widget body;
  final String cta;
  final VoidCallback? onCta;

  @override
  Widget build(BuildContext context) {
    final SakinaTokens s = context.sakina;
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        RawTokens.sp5,
        RawTokens.sp4,
        RawTokens.sp5,
        RawTokens.sp4,
      ),
      child: Column(
        children: <Widget>[
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (eyebrow != null)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(
                          eyebrow!,
                          style: TextStyle(
                            fontFamily: RawTokens.fontUi,
                            fontSize: 11,
                            color: s.fg3,
                            letterSpacing: 0.08 * 11,
                          ),
                        ),
                      ),
                    ),
                  if (arabic != null) ...<Widget>[
                    Center(
                      child: Directionality(
                        textDirection: TextDirection.rtl,
                        child: Text(
                          arabic!,
                          style: TextStyle(
                            fontFamily: RawTokens.fontArabicBody,
                            fontSize: 22,
                            color: s.fg1,
                            height: 1.7,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: RawTokens.sp3),
                    Center(
                      child: AccentDiamond(size: 8, color: s.highlight),
                    ),
                    const SizedBox(height: RawTokens.sp3),
                  ],
                  Center(
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: RawTokens.fontDisplay,
                        fontSize: 28,
                        color: s.fg1,
                        letterSpacing: -0.02 * 28,
                        height: 1.15,
                      ),
                    ),
                  ),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        subtitle!,
                        style: TextStyle(
                          fontFamily: RawTokens.fontUi,
                          fontSize: 12,
                          color: s.fg3,
                          letterSpacing: 0.06 * 12,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: RawTokens.sp6),
                  body,
                ],
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onCta,
              style: ElevatedButton.styleFrom(
                backgroundColor: s.accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(RawTokens.radiusMd),
                ),
                elevation: 0,
              ),
              child: Text(
                cta,
                style: const TextStyle(
                  fontFamily: RawTokens.fontUi,
                  fontSize: 15,
                  fontWeight: RawTokens.fwMedium,
                  letterSpacing: 0.02 * 15,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
