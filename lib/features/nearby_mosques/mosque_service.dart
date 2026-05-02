import 'dart:convert';

import 'package:http/http.dart' as http;

import 'mosque.dart';

/// Queries the OpenStreetMap Overpass API for nearby mosques.
///
/// Free, no API key, global coverage. Each call is a single HTTP GET with
/// the OverpassQL query encoded in the URL. Results are cached in-memory
/// for the lifetime of the object so switching radius chips does not hammer
/// the API; the caller can force a refresh by constructing a new service or
/// calling [clearCache].
class MosqueService {
  MosqueService({http.Client? client}) : _client = client ?? http.Client();

  static const String _endpoint = 'https://overpass-api.de/api/interpreter';
  static const Duration _timeout = Duration(seconds: 20);

  final http.Client _client;
  final Map<String, List<Mosque>> _cache = <String, List<Mosque>>{};

  /// Fetches mosques within [radiusMeters] of the given coordinates.
  /// Results are sorted by ascending distance.
  Future<List<Mosque>> fetchNearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 5000,
  }) async {
    final String cacheKey = '$latitude,$longitude,$radiusMeters';
    if (_cache.containsKey(cacheKey)) return _cache[cacheKey]!;

    final String query = _buildQuery(latitude, longitude, radiusMeters);

    final http.Response response = await _client
        .post(
          Uri.parse(_endpoint),
          body: <String, String>{'data': query},
        )
        .timeout(_timeout);

    if (response.statusCode != 200) {
      throw MosqueServiceException(
          'Overpass API returned ${response.statusCode}');
    }

    final Map<String, dynamic> json =
        jsonDecode(response.body) as Map<String, dynamic>;
    final List<dynamic> elements =
        (json['elements'] as List<dynamic>?) ?? <dynamic>[];

    final List<Mosque> mosques = elements
        .map((dynamic e) => _parseElement(e as Map<String, dynamic>))
        .whereType<Mosque>()
        .toList()
      ..sort((Mosque a, Mosque b) => a
          .distanceTo(latitude, longitude)
          .compareTo(b.distanceTo(latitude, longitude)));

    _cache[cacheKey] = mosques;
    return mosques;
  }

  void clearCache() => _cache.clear();

  void dispose() => _client.close();

  // ── Helpers ────────────────────────────────────────────────────────

  static String _buildQuery(double lat, double lng, int radius) => '''
[out:json][timeout:18];
(
  node["amenity"="place_of_worship"]["religion"="muslim"](around:$radius,$lat,$lng);
  way["amenity"="place_of_worship"]["religion"="muslim"](around:$radius,$lat,$lng);
  relation["amenity"="place_of_worship"]["religion"="muslim"](around:$radius,$lat,$lng);
);
out body center;
''';

  static Mosque? _parseElement(Map<String, dynamic> el) {
    final String type = el['type'] as String? ?? '';
    final Map<String, dynamic> tags =
        (el['tags'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    // Coordinates: nodes have top-level lat/lon; ways/relations have center.
    double? lat;
    double? lng;
    if (type == 'node') {
      lat = (el['lat'] as num?)?.toDouble();
      lng = (el['lon'] as num?)?.toDouble();
    } else {
      final Map<String, dynamic>? center =
          el['center'] as Map<String, dynamic>?;
      lat = (center?['lat'] as num?)?.toDouble();
      lng = (center?['lon'] as num?)?.toDouble();
    }

    if (lat == null || lng == null) return null;

    final String id = '${type[0]}${el['id']}';
    final String name = _resolveName(tags);
    final String? address = _resolveAddress(tags);

    return Mosque(id: id, name: name, lat: lat, lng: lng, address: address);
  }

  static String _resolveName(Map<String, dynamic> tags) {
    // Prefer English name, fall back to generic name, then a placeholder.
    final String? en = tags['name:en'] as String?;
    final String? any = tags['name'] as String?;
    return (en ?? any ?? '').trim().isNotEmpty
        ? (en ?? any)!.trim()
        : 'Mosque';
  }

  static String? _resolveAddress(Map<String, dynamic> tags) {
    final List<String> parts = <String>[];
    final String? num = tags['addr:housenumber'] as String?;
    final String? street = tags['addr:street'] as String?;
    final String? suburb = tags['addr:suburb'] as String?;
    final String? city = tags['addr:city'] as String?;
    if (num != null && street != null) parts.add('$num $street');
    else if (street != null) parts.add(street);
    if (suburb != null) parts.add(suburb);
    if (city != null) parts.add(city);
    return parts.isEmpty ? null : parts.join(', ');
  }
}

class MosqueServiceException implements Exception {
  const MosqueServiceException(this.message);
  final String message;
  @override
  String toString() => 'MosqueServiceException: $message';
}
