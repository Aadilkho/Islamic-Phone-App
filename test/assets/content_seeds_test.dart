import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Content seed JSON', () {
    test('duas_seed.json parses and every entry has required fields', () {
      final String raw =
          File('assets/content/duas_seed.json').readAsStringSync();
      final Map<String, dynamic> doc = jsonDecode(raw) as Map<String, dynamic>;
      expect(doc['_schema_version'], equals(1));
      final List<dynamic> duas = doc['duas'] as List<dynamic>;
      expect(duas, isNotEmpty);
      for (final dynamic item in duas) {
        final Map<String, dynamic> d = item as Map<String, dynamic>;
        expect(d['id'], isA<String>(), reason: 'missing id in $d');
        expect(d['arabic'], isA<String>(), reason: 'missing arabic in $d');
        expect(d['transliteration'], isA<String>(), reason: 'missing transliteration in $d');
        expect(d['translation'], isA<String>(), reason: 'missing translation in $d');
        expect(d['reference'], isA<String>(), reason: 'missing reference in $d');
        expect(d['tags'], isA<List<dynamic>>(), reason: 'missing tags in $d');
      }
    });

    test('hadith_seed.json parses and every entry has required fields', () {
      final String raw =
          File('assets/content/hadith_seed.json').readAsStringSync();
      final Map<String, dynamic> doc = jsonDecode(raw) as Map<String, dynamic>;
      expect(doc['_schema_version'], equals(1));
      final List<dynamic> hadiths = doc['hadiths'] as List<dynamic>;
      expect(hadiths, isNotEmpty);
      for (final dynamic item in hadiths) {
        final Map<String, dynamic> h = item as Map<String, dynamic>;
        expect(h['id'], isA<String>(), reason: 'missing id in $h');
        expect(h['arabic'], isA<String>(), reason: 'missing arabic in $h');
        expect(h['translation'], isA<String>(), reason: 'missing translation in $h');
        expect(h['reference'], isA<String>(), reason: 'missing reference in $h');
        expect(h['narrator'], isA<String>(), reason: 'missing narrator in $h');
      }
    });

    test('history_seed.json parses and every entry has required fields', () {
      final String raw =
          File('assets/content/history_seed.json').readAsStringSync();
      final Map<String, dynamic> doc = jsonDecode(raw) as Map<String, dynamic>;
      expect(doc['_schema_version'], equals(1));
      final List<dynamic> articles = doc['articles'] as List<dynamic>;
      expect(articles, isNotEmpty);
      for (final dynamic item in articles) {
        final Map<String, dynamic> a = item as Map<String, dynamic>;
        expect(a['id'], isA<String>(), reason: 'missing id in $a');
        expect(a['title'], isA<String>(), reason: 'missing title in $a');
        expect(a['year'], isA<int>(), reason: 'missing year in $a');
        expect(a['summary'], isA<String>(), reason: 'missing summary in $a');
      }
    });

    test('dua IDs are unique', () {
      final String raw =
          File('assets/content/duas_seed.json').readAsStringSync();
      final List<dynamic> duas =
          (jsonDecode(raw) as Map<String, dynamic>)['duas'] as List<dynamic>;
      final List<String> ids =
          duas.map((dynamic d) => (d as Map<String, dynamic>)['id'] as String).toList();
      expect(ids.toSet().length, equals(ids.length), reason: 'duplicate dua IDs found');
    });

    test('hadith IDs are unique', () {
      final String raw =
          File('assets/content/hadith_seed.json').readAsStringSync();
      final List<dynamic> hadiths =
          (jsonDecode(raw) as Map<String, dynamic>)['hadiths'] as List<dynamic>;
      final List<String> ids =
          hadiths.map((dynamic h) => (h as Map<String, dynamic>)['id'] as String).toList();
      expect(ids.toSet().length, equals(ids.length), reason: 'duplicate hadith IDs found');
    });

    test('no dua translation contains exclamation marks', () {
      final String raw =
          File('assets/content/duas_seed.json').readAsStringSync();
      final List<dynamic> duas =
          (jsonDecode(raw) as Map<String, dynamic>)['duas'] as List<dynamic>;
      for (final dynamic item in duas) {
        final Map<String, dynamic> d = item as Map<String, dynamic>;
        expect(
          d['translation'] as String,
          isNot(contains('!')),
          reason: 'dua "${d['id']}" translation contains "!"',
        );
      }
    });
  });
}
