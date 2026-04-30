import 'package:flutter/material.dart';

import 'tokens.dart';

/// The semantic layer on top of [RawTokens]. Widgets read from here via
/// `Theme.of(context).extension<SakinaTokens>()!`.
///
/// The raw tokens are palette + scale primitives; [SakinaTokens] pairs each
/// semantic role (background, foreground-1, accent, divider, ...) to a
/// specific raw token. Light, dark and sepia modes build three different
/// instances of this extension.
@immutable
class SakinaTokens extends ThemeExtension<SakinaTokens> {
  const SakinaTokens({
    required this.bg,
    required this.bgRaised,
    required this.bgSunken,
    required this.bgQuran,
    required this.fg1,
    required this.fg2,
    required this.fg3,
    required this.fgMuted,
    required this.accent,
    required this.accentHover,
    required this.highlight,
    required this.destructive,
    required this.success,
    required this.warning,
    required this.divider,
    required this.hairline,
    required this.overlayScrim,
    required this.shadowWhisper,
    required this.shadowLift,
  });

  // ─── Surfaces ────────────────────────────────────────────────────
  final Color bg;          // default page background
  final Color bgRaised;    // cards
  final Color bgSunken;    // subtle dividers / parchment ground
  final Color bgQuran;     // Quran reader sepia ground

  // ─── Foregrounds (ink ladder) ────────────────────────────────────
  final Color fg1;         // headings, primary
  final Color fg2;         // body
  final Color fg3;         // meta, captions
  final Color fgMuted;     // placeholders, disabled

  // ─── Accents ─────────────────────────────────────────────────────
  final Color accent;        // Persian Teal — "now / action"
  final Color accentHover;
  final Color highlight;     // Saffron — "mark / noted"
  final Color destructive;   // Pomegranate — only destructive
  final Color success;       // Olive — desaturated, quiet
  final Color warning;       // Clay — baked, not yellow

  // ─── Lines ───────────────────────────────────────────────────────
  final Color divider;       // --divider (desert rock @ 22%)
  final Color hairline;      // --hairline (desert rock @ 14%)
  final Color overlayScrim;

  // ─── Shadows ─────────────────────────────────────────────────────
  final List<BoxShadow> shadowWhisper;
  final List<BoxShadow> shadowLift;

  /// Light mode — the `:root` in the CSS.
  static SakinaTokens light() => SakinaTokens(
        bg: RawTokens.featherWhite,
        bgRaised: RawTokens.porcelainMist,
        bgSunken: RawTokens.creamedOat,
        bgQuran: RawTokens.parchment,
        fg1: RawTokens.midnightClay,
        fg2: RawTokens.ink,
        fg3: RawTokens.desertRock,
        fgMuted: RawTokens.softSandstone,
        accent: RawTokens.persianTeal,
        accentHover: RawTokens.persianTeal2,
        highlight: RawTokens.saffron,
        destructive: RawTokens.pomegranate,
        success: RawTokens.olive,
        warning: RawTokens.clay,
        divider: const Color(0x38A48D78), // desert-rock @ 22%  (0x38 = 56/255)
        hairline: const Color(0x24A48D78), // desert-rock @ 14%
        overlayScrim: const Color(0x662B2420), // midnight-clay @ 40%
        shadowWhisper: RawTokens.shadowWhisper,
        shadowLift: RawTokens.shadowLift,
      );

