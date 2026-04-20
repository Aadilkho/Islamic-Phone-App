# Sakīna — implementation plan

> Working name: **Sakīna** (from the Claude Design bundle). Placeholder — swap freely
> in `lib/core/branding.dart` and `android/app/src/main/res/values/strings.xml`.

This document exists so that any future Claude session (or human) can pick up
exactly where this one stopped, without reading the whole chat.

---

## 1 · Stack recommendation

**Chosen: Flutter (Dart), Android first, iOS to follow from the same codebase.**

The brief asked for a recommendation between React Native + Expo, Flutter, and
native Swift + Kotlin. Evaluated against the five hard constraints:

| Constraint                         | RN + Expo               | Flutter                  | Native (2×)          |
|------------------------------------|-------------------------|--------------------------|----------------------|
| Cross-platform from one codebase   | ✅                       | ✅                        | ❌ (2 codebases)      |
| Offline-first, no backend          | ✅ (WatermelonDB / SQLite) | ✅ (drift / sqflite)    | ✅                    |
| **Arabic typography + RTL**        | ⚠ platform-dependent, iOS ≠ Android for diacritics/shaping | ✅ consistent (Skia / Impeller) | ✅ best per-platform |
| Compass / sensor access            | ✅ (expo-sensors, expo-location) | ✅ (flutter_compass, sensors_plus) | ✅ |
| Audio (Quran, adhan)               | ✅ (expo-av, react-native-track-player) | ✅ (just_audio — best-in-class) | ✅ |
| **Small bundle / lightweight feel**| ⚠ ships a JS runtime    | ✅ AOT-compiled, tree-shaken | ✅ smallest |

**Why Flutter wins for this app:**

1. **Arabic rendering is the deal-breaker.** Sakīna is ~60% Arabic text: Quran,
   du'a, 99 Names, tasbih, dhikr, hadith. RN historically renders Arabic
   differently on iOS vs Android (ligature joins, diacritic stacking). Flutter
   draws every glyph itself via Skia/Impeller, so the Quran page looks
   pixel-identical on a Samsung and an iPhone — which matters when the user
   tests their bookmark and it jumps three lines on the other device.

2. **Single-idiom animation.** The tasbih tick (1.0 → 1.06 → 1.0 over 240ms) and
   the compass needle are 60fps without bridging JS to native each frame.

3. **Bundle size & startup.** A minimal Flutter APK is ~6–8 MB after R8; a
   minimal RN+Expo APK is ~20–30 MB before assets. The design asks for
   "lightweight"; Flutter makes that free.

4. **Library coverage is now parity.** `adhan_dart` (prayer times),
   `flutter_compass`, `just_audio`, `drift` (SQLite), `flutter_local_notifications`,
   `home_widget` — everything in the build order has a well-maintained plugin.

**What we give up by not picking RN:**

- Larger React / JS talent pool if you later hire.
- Code-sharing with a marketing website.
- Neither applies here: the app is local-only and the author is solo.

**What we give up by not going native:**

- The absolute-best-possible Arabic shaping on each platform.
- ~15% smaller binary, lower memory.
- Doubling engineering effort is the trade. Not worth it for a solo, no-backend
  app.

### Reversibility

If Flutter turns out wrong, the things that port cleanly to RN or native:

- The bundled JSON content (`assets/content/*.json`) — same files.
- The SQLite schema (in `lib/data/schema.dart`) — same DDL.
- The design tokens (in `lib/theme/tokens.dart`) — values are copied 1:1 from
  the CSS vars and carry no framework assumption.

Only the widget tree would have to be rewritten. The business logic (prayer
calc, streak rules, session model) is pure Dart with no Flutter import and can
be lifted into any runtime.

---

## 2 · Keeping the design swappable

The user's design system is **vendored into the repo under `/design-system/`**
exactly as Claude Design exported it — HTML prototypes, CSS, SVGs, screenshots,
chat transcript. This directory is the **source of truth for look-and-feel**;
the Flutter code is a recreation of it.

