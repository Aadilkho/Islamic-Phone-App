import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/core/strings_en.dart';

void main() {
  group('AppStrings', () {
    group('inMinutes', () {
      test('1 minute → singular', () {
        expect(AppStrings.inMinutes(1), equals('in 1 minute'));
      });

      test('2 minutes → plural', () {
        expect(AppStrings.inMinutes(2), equals('in 2 minutes'));
      });

      test('60 minutes → plural', () {
        expect(AppStrings.inMinutes(60), equals('in 60 minutes'));
      });
    });

    group('ofTarget', () {
      test('0 of 33', () => expect(AppStrings.ofTarget(0, 33), equals('0 of 33')));
      test('33 of 33', () => expect(AppStrings.ofTarget(33, 33), equals('33 of 33')));
      test('17 of 100', () => expect(AppStrings.ofTarget(17, 100), equals('17 of 100')));
    });

    group('distanceToMecca', () {
      test('thousands are comma-separated', () {
        expect(AppStrings.distanceToMecca(5422), equals('Mecca · 5,422 km'));
      });

      test('under 1000 — no comma', () {
        expect(AppStrings.distanceToMecca(350), equals('Mecca · 350 km'));
      });

      test('exactly 1000', () {
        expect(AppStrings.distanceToMecca(1000), equals('Mecca · 1,000 km'));
      });

      test('millions', () {
        expect(AppStrings.distanceToMecca(1234567), equals('Mecca · 1,234,567 km'));
      });
    });

    group('afterPrayer', () {
      test('formats correctly', () {
        expect(AppStrings.afterPrayer('Fajr'), equals('after Fajr'));
      });
    });

    group('Brief non-negotiables', () {
      const List<String> allConstantStrings = <String>[
        AppStrings.homeGreeting,
        AppStrings.tabHome,
        AppStrings.tabQiblah,
        AppStrings.tabTasbih,
        AppStrings.tabQuran,
        AppStrings.tabHabits,
        AppStrings.now,
        AppStrings.duaOfTheDay,
        AppStrings.tapToCount,
        AppStrings.holdToReset,
        AppStrings.qiblahTitle,
        AppStrings.showTranslation,
        AppStrings.hideTranslation,
        AppStrings.modeCream,
        AppStrings.modeParchment,
        AppStrings.lastRead,
        AppStrings.thisMonth,
        AppStrings.metricTasbih,
        AppStrings.metricMosque,
        AppStrings.metricQuran,
        AppStrings.unitCounts,
        AppStrings.unitVisits,
        AppStrings.unitPages,
        AppStrings.remindersHeader,
        AppStrings.fajrOnTime,
        AppStrings.tapToBegin,
      ];

      test('no string contains an exclamation mark', () {
        for (final String s in allConstantStrings) {
          expect(s, isNot(contains('!')), reason: '"$s" contains "!"');
        }
      });

      test('no string uses gamification language', () {
        const List<String> forbidden = <String>[
          'streak',
          'level up',
          'unlock',
          'achievement',
          'xp',
          'welcome back',
        ];
        for (final String s in allConstantStrings) {
          for (final String word in forbidden) {
            expect(
              s.toLowerCase(),
              isNot(contains(word)),
              reason: '"$s" contains forbidden word "$word"',
            );
          }
        }
      });

      test('no string is ALL CAPS', () {
        for (final String s in allConstantStrings) {
          if (s.isEmpty) continue;
          expect(
            s,
            isNot(equals(s.toUpperCase())),
            reason: '"$s" appears to be ALL CAPS',
          );
        }
      });
    });
  });
}
