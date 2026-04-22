---
name: sakina-design
description: Use this skill to generate well-branded interfaces and assets for Sakīna — a minimal, privacy-first Islamic companion app. Contains essential design guidelines, colours, type, fonts, assets, and UI kit components for prototyping. Sakīna's mood is calm, literate, and respectful — like a prayer room, not a productivity tool.
user-invocable: true
---

Read the `README.md` file within this skill first — it contains the full content, visual, iconography, and voice guidelines. Then explore the other available files:

- `colors_and_type.css` — tokens (palette, type, spacing, radii, shadow, motion) as CSS custom properties. Always import this before building an artifact.
- `assets/` — wordmark, app-mark, single-stroke motifs (star grid, tazhib corner, zellige rule), Bismillah placeholder, Kaaba mark.
- `preview/` — atomic preview cards (palettes, type, components) — reference these for approved patterns.
- `ui_kits/app/` — React component recreation of the mobile app (splash, home, tasbih, qiblah, quran, habits). Copy components out; rework freely.
- `fonts/` — fonts are loaded via Google Fonts in `colors_and_type.css` (Fraunces, Inter, Amiri, Reem Kufi). Bundle locally for offline use.

If creating visual artifacts (slides, mocks, throwaway prototypes, etc), copy assets out and create static HTML files for the user to view. If working on production code, lift tokens and apply the voice rules (see README's **Content fundamentals** and **Visual foundations** sections) to become an expert designer in this brand.

**Non-negotiables to pass on:**
- Never emoji, never streaks/gamification language, never "Level up!" copy, never green-as-Islam-stereotype.
- Single-stroke line motifs only; never filled ornament.
- One accent colour per screen — teal *or* saffron.
- Sentence case. Hierarchy by size, never ALL CAPS.
- Never photorealistic Kaaba/mosque imagery as decoration.

If the user invokes this skill without any other guidance, ask them what they want to build or design, ask a few questions (audience, surface, is this a new screen or an existing one, does it need Arabic text, variations wanted), and act as an expert designer who outputs HTML artifacts *or* production code, depending on the need.