```
/design-system/                    ← verbatim copy of the Claude Design bundle
    README.md                      ← the brand bible
    colors_and_type.css            ← CSS custom properties (master tokens)
    assets/                        ← SVG motifs, wordmark, Kaaba mark
    preview/                       ← component HTML previews (visual reference)
    ui_kits/app/                   ← React prototype of every screen
    screenshots/                   ← PNG snapshots of final mockups
    chats/                         ← conversation transcript (intent of record)

/lib/theme/
    tokens.dart                    ← Dart port of colors_and_type.css
    light_theme.dart               ← ThemeData + ThemeExtension<SakinaTokens>
    dark_theme.dart
    sepia_theme.dart               ← Quran parchment mode
```

**When design updates land in a new Claude Design export:**

1. Replace `/design-system/` with the new bundle (`tar -xf` into place).
2. Diff `colors_and_type.css` against `lib/theme/tokens.dart`. Every `--token`
   in the CSS has a matching constant in `tokens.dart` with the same name. A
   short script (`scripts/check_tokens.dart`) flags any CSS var that doesn't
   have a Dart counterpart.
3. Update Dart constants. No widget touches hex values directly — they pull
   from `Theme.of(context).extension<SakinaTokens>()`. So the recolour happens
   in one file.
4. Screens are in `lib/screens/*.dart` and map 1:1 to files in
   `/design-system/ui_kits/app/`. If the new bundle adds/removes screens,
   mirror the same structural change in Dart.
5. SVG motifs are rendered via `flutter_svg` and loaded from
   `assets/motifs/*.svg` — the files come straight from
   `/design-system/assets/`. Dropping new SVGs in replaces the motifs
   without a code change.

This is why no widget has a hex value in its body. Every colour, type size,
spacing step, radius, shadow, and duration is a reference to a token.

---

## 3 · Target platforms

- **Android first** (`android/` fully wired, min SDK 24, target 34).
- **iOS second** (`ios/` scaffolded with the same Dart code; platform-specific
  concerns — permissions plist, haptic engine, widget kit — added after
  Android is feature-complete).

This is a scaffolding order, not a feature-split. The Dart code is identical.

---

## 4 · Build order (matches the brief)

Phases are delivered as separate commits so they can be reviewed / reverted
in isolation.

### Phase 1 — MVP core
- [x] App scaffold, routing, theme system (light / dark / sepia)
- [ ] Qiblah compass (flutter_compass + geolocator)
- [ ] Tasbih counter with local session logging
- [ ] Salah times (adhan_dart)
- [ ] Azan notifications (flutter_local_notifications, per-prayer sound)

### Phase 2 — content modules
- [ ] Quran reader (Quran.com API + local cache via drift + just_audio)
- [ ] Dua library (bundled JSON from Hisnul Muslim)
- [ ] 99 Names of Allah (bundled JSON)
- [ ] Daily hadith card (rotates by day-of-year)
- [ ] Islamic history (bundled markdown/JSON)

### Phase 3 — habit tracking (the complex one)
- [ ] Session model: 4 parallel Quran units (verses, pages, time, ḥasanāt)
- [ ] Streak model: regain tokens, weekly auto-regain, menstruation pause
- [ ] Session levels: Reflect / Engage / Dwell / Immerse (2/10/20/30 min)
- [ ] Adaptive targets (opt-in, +10% after 7 consecutive)
- [ ] Quiet badges (7/14/30/100/365) — no push on earn
- [ ] Ḥasanāt counter (letter count × 10, lifetime total)
- [ ] Khatm % across all sessions

### Phase 4 — reminders & polish
- [ ] Prayer-anchored reminders ("after Fajr", not "05:30")
- [ ] Weekly summary (opt-in, one notification / week)
- [ ] Home widget (Android first, iOS follows)
- [ ] Haptic feedback on tasbih tap (subtle, `HapticFeedback.selectionClick`)
- [ ] Onboarding (≤ 4 screens, zero accounts)

