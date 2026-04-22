# Refreshing the design

A future Claude Design export, or any updated mock, can be applied without
rewriting screens. This is the whole reason the repo looks the way it does.

## The rule

**Dart knows behaviour. The design bundle owns look-and-feel. They meet in
`lib/theme/tokens.dart`.**

No widget hardcodes a hex colour, a font size, a spacing step, a radius, a
shadow, or a motion duration. Everything reads through a token.

## Procedure

When a new design export lands:

### 1. Replace the bundle

```sh
rm -rf design-system/
tar -xzf /path/to/new-design-export.tar.gz design-system/
```

The directory is a straight copy of what Claude Design exports. Keep the
chats/ transcript — it carries intent that the files alone don't.

### 2. Diff the tokens

```sh
diff design-system/project/colors_and_type.css lib/theme/tokens.dart
```

Every `--token` in the CSS has a matching constant in `tokens.dart` with the
same name (`--desert-rock` → `desertRock`). If a new var appears, add a new
constant. If a hex changes, update the constant. Nothing else in Dart needs
to move.

### 3. Update the semantic mapping if roles changed

`lib/theme/sakina_tokens.dart` maps raw tokens to semantic roles
(`accent`, `fg1`, `divider`, …). If the design changes which raw colour
plays the "now / action" role, update this file. Screens never reference
raw colours directly, so no screen file opens in this step.

### 4. Replace the motif SVGs

```sh
cp design-system/project/assets/motif-star-grid.svg assets/motifs/
cp design-system/project/assets/motif-tazhib-corner.svg assets/motifs/
cp design-system/project/assets/motif-rule.svg assets/motifs/
cp design-system/project/assets/kaaba-mark.svg assets/motifs/
cp design-system/project/assets/wordmark.svg assets/brand/
cp design-system/project/assets/app-mark.svg assets/brand/
cp design-system/project/assets/bismillah.svg assets/brand/
```

Flutter loads them by path (`assets/motifs/motif-star-grid.svg`), so
dropping new files in is enough. No widget code changes.

### 5. If the React prototype added a screen, mirror it in Dart

Each screen in Dart is a 1:1 counterpart of a React file:

| Design file                                    | Dart file                        |
|------------------------------------------------|----------------------------------|
| `ui_kits/app/Screens.jsx` → `SplashScreen`     | `lib/screens/splash_screen.dart` |
| `ui_kits/app/Screens.jsx` → `HomeScreen`       | `lib/screens/home_screen.dart`   |
| `ui_kits/app/TasbihQiblah.jsx` → `QiblahScreen`| `lib/screens/qiblah_screen.dart` |
| `ui_kits/app/TasbihQiblah.jsx` → `TasbihScreen`| `lib/screens/tasbih_screen.dart` |
| `ui_kits/app/QuranHabits.jsx` → `QuranScreen`  | `lib/screens/quran_screen.dart`  |
| `ui_kits/app/QuranHabits.jsx` → `HabitsScreen` | `lib/screens/habits_screen.dart` |

If a new screen arrives, add it to:
- `lib/core/app_routes.dart` (new constant)
- `lib/app.dart` (new `GoRoute`)
- `lib/widgets/shell/bottom_nav.dart` if it's a top-level tab
- `lib/screens/<name>_screen.dart` (new file)

### 6. If the brand name changed

Update in order:
1. `lib/core/branding.dart` — `appName`, `arabicMark`, `tagline`
2. `assets/brand/wordmark.svg` — new wordmark
3. `assets/brand/app-mark.svg` — new app mark
4. `android/app/src/main/AndroidManifest.xml` — `android:label`
5. `android/app/src/main/res/values/strings.xml` — once we add one
6. `pubspec.yaml` — `name:` and `description:` if the pkg name changes

### 7. Re-generate
```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

## What never changes

Behaviour. Every streak rule, prayer-time calculation, session model,
and data schema lives under `lib/features/` and `lib/data/`. These files
are pure Dart and have no Flutter import; they do not care what the app
looks like.

## What we deliberately do not automate

- **Colour-contrast checking.** Do it manually against WCAG AA — the
  cream / ink palette passes easily; the accents on cream need an eye.
- **Arabic glyph regression tests.** Render every Arabic string on
  a real Android AND a real iOS device, side by side, before merging
  a typeface change. The brief calls this out explicitly.
- **Screenshot diffing.** Not worth the flake. Reviewers compare
  against the PNGs in `/design-system/project/screenshots/`.

## When not to follow this process

If the new design is a **complete re-brand** (different palette family,
different typefaces, different motifs), treat it as a fresh project —
replace `tokens.dart` wholesale and re-do the semantic mapping from
zero rather than patching. The screens still don't need to change.
