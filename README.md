# Sakīna

A minimal, privacy-first Islamic companion app. Local-only, no accounts, no
telemetry. Built with Flutter.

> *Sakīna* (سَكِينَة) — "a quiet tranquillity, a settling of the heart."

The name is a placeholder from the design bundle; swap it in
`lib/core/branding.dart`.

## What this repo is

- `/design-system/` — the Claude Design export (HTML prototypes, SVGs, tokens
  CSS, screenshots, chat transcript). **Source of truth for look and feel.**
  Do not edit Dart to change design; change the design bundle, then update
  tokens.
- `/lib/theme/tokens.dart` — Dart port of
  `design-system/project/colors_and_type.css`. Every value is a constant
  named after its CSS var. No widget hardcodes a hex or size; everything
  pulls from this file through `ThemeExtension<SakinaTokens>`.
- `/lib/screens/` — one file per screen, matching the React prototypes in
  `design-system/project/ui_kits/app/`.
- `/lib/widgets/` — shared primitives (top bar, bottom nav, card shells).
- `/lib/data/` — drift (SQLite) schema + DAOs. Sessions, bookmarks, streaks,
  reminder prefs.
- `/lib/features/` — domain logic (prayer-time calc, streak rules, session
  levels, ḥasanāt counter). Pure Dart, no Flutter imports — portable to any
  other runtime.
- `/assets/motifs/` — SVG motifs copied from `design-system/project/assets/`
  so Flutter can load them.
- `/assets/content/` — bundled JSON content (99 Names, duas, hadith,
  history).
- `IMPLEMENTATION_PLAN.md` — what's built, what's next, why Flutter was
  chosen. Read first if you're picking this up cold.

## Refreshing the design

1. Drop the new Claude Design export into `/design-system/` (replacing the
   folder).
2. Diff `design-system/project/colors_and_type.css` against
   `lib/theme/tokens.dart`. Every CSS var has a Dart counterpart with the
   same name.
3. Update `tokens.dart`. Screens do not change — they read from the theme
   extension.
4. Replace motif SVGs in `assets/motifs/`.

The design owns look-and-feel; Dart owns behaviour. They meet in `tokens.dart`.

## Non-negotiables

Enforced in code review and in CI:

- No analytics, no telemetry, no crash reporting that leaves the device
- No accounts, no sign-in, no email capture, no cloud sync
- No ads, no IAP, no premium tier
- No emoji, no gamification language, no "streak broken" copy
- No hardcoded colours or font sizes outside `tokens.dart`

## Running

```sh
flutter pub get
flutter run          # Android device / emulator attached
```

Android first. iOS support lands after Phase 1 is stable.
