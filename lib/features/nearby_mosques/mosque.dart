import 'dart:math' as math;

/// A place of worship returned by the Overpass (OpenStreetMap) API.
class Mosque {
  const Mosque({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
    this.address,
  });

  final String id;
  final String name;
  final double lat;
  final double lng;
  final String? address;

  /// Great-circle distance in km using the Haversine formula.
  double distanceTo(double userLat, double userLng) {
    const double r = 6371.0;
    final double dLat = _rad(lat - userLat);
    final double dLng = _rad(lng - userLng);
    final double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(userLat)) *
            math.cos(_rad(lat)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  static double _rad(double deg) => deg * math.pi / 180.0;
}
