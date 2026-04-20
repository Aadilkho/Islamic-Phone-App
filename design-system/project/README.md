# Sakīna — Design System

> *Sakīna* (سَكِينَة) — "a quiet tranquillity, a settling of the heart." The name the app lives under, and the feeling every screen must produce.

Sakīna is a minimal, privacy-first Islamic companion app for daily worship. This repository is its **design system** — colour, type, iconography, motion, and UI kit — built so any designer or agent can produce on-brand artifacts without diluting the feeling.

---

## Product in one paragraph

A single, local-only mobile companion for the five daily observances of a practicing Muslim. It answers a small set of questions well: *When is the next prayer? Which way is the Qiblah? How many times have I said this dhikr? Where did I leave off in the Quran?* It does not track streaks, gamify worship, push notifications at you, or send a single byte to a server. No accounts. No cloud. No ads. The device is the mosque; the app is the prayer rug.

**Core surfaces**

1. **Splash** — Bismillah calligraphy, single geometric motif, wordmark.
2. **Home** — Next salah + countdown · Dua of the day · One-tap tasbih · Quran bookmark. Nothing else.
3. **Qiblah compass** — Large dial, Kaaba at bearing, degree readout.
4. **Tasbih counter** — Giant centred number, dhikr name above, reset below, subtle geometric motif behind.
5. **Quran reader** — Arabic primary, translation toggle, parchment mode for long sessions.
6. **Habit dashboard** — Tasbih count · Mosque visits · Quran pages. Quiet metrics, no trophies.

Secondary: Salah times, dua library, 99 Names of Allah, daily hadith, Islamic history.

---

## Sources provided

| File | Use |
|---|---|
| `uploads/colour-palet.jpg` | Primary palette — Desert Rock, Soft Sandstone, Creamed Oat, Porcelain Mist, Feather White. Hex values lifted directly. |
| `uploads/inspo1.png` | Mughal/Deccan minaret on Persian carpet — architectural reference for mass, rhythm, and colour temperature. |
| `uploads/inspo2.jpg` | Persian tilework with stepped (muqarnas-style) edge — reference for stepped dividers, deep teal + terracotta accent. |
| `uploads/inspo3.jpg` | Persian illumination (tazhib) starburst on cream — reference for ornament density and cream ground. |
| `uploads/inspo4.jpg` | Line-only mandala frontispiece — the primary model for our line-work ornament. Single stroke weight, no fills. |
| `uploads/inspo5.jpg` | Jali / mashrabiya-style 16-point star grid — direct source for the `motif-star-grid` pattern. |
| `uploads/inspo6.jpg` | Plate from *Kunst des Islam* (Brockhaus) — Alhambra capital + geometric interlace. Historical grounding. |
| `uploads/inspo7.jpg` | Alhambra column with kufic band — proportions for splash and section-header composition. |
| `uploads/inspo8.jpg` | Muqarnas ceiling, gilded stars on cream — colour temperature and ornament-on-cream contrast reference. |

No codebase, Figma, or existing product — this system defines the brand from the brief forward.

---

## Index

| File / folder | What's in it |
|---|---|
| `README.md` | This document. |
| `SKILL.md` | Agent skill manifest — read this first if invoked as a skill. |
| `colors_and_type.css` | All design tokens as CSS custom properties — palette, type scale, spacing, radii, shadows, semantic vars. |
| `fonts/` | Webfonts used by the system (see Typography below). |
| `assets/` | Logos, SVG motifs (geometric patterns, Bismillah, star grid), placeholder imagery. |
| `preview/` | Small HTML cards that populate the Design System tab. One concept per card. |
| `ui_kits/app/` | Mobile UI kit — components + `index.html` clickable prototype. |

---

## Content fundamentals

The voice of Sakīna is **quiet, literate, respectful, present-tense.** Copy reads like a well-kept journal or a line from a translated classical text — not a Silicon Valley app.

**Person.** Address the user as "you," in the second person, softly. Never "user." The app never refers to itself as "we" — there is no "we." It is the user and the act of worship. Where a voice is needed, prefer the impersonal: *"Next prayer in 42 minutes."* over *"We'll remind you in 42 minutes."*

