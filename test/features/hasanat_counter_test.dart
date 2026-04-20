import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/features/hasanat/hasanat_counter.dart';

void main() {
  const HasanatCounter counter = HasanatCounter();

  group('HasanatCounter', () {
    test('empty string yields 0', () {
      expect(counter.forArabicText(''), equals(0));
    });

    test('English text yields 0', () {
      expect(counter.forArabicText('Hello world'), equals(0));
    });

    test('diacritics alone yield 0', () {
      // tanwin fathah, kasra, damma, shadda, sukun
      expect(counter.forArabicText('\u064B\u0650\u064F\u0651\u0652'), equals(0));
    });

    test('isolated alif counts as 1 letter → 10 hasanat', () {
      expect(counter.forArabicText('ا'), equals(10));
    });

    test('two Arabic letters → 20', () {
      expect(counter.forArabicText('اب'), equals(20));
    });

    test('mixed Arabic and Latin counts only Arabic letters', () {
      // 'اب hello اب' has 4 Arabic letters
      expect(counter.forArabicText('اب hello اب'), equals(40));
    });

    test('result is always a multiple of 10', () {
      const String bismillah = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';
      final int result = counter.forArabicText(bismillah);
      expect(result, isPositive);
      expect(result % 10, equals(0));
    });

    test('al-Fatiha verse 1 letter count matches reference', () {
      // بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ
      // Counting only the Arabic base letters (19 base letters).
      const String text = 'بسم الله الرحمن الرحيم';
      final int hasanat = counter.forArabicText(text);
      // 19 Arabic letters × 10 = 190
      expect(hasanat, equals(190));
    });
  });
}
