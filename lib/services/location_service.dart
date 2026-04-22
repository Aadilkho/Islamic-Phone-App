import 'package:geolocator/geolocator.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Immutable snapshot of a user-supplied or device-measured location.
class UserLocation {
  const UserLocation({
    required this.latitude,
    required this.longitude,
    required this.capturedAt,
  });

  final double latitude;
  final double longitude;
  final DateTime capturedAt;

  Duration get age => DateTime.now().difference(capturedAt);
}

/// Raised when [LocationService.refresh] can't produce a fix. The [reason]
/// is one of: `service_disabled`, `permission_denied`, `permission_denied_forever`,
/// `timeout`.
class LocationUnavailable implements Exception {
  const LocationUnavailable(this.reason);
  final String reason;

  @override
  String toString() => 'LocationUnavailable($reason)';
}

/// Thin wrapper around `geolocator` + `shared_preferences`. The prefs cache
/// lets the app render prayer times / qiblah the instant it opens, even
/// before the GPS delivers a fresh fix.
class LocationService {
  LocationService({SharedPreferences? prefs}) : _prefs = prefs;

  static const String _kLatKey = 'loc_lat';
  static const String _kLngKey = 'loc_lng';
  static const String _kCapturedKey = 'loc_captured_ms';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  /// Returns the last persisted fix, or null if the user has never granted
  /// location access.
  Future<UserLocation?> cached() async {
    final SharedPreferences prefs = await _getPrefs();
    final double? lat = prefs.getDouble(_kLatKey);
    final double? lng = prefs.getDouble(_kLngKey);
    final int? ms = prefs.getInt(_kCapturedKey);
    if (lat == null || lng == null || ms == null) return null;
    return UserLocation(
      latitude: lat,
      longitude: lng,
      capturedAt: DateTime.fromMillisecondsSinceEpoch(ms),
    );
  }

  /// Ensures permission + location services, then returns a fresh fix.
  /// Throws [LocationUnavailable] if the user declines or the service is off.
  Future<UserLocation> refresh({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final bool enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      throw const LocationUnavailable('service_disabled');
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationUnavailable('permission_denied');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationUnavailable('permission_denied_forever');
    }

    final Position position = await Geolocator.getCurrentPosition(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.medium,
        timeLimit: timeout,
      ),
    );

    final UserLocation loc = UserLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      capturedAt: DateTime.now(),
    );
    await _persist(loc);
    return loc;
  }

  /// Manual override, useful for "set location" UI (Phase 5) and tests.
  Future<void> setManual({
    required double latitude,
    required double longitude,
  }) async {
    await _persist(
      UserLocation(
        latitude: latitude,
        longitude: longitude,
        capturedAt: DateTime.now(),
      ),
    );
  }

  Future<void> _persist(UserLocation loc) async {
    final SharedPreferences prefs = await _getPrefs();
    await prefs.setDouble(_kLatKey, loc.latitude);
    await prefs.setDouble(_kLngKey, loc.longitude);
    await prefs.setInt(_kCapturedKey, loc.capturedAt.millisecondsSinceEpoch);
  }
}