**Casing.** Sentence case everywhere. No Title Case, no ALL CAPS, no small caps for emphasis. Hierarchy is carried by size and weight only.

**Punctuation.** Ellipses are discouraged. Em dashes are welcome for breath. Arabic text carries its own punctuation — never mix Latin punctuation into an ayah.

**Transliteration.** Prefer the Arabic term with a soft transliteration on first use, then the Arabic term: *Maghrib* (not "sunset prayer"), *dhikr* (not "remembrance chant"), *Qiblah*, *du'a*, *tasbih*. Diacritics kept (ā, ī, ū, ʿ) — they signal care.

**Numbers.** Tasbih counts in Hindu-Arabic numerals (33, 99) at a generous display size. Surah:ayah in the form **2:255**. Times use 24-hour by default with a 12-hour toggle — both without AM/PM crowding.

**Emoji.** Never. Not in UI, not in notifications, not in copy.

**What we do NOT say:**
- "Streak," "level," "unlock," "achievement," "points," "XP"
- "You're on fire," "Keep it up!", "Amazing job!"
- "Don't break the chain"
- Exclamation marks in general — one, maximum, per screen, and only if it genuinely belongs
- "Our," "we," "our team"

**Examples of voice**

| Instead of | Write |
|---|---|
| "You're on a 12-day streak! 🔥" | "12 days of Fajr on time." |
| "Next prayer coming up!" | "Maghrib — in 42 minutes." |
| "Great job! You completed your tasbih!" | "33 · Subḥān Allāh." (no exclamation, just the count) |
| "Swipe to see more features" | "More in the drawer." |
| "Tap to reset your counter" | "Hold to reset." |
| "Achievement unlocked: 7 days in a row!" | (No such screen exists.) |
| "Welcome back, Ahmed!" | "As-salāmu ʿalaykum." |

**Notifications.** Two lines, no emoji, no exclamation. *"Maghrib. Hyderabad. 6:42."*

---

## Visual foundations

**Overall feel.** The app is a room, not a feed. Every screen has far more empty space than filled. Ornament is present but distant — like plasterwork seen from across a courtyard, never a sticker on the wall.

### Colour

Derived directly from the uploaded palette. Warm, earthy, mineral. No blues in the base system; accents pulled from the Persian inspiration images.

| Token | Hex | Role |
|---|---|---|
| Feather White | `#FAF9F6` | Default background, light mode |
| Porcelain Mist | `#F4F1EA` | Card / surface |
| Creamed Oat | `#E6DAC8` | Subtle divider, parchment ground |
| Soft Sandstone | `#CBB9A4` | Secondary text, muted UI |
| Desert Rock | `#A48D78` | Primary text on cream, bordering |
| **Midnight Clay** | `#2B2420` | Headings, primary text, active icon. Warm near-black — never `#000`. |
| **Ink** | `#5C4A3D` | Body text. Warm brown-black. |
| **Persian Teal** | `#2F6E6B` | Primary accent — current prayer, CTAs, active toggles. Used sparingly. |
| **Saffron** | `#C8953D` | Secondary accent — highlights, gilded ornament, the bearing indicator on the compass. |
| **Pomegranate** | `#8C3B2A` | Destructive only (delete bookmark). Never for "Error." |
| **Olive** | `#7A8450` | Success — desaturated, sage. |
| **Clay** | `#B07A4A` | Warning — baked clay, not yellow. |
| **Parchment** | `#EFE3C8` | Quran reader background (sepia mode). |
| **Warm Midnight** | `#1A1512` | Dark-mode background — warm near-black, never `#0F172A` cold. |

**Rules.** One accent on screen. Teal for "now / action," Saffron for "mark / noted." Never both at once on the same card. Green is *not* a system colour because it's Islamic-app stereotype — Olive is used quietly, only for success states, and sparingly.

### Typography

Three families, zero decoration.