---

## 5 · Data architecture

```
local SQLite (drift)
├── sessions            (Quran reading + tasbih + mosque visits)
├── bookmarks
├── streaks             (one row: current, longest, last_active, regain_tokens)
├── reminder_prefs
└── cached_ayahs        (Quran.com API cache)

bundled JSON (assets/content/)
├── 99_names.json
├── duas_hisnul_muslim.json
├── hadith_collection.json
└── history.json
```

No accounts, no cloud sync, no analytics SDK, no telemetry endpoint, no crash
reporter that phones home.

---

## 6 · Non-negotiables

Copied from the brief and enforced in review:

- No leaderboards, no social, no friend invites, no share sheets
- No streak-loss anxiety copy
- No gamification language ("level up", "crushed it", fire emoji)
- No "Beast Mode", no video-game framing
- No ads, no IAP, no premium tier in v1
- No sign-in, no email capture, no account onboarding
- No emoji anywhere (UI, notifications, copy)
- No third-party analytics SDK. Not Firebase, not Sentry, not a custom one.
- No crash reporting that leaves the device. On-device logs only.

Every commit message must honour these. A grep check in CI will fail the build
on `fire`, `🔥`, `level up`, `streak broken` etc.

---

## 7 · Commit strategy

Small, reviewable commits, each with a detailed body. Roughly:

1. plan doc + vendor design system
2. Flutter scaffold + android/ wiring
3. design tokens (Dart port of CSS)
4. theme extensions + light/dark/sepia
5. shell (top bar, bottom nav) + router
6. splash + home (Phase 1)
7. tasbih + qiblah (Phase 1)
8. prayer times + azan notifications (Phase 1)
9. Quran reader stub + bundled content loader (Phase 2)
10. habits dashboard stub (Phase 3 first cut)
11. strings extraction + i18n wiring
12. data layer (drift schema) + session/streak models
13. README: how to refresh the design

Every push goes to `claude/islamic-app-design-plan-vQrIg`. A draft PR against
`main` tracks progress.

---

## 8 · Screen map (from design bundle)

| # | Screen         | Design file                                   | Dart file                              |
|---|----------------|-----------------------------------------------|----------------------------------------|
| 1 | Splash         | `ui_kits/app/Screens.jsx` → `SplashScreen`    | `lib/screens/splash_screen.dart`       |
| 2 | Home           | `ui_kits/app/Screens.jsx` → `HomeScreen`      | `lib/screens/home_screen.dart`         |
| 3 | Qiblah compass | `ui_kits/app/TasbihQiblah.jsx` → `QiblahScreen` | `lib/screens/qiblah_screen.dart`     |
| 4 | Tasbih         | `ui_kits/app/TasbihQiblah.jsx` → `TasbihScreen` | `lib/screens/tasbih_screen.dart`     |
| 5 | Quran          | `ui_kits/app/QuranHabits.jsx` → `QuranScreen` | `lib/screens/quran_screen.dart`        |
| 6 | Habits         | `ui_kits/app/QuranHabits.jsx` → `HabitsScreen`| `lib/screens/habits_screen.dart`       |

Components map 1:1 across. When the design changes, both sides move together.

---

## 9 · Open questions (ask before building)

These were noted in the Claude Design chat as "your eye needed" — they block
nothing but should be settled before launch:

1. **Brand name.** *Sakīna* is a placeholder. Replace in `branding.dart` +
   `strings.xml` + wordmark SVG.
2. **Display typeface.** Fraunces (serif) vs. a humanist sans (Inter / Söhne).
3. **Motif density.** Currently very faint. Louder on home?
4. **Accent balance.** Teal primary / Saffron highlight — or flipped?
5. **Habit dashboard emphasis.** Intentionally quiet. Too quiet?
6. **Bismillah calligraphy.** The bundle ships a placeholder; a scripturally
   verified vector is required before release.
