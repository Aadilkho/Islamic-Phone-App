import 'package:flutter/material.dart';

/// Design tokens — Dart port of `design-system/project/colors_and_type.css`.
///
/// **If you're here to change a colour or spacing step, make the change in
/// the CSS first**, then mirror it here. The bundle is the source of truth.
/// Every CSS custom property has a corresponding constant below with the
/// same name (e.g. `--desert-rock` → `desertRock`).
///
/// No widget in `lib/screens/` or `lib/widgets/` should import `dart:ui`
/// colours directly. They read from the `SakinaTokens` theme extension,
/// which is built from these primitives.
abstract final class RawTokens {
  // ─── PALETTE (from uploads/colour-palet.jpg) ─────────────────────
  static const Color desertRock = Color(0xFFA48D78);
  static const Color softSandstone = Color(0xFFCBB9A4);
  static const Color creamedOat = Color(0xFFE6DAC8);
  static const Color porcelainMist = Color(0xFFF4F1EA);
  static const Color featherWhite = Color(0xFFFAF9F6);

  // ─── INK ─────────────────────────────────────────────────────────
  static const Color midnightClay = Color(0xFF2B2420);
  static const Color ink = Color(0xFF5C4A3D);
  static const Color warmMidnight = Color(0xFF1A1512);

  // ─── ACCENTS ─────────────────────────────────────────────────────
  static const Color persianTeal = Color(0xFF2F6E6B);
  static const Color persianTeal2 = Color(0xFF3B8985);
  static const Color saffron = Color(0xFFC8953D);
  static const Color saffron2 = Color(0xFFB07F2C);
  static const Color pomegranate = Color(0xFF8C3B2A);
  static const Color olive = Color(0xFF7A8450);
  static const Color clay = Color(0xFFB07A4A);
  static const Color parchment = Color(0xFFEFE3C8);

  // ─── DARK MODE — walnut/coffee ladder (NOT black) ────────────────
  // Values from the design CSS's `[data-theme="dark"]` block.
  // "Black is a deep clay, not gunmetal."
  static const Color darkBg = Color(0xFF2A1F18); // walnut
  static const Color darkBgRaised = Color(0xFF382A20); // raised brown
  static const Color darkBgSunken = Color(0xFF1E150F);
  static const Color darkBgQuran = Color(0xFF2F231A);
  static const Color darkFg1 = Color(0xFFF2E6D2);
  static const Color darkFg2 = Color(0xFFD6C4A8);
  static const Color darkFg3 = Color(0xFF9C8770);
  static const Color darkFgMuted = Color(0xFF6E5C48);
  static const Color darkAccent = Color(0xFF5FB0AC);
  static const Color darkAccentHover = Color(0xFF7CC4C1);
  static const Color darkHighlight = Color(0xFFE0B05C);

  // ─── TYPE FAMILIES ───────────────────────────────────────────────
  //
  // Loaded at runtime via `google_fonts`. `fontFamily` strings must match
  // the google_fonts package names exactly.
  static const String fontDisplay = 'Fraunces';
  static const String fontUi = 'Inter';
  static const String fontArabicBody = 'Amiri';
  static const String fontArabicDisplay = 'Reem Kufi';

  // ─── TYPE SCALE (see colors_and_type.css) ────────────────────────
  //
  // Values are in **logical pixels**, matching the rem values in the CSS
  // (base 16 → px). A 1.00rem CSS value = 16.0 here.
  static const double fs12 = 12.0;
  static const double fs14 = 14.0;
  static const double fs16 = 16.0;
  static const double fs18 = 18.0;
  static const double fs22 = 22.0;
  static const double fs28 = 28.0;
  static const double fs36 = 36.0;
  static const double fs56 = 56.0;
  static const double fs88 = 88.0;
  static const double fs128 = 128.0;

  // ─── WEIGHTS (used sparingly; hierarchy is size) ─────────────────
  static const FontWeight fwRegular = FontWeight.w400;
  static const FontWeight fwMedium = FontWeight.w500;
  static const FontWeight fwSemi = FontWeight.w600;

  // ─── LINE HEIGHTS ────────────────────────────────────────────────
  static const double lhTight = 1.15; // display
  static const double lhSnug = 1.35; // headings
  static const double lhNormal = 1.55; // body
  static const double lhLoose = 1.9; // Quran Arabic

  // ─── TRACKING ────────────────────────────────────────────────────
  static const double trTight = -0.015; // expressed as em in CSS
  static const double trNormal = 0.0;

  // ─── SPACING (rhythm of 4) ───────────────────────────────────────
  static const double sp1 = 4.0;
  static const double sp2 = 8.0;
  static const double sp3 = 12.0;
  static const double sp4 = 16.0;
  static const double sp5 = 20.0;
  static const double sp6 = 24.0;
  static const double sp8 = 32.0;
  static const double sp10 = 48.0;
  static const double sp12 = 64.0;
  static const double sp16 = 96.0;

  // ─── RADII ───────────────────────────────────────────────────────
  static const double radiusSm = 8.0; // chips, toggles
  static const double radiusMd = 14.0; // cards, buttons
  static const double radiusLg = 22.0; // sheets, tasbih button
  static const double radiusXl = 32.0; // big centred panels
  static const double radiusPill = 999.0;

  // ─── MOTION ──────────────────────────────────────────────────────
  static const Curve easeSettle = Cubic(0.22, 0.61, 0.36, 1.0);
  static const Duration durFast = Duration(milliseconds: 150);
  static const Duration durBase = Duration(milliseconds: 240);
  static const Duration durSlow = Duration(milliseconds: 360);

  // ─── SHADOWS ─────────────────────────────────────────────────────
  // `--shadow-whisper`: 0 1px 2px rgba(43,36,32,0.04),
  //                     0 8px 24px -12px rgba(43,36,32,0.08)
  static final List<BoxShadow> shadowWhisper = <BoxShadow>[
    BoxShadow(
      color: const Color(0xFF2B2420).withValues(alpha: 0.04),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
    BoxShadow(
      color: const Color(0xFF2B2420).withValues(alpha: 0.08),
      blurRadius: 24,
      spreadRadius: -12,
      offset: const Offset(0, 8),
    ),
  ];

  // `--shadow-lift`: 0 2px 4px rgba(43,36,32,0.06),
  //                  0 16px 40px -18px rgba(43,36,32,0.14)
  static final List<BoxShadow> shadowLift = <BoxShadow>[
    BoxShadow(
      color: const Color(0xFF2B2420).withValues(alpha: 0.06),
      blurRadius: 4,
      offset: const Offset(0, 2),
    ),
    BoxShadow(
      color: const Color(0xFF2B2420).withValues(alpha: 0.14),
      blurRadius: 40,
      spreadRadius: -18,
      offset: const Offset(0, 16),
    ),
  ];
}