  /// Dark mode — `:root[data-theme="dark"]` in the CSS.
  /// Warm near-black ladder. Never `#0F172A` cold.
  static SakinaTokens dark() => SakinaTokens(
        bg: RawTokens.darkBg,
        bgRaised: RawTokens.darkBgRaised,
        bgSunken: RawTokens.darkBgSunken,
        bgQuran: RawTokens.darkBgQuran,
        fg1: RawTokens.darkFg1,
        fg2: RawTokens.darkFg2,
        fg3: RawTokens.darkFg3,
        fgMuted: RawTokens.darkFgMuted,
        accent: RawTokens.darkAccent,
        accentHover: RawTokens.darkAccentHover,
        highlight: RawTokens.darkHighlight,
        destructive: RawTokens.pomegranate,
        success: RawTokens.olive,
        warning: RawTokens.clay,
        divider: const Color(0x1AF0E8DC), // fg1 @ 10%
        hairline: const Color(0x0FF0E8DC), // fg1 @ 6%
        overlayScrim: const Color(0x8C000000), // black @ 55%
        shadowWhisper: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.30),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.55),
            blurRadius: 24,
            spreadRadius: -12,
            offset: const Offset(0, 8),
          ),
        ],
        shadowLift: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.40),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.70),
            blurRadius: 40,
            spreadRadius: -18,
            offset: const Offset(0, 16),
          ),
        ],
      );

  /// Sepia mode — applied specifically to the Quran reader for long
  /// sessions. The rest of the app stays in its active light/dark mode.
  /// Reuses the parchment ground and slightly warms the ink.
  static SakinaTokens sepia() => SakinaTokens(
        bg: RawTokens.parchment,
        bgRaised: const Color(0xFFE6D9BC),
        bgSunken: const Color(0xFFDDCEAE),
        bgQuran: RawTokens.parchment,
        fg1: RawTokens.midnightClay,
        fg2: RawTokens.ink,
        fg3: RawTokens.desertRock,
        fgMuted: RawTokens.softSandstone,
        accent: RawTokens.persianTeal,
        accentHover: RawTokens.persianTeal2,
        highlight: RawTokens.saffron,
        destructive: RawTokens.pomegranate,
        success: RawTokens.olive,
        warning: RawTokens.clay,
        divider: const Color(0x38A48D78),
        hairline: const Color(0x24A48D78),
        overlayScrim: const Color(0x662B2420),
        shadowWhisper: RawTokens.shadowWhisper,
        shadowLift: RawTokens.shadowLift,
      );

  @override
  SakinaTokens copyWith({
    Color? bg,
    Color? bgRaised,
    Color? bgSunken,
    Color? bgQuran,
    Color? fg1,
    Color? fg2,
    Color? fg3,
    Color? fgMuted,
    Color? accent,
    Color? accentHover,
    Color? highlight,
    Color? destructive,
    Color? success,
    Color? warning,
    Color? divider,
    Color? hairline,
    Color? overlayScrim,
    List<BoxShadow>? shadowWhisper,
    List<BoxShadow>? shadowLift,
  }) {
    return SakinaTokens(
      bg: bg ?? this.bg,
      bgRaised: bgRaised ?? this.bgRaised,
      bgSunken: bgSunken ?? this.bgSunken,
      bgQuran: bgQuran ?? this.bgQuran,
      fg1: fg1 ?? this.fg1,
      fg2: fg2 ?? this.fg2,
      fg3: fg3 ?? this.fg3,
      fgMuted: fgMuted ?? this.fgMuted,
      accent: accent ?? this.accent,
      accentHover: accentHover ?? this.accentHover,
      highlight: highlight ?? this.highlight,
      destructive: destructive ?? this.destructive,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      divider: divider ?? this.divider,
      hairline: hairline ?? this.hairline,
      overlayScrim: overlayScrim ?? this.overlayScrim,
      shadowWhisper: shadowWhisper ?? this.shadowWhisper,
      shadowLift: shadowLift ?? this.shadowLift,
    );
  }

  @override
  SakinaTokens lerp(ThemeExtension<SakinaTokens>? other, double t) {
    if (other is! SakinaTokens) return this;
    return SakinaTokens(
      bg: Color.lerp(bg, other.bg, t)!,
      bgRaised: Color.lerp(bgRaised, other.bgRaised, t)!,
      bgSunken: Color.lerp(bgSunken, other.bgSunken, t)!,
      bgQuran: Color.lerp(bgQuran, other.bgQuran, t)!,
      fg1: Color.lerp(fg1, other.fg1, t)!,
      fg2: Color.lerp(fg2, other.fg2, t)!,
      fg3: Color.lerp(fg3, other.fg3, t)!,
      fgMuted: Color.lerp(fgMuted, other.fgMuted, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      accentHover: Color.lerp(accentHover, other.accentHover, t)!,
      highlight: Color.lerp(highlight, other.highlight, t)!,
      destructive: Color.lerp(destructive, other.destructive, t)!,
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      divider: Color.lerp(divider, other.divider, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      overlayScrim: Color.lerp(overlayScrim, other.overlayScrim, t)!,
      shadowWhisper: t < 0.5 ? shadowWhisper : other.shadowWhisper,
      shadowLift: t < 0.5 ? shadowLift : other.shadowLift,
    );
  }
}

/// Convenience — `context.sakina.fg1` reads shorter at the call site.
extension SakinaContext on BuildContext {
  SakinaTokens get sakina => Theme.of(this).extension<SakinaTokens>()!;
}