- **Fraunces Variable** (humanist serif with optical sizing) — Display / headings. Substituted from the brief's unnamed "humanist sans-serif" — serif reads as *quiet, literate, old* for this brand where sans would read as product-y. Flagged below.
- **Inter** — UI, body, numerics. Good cap height, excellent rhythm at small sizes.
- **Amiri** — Arabic body (Quran, dua, 99 Names, hadith). Open-source Naskh descended from the Amiriyya Press type — high authority, excellent at small sizes.
- **Reem Kufi** — Arabic display (splash, section headers). Geometric Kufi-style, pairs with the line-work ornament.

**Scale** (see `colors_and_type.css` for vars): 12 · 14 · 16 · 18 · 22 · 28 · 36 · 56 · 88 · 128. Tasbih counter uses the 128 step. Hierarchy via size + weight only — never ALL CAPS, never letter-spacing as a crutch.

### Ornament / motifs

Geometric patterns are **line-only**, single stroke (1.25px at 1× for body, 1.5px for headers). Sources:

- **Star grid** (8- and 16-point) — derived from `inspo5.jpg`, used behind the tasbih button and as splash frame.
- **Tazhib corner** — derived from `inspo3/4.jpg`, single-stroke adaptation for section dividers.
- **Zellige tile line** — derived from `inspo5/8.jpg`, for a thin horizontal rule.

Rules:
- Line colour: Desert Rock `#A48D78` on light, Saffron `#C8953D` for emphasis, 40–60% opacity.
- Never behind running text (competes with legibility).
- Never filled. Never coloured gradients. Never photographic reproduction of mosque interiors.

### Layout

- **Generous padding.** Cards: 24px internal. Screen edges: 20px gutter on mobile.
- **Rhythm of eight.** Spacing scale: 4 · 8 · 12 · 16 · 20 · 24 · 32 · 48 · 64 · 96.
- **One idea per card.** At most two or three distinct elements per card. If it doesn't fit, it belongs on its own screen.
- **No tabs, no carousels, no hidden content on Home.** If it matters, show it.

### Corner radii

- `--radius-sm` 8px — chips, toggles
- `--radius-md` 14px — cards, buttons
- `--radius-lg` 22px — sheets, the tasbih button
- `--radius-pill` 999px — only for the current-prayer pill

All radii feel architectural — squared-ish. Never pill-happy.

### Shadow & elevation

Sakīna is almost flat, but not Material-flat. Cards carry a single whisper-soft shadow so they lift by half a pixel off the cream ground.

- `--shadow-whisper` — `0 1px 2px rgba(43, 36, 32, 0.04), 0 8px 24px -12px rgba(43, 36, 32, 0.08)`
- `--shadow-lift` — `0 2px 4px rgba(43, 36, 32, 0.06), 0 16px 40px -18px rgba(43, 36, 32, 0.14)` (active / pressed card, sheets)

No inner shadows. No drop shadows on text. No glows.

### Borders

Hairline `1px solid var(--divider)` where `--divider` is Creamed Oat at 60%. Borders are preferred over shadow for a card's *edge*; shadow only for lift. Never both at high strength on the same element.

### Motion

- **Ease.** `cubic-bezier(0.22, 0.61, 0.36, 1)` — a soft, settled ease-out. Used for everything.
- **Durations.** 150ms for state changes (toggle, press), 240ms for screen transitions, 360ms for the tasbih counter tick. Never longer than 400ms.
- **No bounces. No confetti. No spring overshoot.**
- The tasbih tick is the only "playful" motion: number scales 1.0 → 1.06 → 1.0 over 240ms, with a 1-line haptic on device.

### Hover / press

- Hover (desktop/tablet): background shifts one step down the cream ramp (e.g. Porcelain Mist → Creamed Oat at 60%).
- Press: scale 0.98, 120ms. No colour change. The subtle scale reads as physical pressure, not as a "click."
- Focus ring: 2px Persian Teal at 40% opacity, 3px offset. Never the default blue browser ring.

### Transparency & blur

Used once, in one place: the bottom navigation on the Home screen — a 20px backdrop-blur over the cream background with 82% white overlay. Nowhere else.

### Imagery

The system has almost no photographic imagery. When it does (history articles, for example), tone is **warm, low-contrast, with a faint paper grain.** Never a photo of the Kaaba, a mosque interior, or a praying figure as decoration. Never as a full-bleed background. Architectural details (a column, a tile, a doorway) — yes, cropped tight, muted.

