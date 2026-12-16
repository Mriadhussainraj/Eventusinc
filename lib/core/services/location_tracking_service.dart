import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import 'portal_api.dart';

/// Manages real-time GPS capture, foreground/background location streaming,
/// distance calculation, and Google Routes API v2 polylines across Eventus Dispatch.
class LocationTrackingService {
  LocationTrackingService._();

  static const String googleMapsApiKey = String.fromEnvironment(
    'GOOGLE_MAPS_API_KEY',
    defaultValue: 'AIzaSyDbcJJ09EMXK7uS2REi1TqUqF_91f3OoWA',
  );

  static StreamSubscription<Position>? _positionSub;
  static DateTime? _lastSyncAt;
  static String? _activeTrackedLoadId;
  static Position? _lastKnownPosition;

  static Position? get lastKnownPosition => _lastKnownPosition;
  static bool get isTracking => _positionSub != null;

  /// Requests location permission gracefully and verifies GPS readiness.
  static Future<bool> ensureLocationPermission({bool requestAlways = false}) async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return false;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return false;
      }

      if (requestAlways && permission == LocationPermission.whileInUse && !kIsWeb) {
        try {
          await Geolocator.requestPermission();
        } catch (_) {
          // Continue cleanly with when-in-use permission if OS restricts background upgrade
        }
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Captures a single high-accuracy GPS position, returning null cleanly if unavailable.
  static Future<Position?> getCurrentPosition() async {
    try {
      final allowed = await ensureLocationPermission();
      if (!allowed) return _lastKnownPosition;
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 8),
        ),
      );
      _lastKnownPosition = pos;
      return pos;
    } catch (_) {
      try {
        final fallback = await Geolocator.getLastKnownPosition();
        if (fallback != null) {
          _lastKnownPosition = fallback;
          return fallback;
        }
      } catch (_) {
        // Ignore on platforms without getLastKnownPosition (e.g. Web)
      }
      return _lastKnownPosition;
    }
  }

  /// Starts continuous foreground/background GPS streaming for the active driver trip.
  static Future<bool> startTracking({
    String? loadId,
    void Function(Position position)? onPosition,
    void Function(Map<String, dynamic> syncResponse)? onBackendSynced,
    int minSyncIntervalSeconds = 8,
  }) async {
    final allowed = await ensureLocationPermission(requestAlways: true);
    if (!allowed) return false;

    await stopTracking();
    _activeTrackedLoadId = loadId;

    late LocationSettings settings;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      settings = AndroidSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 25,
        intervalDuration: const Duration(seconds: 8),
        foregroundNotificationConfig: const ForegroundNotificationConfig(
          notificationTitle: 'Eventus Dispatch Live GPS',
          notificationText: 'Sharing real-time trip location with Owner & Dispatch',
          enableWakeLock: true,
        ),
      );
    } else if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      settings = AppleSettings(
        accuracy: LocationAccuracy.high,
        activityType: ActivityType.automotiveNavigation,
        distanceFilter: 25,
        pauseLocationUpdatesAutomatically: false,
        allowBackgroundLocationUpdates: true,
        showBackgroundLocationIndicator: true,
      );
    } else {
      settings = const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 25,
      );
    }

    final initial = await getCurrentPosition();
    if (initial != null) {
      onPosition?.call(initial);
      final res = await pushLocationToBackend(
        position: initial,
        loadId: loadId,
      );
      if (res != null) onBackendSynced?.call(res);
    }

    _positionSub = Geolocator.getPositionStream(locationSettings: settings).listen(
      (pos) async {
        _lastKnownPosition = pos;
        onPosition?.call(pos);

        final now = DateTime.now();
        if (_lastSyncAt == null ||
            now.difference(_lastSyncAt!).inSeconds >= minSyncIntervalSeconds) {
          _lastSyncAt = now;
          final res = await pushLocationToBackend(
            position: pos,
            loadId: _activeTrackedLoadId ?? loadId,
          );
          if (res != null) onBackendSynced?.call(res);
        }
      },
      onError: (_) {
        // Prevent stream error from crashing UI
      },
      cancelOnError: false,
    );

    return true;
  }

  static Future<void> stopTracking() async {
    await _positionSub?.cancel();
    _positionSub = null;
    _activeTrackedLoadId = null;
  }

  static Future<Map<String, dynamic>?> pushLocationToBackend({
    required Position position,
    String? loadId,
    String? currentCity,
  }) async {
    try {
      final speedMph = math.max(0, position.speed * 2.23694);
      final payload = <String, dynamic>{
        'lat': position.latitude,
        'lng': position.longitude,
        'speed': double.parse(speedMph.toStringAsFixed(1)),
        'heading': position.heading.isFinite ? position.heading : 0,
        'accuracy': position.accuracy,
        if (currentCity != null && currentCity.isNotEmpty) 'currentCity': currentCity,
        if (currentCity != null && currentCity.isNotEmpty) 'city': currentCity,
        if (loadId != null && loadId.isNotEmpty) 'loadId': loadId,
      };

      if (loadId != null && loadId.isNotEmpty) {
        return await PortalApi.post('/driver/loads/$loadId/location', payload);
      }
      return await PortalApi.post('/driver/location', payload);
    } catch (_) {
      return null;
    }
  }

  /// Calculates accurate straight-line distance in miles via Geolocator/Haversine.
  static double distanceMiles(double lat1, double lng1, double lat2, double lng2) {
    final meters = Geolocator.distanceBetween(lat1, lng1, lat2, lng2);
    return meters / 1609.344;
  }

  /// Decodes Google encoded polyline string into a list of [LatLng] points.
  static List<LatLng> decodePolyline(String? encoded) {
    if (encoded == null || encoded.isEmpty) return const [];
    final List<LatLng> poly = [];
    int index = 0;
    int lat = 0;
    int lng = 0;

    while (index < encoded.length) {
      int b;
      int shift = 0;
      int result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      final dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      final dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      poly.add(LatLng(lat / 1e5, lng / 1e5));
    }
    return poly;
  }

  /// Computes route polyline, miles, and ETA using Google Routes API v2.
  static Future<({List<LatLng> points, double miles, String etaText})?> fetchGoogleRoute({
    required LatLng origin,
    required LatLng destination,
  }) async {
    try {
      final res = await http
          .post(
            Uri.parse('https://routes.googleapis.com/directions/v2:computeRoutes'),
            headers: {
              'Content-Type': 'application/json',
              'X-Goog-Api-Key': googleMapsApiKey,
              'X-Goog-FieldMask': 'routes.distanceMeters,routes.duration,routes.polyline.encodedPolyline',
            },
            body: jsonEncode({
              'origin': {
                'location': {
                  'latLng': {'latitude': origin.latitude, 'longitude': origin.longitude},
                },
              },
              'destination': {
                'location': {
                  'latLng': {'latitude': destination.latitude, 'longitude': destination.longitude},
                },
              },
              'travelMode': 'DRIVE',
              'routingPreference': 'TRAFFIC_AWARE',
            }),
          )
          .timeout(const Duration(seconds: 7));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final routes = data['routes'] as List<dynamic>? ?? const [];
        if (routes.isNotEmpty) {
          final route = routes.first as Map<String, dynamic>;
          final meters = (route['distanceMeters'] as num?)?.toDouble() ?? 0;
          final miles = meters / 1609.344;
          final durationStr = (route['duration'] ?? '0s').toString().replaceAll('s', '');
          final totalSecs = int.tryParse(durationStr) ?? 0;
          final totalMins = (totalSecs / 60).round();
          final hrs = totalMins ~/ 60;
          final mins = totalMins % 60;
          final etaText = hrs > 0 ? '${hrs}h ${mins}m' : '${math.max(1, mins)}m';
          final poly = (route['polyline']?['encodedPolyline'] ?? '').toString();
          return (points: decodePolyline(poly), miles: miles, etaText: etaText);
        }
      }
    } catch (_) {
      // Fall back to direct Haversine when offline or API restricted
    }

    final estMiles = distanceMiles(
          origin.latitude,
          origin.longitude,
          destination.latitude,
          destination.longitude,
        ) *
        1.18;
    final minsTotal = ((estMiles / 56.0) * 60).round();
    final hrs = minsTotal ~/ 60;
    final mins = minsTotal % 60;
    return (
      points: [origin, destination],
      miles: estMiles,
      etaText: hrs > 0 ? '${hrs}h ${mins}m' : '${math.max(1, mins)}m',
    );
  }
}
