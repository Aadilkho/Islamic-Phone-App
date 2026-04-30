import 'dart:math' as math;

/// Great-circle bearing + distance from a point on Earth to the Kaaba.
///
/// Pure, testable — no Flutter, no async. The rest of the app composes
/// this with the live compass + geolocator streams.
class QiblahBearing {
  /// Kaaba, Masjid al-Haram, Mecca. Coordinates from adhan-js / Tanzil.
  static const double kaabaLat = 21.4225;
  static const double kaabaLng = 39.8262;

  static const double _earthRadiusKm = 6371.0;

  /// Initial forward azimuth (degrees, clockwise from true North, [0, 360))
  /// from the given point to the Kaaba.
  static double forLocation({
    required double latitude,
    required double longitude,
  }) {
    final double phi1 = _rad(latitude);
    final double phi2 = _rad(kaabaLat);
    final double dLambda = _rad(kaabaLng - longitude);

    final double y = math.sin(dLambda) * math.cos(phi2);
    final double x = math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(dLambda);

    final double deg = _deg(math.atan2(y, x));
    return (deg + 360.0) % 360.0;
  }

  /// Great-circle distance (km) from the given point to the Kaaba.
  static double distanceKmToMecca({
    required double latitude,
    required double longitude,
  }) {
    final double phi1 = _rad(latitude);
    final double phi2 = _rad(kaabaLat);
    final double dPhi = _rad(kaabaLat - latitude);
    final double dLambda = _rad(kaabaLng - longitude);

    final double a = math.sin(dPhi / 2) * math.sin(dPhi / 2) +
        math.cos(phi1) *
            math.cos(phi2) *
            math.sin(dLambda / 2) *
            math.sin(dLambda / 2);
    final double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusKm * c;
  }

  static double _rad(double deg) => deg * math.pi / 180.0;
  static double _deg(double rad) => rad * 180.0 / math.pi;
}
