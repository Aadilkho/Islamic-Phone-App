# Sakīna — Mobile UI kit

Pixel-lean recreation of the Sakīna mobile app screens, for a designer to take screens from and remix. Components are small, mainly cosmetic, loaded as Babel scripts.

Open `index.html` to click through the prototype. Nav between screens with the bottom tab bar; the tasbih button on Home opens the counter.

**Screens**
1. Splash — Bismillah + geometric frame + wordmark
2. Home — prayer · dua · tasbih · bookmark
3. Qiblah compass — bearing + Kaaba mark
4. Tasbih counter — giant digit, dhikr toggle, reset
5. Quran reader — Arabic primary, translation + parchment toggles
6. Habit dashboard — metrics, 8-week dot grid, reminders

**Files**
- `Shell.jsx` — phone shell, top bar, bottom nav
- `Motifs.jsx` — inline SVG motifs (star grid, tazhib, rule, 8-point star)
- `Screens.jsx` — Splash + Home + home cell components
- `TasbihQiblah.jsx` — Tasbih + Qiblah screens
- `QuranHabits.jsx` — Quran + Habits screens
- `index.html` — mounts everything, handles routing
