import 'package:flutter_test/flutter_test.dart';
import 'package:sakina/features/qiblah/qiblah_bearing.dart';

void main() {
  group('QiblahBearing.forLocation', () {
    test('Mecca itself → bearing undefined but finite (tiny distance)', () {
      final double b = QiblahBearing.forLocation(
        latitude: QiblahBearing.kaabaLat + 0.0001,
        longitude: QiblahBearing.kaabaLng + 0.0001,
      );
      // Just make sure it's a real number in the valid range.
      expect(b, inInclusiveRange(0.0, 360.0));
    });

    test('London → roughly 118° (SE)', () {
      final double b = QiblahBearing.forLocation(
        latitude: 51.5074,
        longitude: -0.1278,
      );
      expect(b, closeTo(118.9, 1.0));
    });

    test('New York → roughly 58° (ENE)', () {
      final double b = QiblahBearing.forLocation(
        latitude: 40.7128,
        longitude: -74.0060,
      );
      expect(b, closeTo(58.5, 2.0));
    });

    test('Istanbul → roughly 151° (SSE)', () {
      final double b = QiblahBearing.forLocation(
        latitude: 41.0082,
        longitude: 28.9784,
      );
      expect(b, closeTo(151.6, 2.0));
    });

    test('Jakarta → roughly 295° (WNW)', () {
      final double b = QiblahBearing.forLocation(
        latitude: -6.2088,
        longitude: 106.8456,
      );
      expect(b, closeTo(295.2, 2.0));
    });

    test('result is always normalised to [0, 360)', () {
      for (final List<double> ll in <List<double>>[
        <double>[-33.8688, 151.2093], // Sydney
        <double>[55.7558, 37.6173], // Moscow
        <double>[-1.2921, 36.8219], // Nairobi
        <double>[34.0522, -118.2437], // Los Angeles
      ]) {
        final double b = QiblahBearing.forLocation(
          latitude: ll[0],
          longitude: ll[1],
        );
        expect(b, greaterThanOrEqualTo(0.0));
        expect(b, lessThan(360.0));
      }
    });
  });

  group('QiblahBearing.distanceKmToMecca', () {
    test('London → ~4780 km', () {
      final double d = QiblahBearing.distanceKmToMecca(
        latitude: 51.5074,
        longitude: -0.1278,
      );
      expect(d, closeTo(4780, 30));
    });

    test('Hyderabad, India → ~3750 km', () {
      final double d = QiblahBearing.distanceKmToMecca(
        latitude: 17.3850,
        longitude: 78.4867,
      );
      expect(d, closeTo(3750, 30));
    });

    test('Mecca → ~0 km', () {
      final double d = QiblahBearing.distanceKmToMecca(
        latitude: QiblahBearing.kaabaLat,
        longitude: QiblahBearing.kaabaLng,
      );
      expect(d, closeTo(0.0, 0.1));
    });
  });
}
