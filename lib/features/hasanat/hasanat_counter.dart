/// Computes ḥasanāt (10 × Arabic-letter count) per the hadith the brief
/// cites. Pure utility — no persistence, no Flutter.
///
/// "Whoever reads a letter from the Book of Allah will receive a good
/// deed, and good deeds are multiplied by ten…" — Tirmidhī. The brief
/// asks for this to be applied to recited Arabic ranges only; English
/// translation text MUST NOT be counted.
class HasanatCounter {
  const HasanatCounter();

  /// Returns the ḥasanāt awarded for a block of Arabic text.
  ///
  /// Characters counted are the Arabic-script letters in U+0621..U+06FF
  /// plus U+0750..U+077F (Arabic Supplement). Diacritics (tanwīn, fatḥa,
  /// kasra, ḍamma, sukūn, shadda) are skipped — they are marks, not
  /// letters. Non-Arabic characters are ignored.
  int forArabicText(String text) {
    int letters = 0;
    for (final int codeUnit in text.runes) {
      if (_isArabicLetter(codeUnit)) letters++;
    }
    return letters * 10;
  }

  bool _isArabicLetter(int r) {
    // Arabic block excluding diacritics (0x064B..0x065F, 0x0670).
    if (r >= 0x0621 && r <= 0x063A) return true;
    if (r >= 0x0641 && r <= 0x064A) return true;
    // Arabic extended letters.
    if (r >= 0x0671 && r <= 0x06D3) return true;
    // Arabic supplement.
    if (r >= 0x0750 && r <= 0x077F) return true;
    return false;
  }
}
