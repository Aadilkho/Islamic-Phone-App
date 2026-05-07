import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import 'mosque.dart';

/// Queries the OpenStreetMap Overpass API for nearby mosques.
///
/// Fires POST requests to all [_endpoints] simultaneously and returns the
/// first successful response, so a slow or down mirror never blocks the user.
/// Results are cached in-memory per (lat, lng, radius) key.
class MosqueService {
  MosqueService({http.Client? client}) : _client = client ?? http.Client();

  static const List<String> _endpoints = <String>[
    'https://overpass-api.de/api/interpreter',
    'https://overpass.kumi.systems/api/interpreter',
    'https://overpass.openstreetmap.ru/api/interpreter',
  ];

  /// Per-request timeout per mirror. All endpoints are tried in parallel so
  /// the effective wall-clock wait is at most this duration.
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;
  final Map<String, List<Mosque>> _cache = <String, List<Mosque>>{};

  /// Fetches mosques within [radiusMeters] of the given coordinates.
  /// Returns the first successful response from any mirror; throws only if
  /// every mirror fails. Results are sorted by ascending distance.
  Future<List<Mosque>> fetchNearby({
    required double latitude,
    required double longitude,
    int radiusMeters = 5000,
  }) async {
    final String cacheKey = '$latitude,$longitude,$radiusMeters';
    if (_cache.containsKey(cacheKey)) return _cache[cacheKey]!;

    final String query = _buildQuery(latitude, longitude, radiusMeters);

    debugPrint(
      '[MosqueService] Querying ${_endpoints.length} mirrors '
      'for ($latitude, $longitude) radius=${radiusMeters}m …',
    );

    final List<Mosque> mosques = await _firstSuccessful(
      _endpoints.map(
        (String ep) => _postQuery(ep, query, latitude, longitude),
      ),
    );

    debugPrint('[MosqueService] Got ${mosques.length} mosques.');
    _cache[cacheKey] = mosques;
    return mosques;
  }

  void clearCache() => _cache.clear();

  void dispose() => _client.close();

  // ── Helpers ─────────────────────────────────────────────────────────

  Future<List<Mosque>> _postQuery(
    String endpoint,
    String query,
    double latitude,
    double longitude,
  ) async {
    debugPrint('[MosqueService] → POST $endpoint');
    try {
      final http.Response response = await _client
          .post(
            Uri.parse(endpoint),
            headers: <String, String>{
              'Content-Type': 'application/x-www-form-urlencoded',
            },
            body: 'data=${Uri.encodeComponent(query)}',
          )
          .timeout(_timeout);

      if (response.statusCode != 200) {
        throw MosqueServiceException(
          '$endpoint: HTTP ${response.statusCode}',
        );
      }

      debugPrint('[MosqueService] ✓ $endpoint (${response.statusCode})');

      final Map<String, dynamic> json =
          jsonDecode(response.body) as Map<String, dynamic>;
      final List<dynamic> elements =
          (json['elements'] as List<dynamic>?) ?? <dynamic>[];

      return elements
          .map((dynamic e) => _parseElement(e as Map<String, dynamic>))
          .whereType<Mosque>()
          .toList()
        ..sort((Mosque a, Mosque b) => a
            .distanceTo(latitude, longitude)
            .compareTo(b.distanceTo(latitude, longitude)));
    } on MosqueServiceException {
      rethrow;
    } catch (e) {
      debugPrint('[MosqueService] ✗ $endpoint — $e');
      throw MosqueServiceException('$endpoint: $e');
    }
  }

  /// Returns the first future in [source] that completes successfully.
  /// All futures run concurrently. Throws a [MosqueServiceException] whose
  /// message lists every per-mirror failure if every one fails.
  static Future<T> _firstSuccessful<T>(Iterable<Future<T>> source) {
    final List<Future<T>> futures = source.toList();
    if (futures.isEmpty) {
      return Future<T>.error(
          const MosqueServiceException('No endpoints configured'));
    }

    final Completer<T> completer = Completer<T>();
    int failCount = 0;
    final List<String> errors = <String>[];

    for (final Future<T> future in futures) {
      future.then(
        (T value) {
          if (!completer.isCompleted) completer.complete(value);
        },
        onError: (Object e) {
          errors.add(e.toString());
          if (++failCount == futures.length && !completer.isCompleted) {
            completer.completeError(
              MosqueServiceException(
                'All mirrors failed:\n${errors.join('\n')}',
              ),
            );
          }
        },
      );
    }

    return completer.future;
  }

  static String _buildQuery(double lat, double lng, int radius) => '''
[out:json][timeout:12];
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
    if (num != null && street != null) {
      parts.add('$num $street');
    } else if (street != null) {
      parts.add(street);
    }
    if (suburb != null) parts.add(suburb);
    if (city != null) parts.add(city);
    return parts.isEmpty ? null : parts.join(', ');
  }
}

class MosqueServiceException implements Exception {
  const MosqueServiceException(this.message);
  final String message;
  @override
  String toString() => message;
}