### Iconography

Single-weight line icons — **Phosphor Icons (regular weight)** via CDN. Stroke 1.5px at 24px. Never filled, never duotone. See ICONOGRAPHY below.

---

## Iconography

**System:** [Phosphor Icons](https://phosphoricons.com/) — regular weight, loaded via CDN. Chosen for its architectural feel (uniform stroke, generous counters) over the more-rounded Lucide.

```html
<script src="https://unpkg.com/@phosphor-icons/web"></script>
<i class="ph ph-compass"></i>
<i class="ph ph-book-open"></i>
```

**Rules.**
- Regular weight only. Not bold, not duotone, not fill. The system is line drawings of doorways, not app-store buttons.
- Size in multiples of 4: 16, 20, 24, 32. 24 is default.
- Colour follows text. `color: var(--fg-1)` for active, `var(--fg-3)` for inactive. Never multi-colour.
- One icon per CTA, maximum. Labels carry the meaning.

**Custom SVG motifs** (in `assets/`, hand-crafted from the inspiration set):
- `assets/motif-star-grid.svg` — the 16-point star grid, from `inspo5.jpg`. Used as splash frame, behind tasbih.
- `assets/motif-tazhib-corner.svg` — line-only corner ornament, from `inspo4.jpg`. Used on section headers.
- `assets/motif-rule.svg` — thin zellige-derived horizontal rule.
- `assets/wordmark.svg` — "Sakīna" in Fraunces, with a small star glyph.
- `assets/bismillah.svg` — Bismillah calligraphy (placeholder — see caveats).
- `assets/kaaba-mark.svg` — the bearing indicator for the Qiblah compass. Line-only.

**Emoji.** Never.
**Unicode as icon.** Never as UI ornament. The Arabic ۞ ornament is acceptable as a Quran section-marker because it is *scripturally* meaningful.

---

## Caveats & substitutions to flag

- **"Humanist sans-serif" was interpreted as a humanist serif (Fraunces).** The brief suggested Inter or Söhne. I paired Inter (UI) + Fraunces (display) because a pure-sans display read too modern-productivity for the stated mood. Happy to swap Fraunces out for Söhne, Mona Sans, or keep everything Inter — one variable in `colors_and_type.css`.
- **Bismillah calligraphy is a placeholder vector** — I did not generate a finished Bismillah because scriptural accuracy is a stated requirement. Please supply a verified vector.
- **No codebase / Figma was attached**, so every component in `ui_kits/app/` is built from the brief + inspirations, not from source of truth. Corrections welcome.
- **Fonts are loaded from Google Fonts CDN** (Fraunces, Inter, Amiri, Reem Kufi) rather than local files. If you want offline-capable webfonts bundled, say the word and I'll download and self-host.
- **"Sakīna" is a placeholder brand name** — it means *tranquillity* / *a settling of the heart* in Arabic and felt right for the product. If you have a name in mind, I'll swap it into the wordmark, app mark, and splash in a single pass.
- **Dark mode tokens are defined but no dark-mode screens were built.** Toggle exists in `colors_and_type.css` via `:root[data-theme="dark"]`.

## Iterate with me

This is a first pass built from the brief + your palette + the inspiration set — no real codebase or Figma to anchor against. The places I most need your eye:

1. **Typeface choices** — Fraunces (display) + Inter (UI) + Amiri (Arabic body) + Reem Kufi (Arabic display). Swap any of these and I'll reflow the previews.
2. **Voice examples in the Content Fundamentals section** — do these sound like you? Bring me three real notification strings or three real empty-state lines and I'll rewrite against that register.
3. **Motif density** — I kept star grids very faint behind the tasbih. Want them louder? On more surfaces? Pick a screenshot and drag it bigger.
4. **Accent balance** — Persian Teal is dominant, Saffron is a highlight. If you want Saffron-primary / Teal-secondary, one token swap.
5. **Habit dashboard** — intentionally quiet (no streak counts, no celebratory colour). If too quiet, tell me what number deserves emphasis.

**Re-attach any finalized calligraphic assets** (a verified Bismillah vector, an Arabic wordmark) and I'll drop them in.
