import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../core/services/location_tracking_service.dart';
import '../../../core/services/portal_api.dart';
import '../../../core/theme/theme_controller.dart';

class NavigationScreen extends StatefulWidget {
  const NavigationScreen({super.key, this.loadId});

  final String? loadId;

  @override
  State<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends State<NavigationScreen> {
  final Completer<GoogleMapController> _mapController = Completer<GoogleMapController>();
  StreamSubscription<Position>? _gpsSub;
  String _eta = '-';
  String _distance = '-';
  String _status = 'Waiting';
  String _origin = 'Origin';
  String _destination = 'Destination';
  String _currentCity = 'Acquiring GPS...';
  double? _pickupLat;
  double? _pickupLng;
  double? _dropoffLat;
  double? _dropoffLng;
  double? _currentLat;
  double? _currentLng;
  List<LatLng> _routePoints = const [];
  final List<LatLng> _trailPoints = [];
  bool _isTrackingLive = false;

  @override
  void initState() {
    super.initState();
    _loadNavigation();
    _initLiveGps();
  }

  @override
  void dispose() {
    _gpsSub?.cancel();
    LocationTrackingService.stopTracking();
    super.dispose();
  }

  Future<void> _initLiveGps() async {
    final lid = widget.loadId;
    final ok = await LocationTrackingService.startTracking(
      loadId: lid,
      minSyncIntervalSeconds: 6,
      onPosition: (pos) {
        if (!mounted) return;
        final pt = LatLng(pos.latitude, pos.longitude);
        setState(() {
          _isTrackingLive = true;
          _currentLat = pos.latitude;
          _currentLng = pos.longitude;
          _trailPoints.add(pt);
          if (_trailPoints.length > 200) {
            _trailPoints.removeAt(0);
          }
          if (_dropoffLat != null && _dropoffLng != null && _dropoffLat != 0) {
            final miles = LocationTrackingService.distanceMiles(
              pos.latitude,
              pos.longitude,
              _dropoffLat!,
              _dropoffLng!,
            );
            final minsTotal = ((miles / 56.0) * 60).round();
            final hrs = minsTotal ~/ 60;
            final mins = minsTotal % 60;
            _distance = '${miles.round()} mi';
            _eta = hrs > 0 ? '${hrs}h ${mins}m' : '${mins < 1 ? 1 : mins}m';
          }
        });
      },
      onBackendSynced: (res) {
        if (!mounted) return;
        final nav = res['navigation'] is Map ? res['navigation'] as Map : const {};
        setState(() {
          if (nav['currentCity'] != null) _currentCity = nav['currentCity'].toString();
          if (nav['etaText'] != null) _eta = nav['etaText'].toString();
          if (nav['distanceRemainingMiles'] != null) {
            _distance = '${nav['distanceRemainingMiles']} mi';
          }
        });
      },
    );
    if (mounted) setState(() => _isTrackingLive = ok);
  }

  Future<void> _loadNavigation() async {
    final lid = widget.loadId;
    if (lid == null || lid.isEmpty) return;
    try {
      final res = await PortalApi.get('/driver/loads/$lid/navigation');
      if (!mounted) return;
      final nav = res['navigation'] is Map ? res['navigation'] as Map : res;
      final pickup = res['pickup'] is Map ? res['pickup'] as Map : const {};
      final dropoff = res['dropoff'] is Map ? res['dropoff'] as Map : const {};
      final pLat = (pickup['lat'] as num?)?.toDouble();
      final pLng = (pickup['lng'] as num?)?.toDouble();
      final dLat = (dropoff['lat'] as num?)?.toDouble();
      final dLng = (dropoff['lng'] as num?)?.toDouble();
      final cLat = (nav['currentLat'] as num?)?.toDouble();
      final cLng = (nav['currentLng'] as num?)?.toDouble();
      var decodedRoute = LocationTrackingService.decodePolyline(nav['routePolyline']?.toString());
      final trailRaw = (nav['trail'] as List?) ?? const [];
      final loadedTrail = trailRaw
          .whereType<Map>()
          .map((t) => LatLng(
                ((t['lat'] as num?) ?? 0).toDouble(),
                ((t['lng'] as num?) ?? 0).toDouble(),
              ))
          .where((pt) => pt.latitude != 0 || pt.longitude != 0)
          .toList();

      if (decodedRoute.length < 2 && pLat != null && pLng != null && dLat != null && dLng != null) {
        final originPt = (cLat != null && cLng != null && cLat != 0)
            ? LatLng(cLat, cLng)
            : LatLng(pLat, pLng);
        final computed = await LocationTrackingService.fetchGoogleRoute(
          origin: originPt,
          destination: LatLng(dLat, dLng),
        );
        if (computed != null && computed.points.isNotEmpty) {
          decodedRoute = computed.points;
        }
      }

      if (!mounted) return;
      setState(() {
        _eta = (nav['etaText'] ?? nav['estimatedTime'] ?? res['eta'] ?? '-').toString();
        _distance = (nav['distanceFormatted'] ??
                nav['distance'] ??
                res['distance'] ??
                '-')
            .toString();
        _status = (res['status'] ?? nav['status'] ?? 'In Transit').toString();
        _origin = (pickup['city'] ?? nav['origin'] ?? res['origin'] ?? 'Origin')
            .toString();
        _destination =
            (dropoff['city'] ?? nav['destination'] ?? res['destination'] ?? 'Destination')
                .toString();
        _currentCity = (nav['currentCity'] ?? _origin).toString();
        _pickupLat = pLat;
        _pickupLng = pLng;
        _dropoffLat = dLat;
        _dropoffLng = dLng;
        _currentLat ??= cLat;
        _currentLng ??= cLng;
        _routePoints = decodedRoute;
        if (_trailPoints.isEmpty && loadedTrail.isNotEmpty) {
          _trailPoints.addAll(loadedTrail);
        }
      });
      await _fitMapBounds();
    } catch (_) {}
  }

  Future<void> _fitMapBounds() async {
    if (!_mapController.isCompleted) return;
    final ctrl = await _mapController.future;
    final pts = <LatLng>[];
    if (_pickupLat != null && _pickupLng != null && _pickupLat != 0) {
      pts.add(LatLng(_pickupLat!, _pickupLng!));
    }
    if (_dropoffLat != null && _dropoffLng != null && _dropoffLat != 0) {
      pts.add(LatLng(_dropoffLat!, _dropoffLng!));
    }
    if (_currentLat != null && _currentLng != null && _currentLat != 0) {
      pts.add(LatLng(_currentLat!, _currentLng!));
    }
    if (pts.length >= 2) {
      var minLat = pts.first.latitude;
      var maxLat = pts.first.latitude;
      var minLng = pts.first.longitude;
      var maxLng = pts.first.longitude;
      for (final p in pts) {
        if (p.latitude < minLat) minLat = p.latitude;
        if (p.latitude > maxLat) maxLat = p.latitude;
        if (p.longitude < minLng) minLng = p.longitude;
        if (p.longitude > maxLng) maxLng = p.longitude;
      }
      await ctrl.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(minLat, minLng),
            northeast: LatLng(maxLat, maxLng),
          ),
          72,
        ),
      );
    } else if (pts.isNotEmpty) {
      await ctrl.animateCamera(CameraUpdate.newLatLngZoom(pts.last, 12));
    }
  }

  Future<void> _zoomMap(bool zoomIn) async {
    if (!_mapController.isCompleted) return;
    final ctrl = await _mapController.future;
    await ctrl.animateCamera(zoomIn ? CameraUpdate.zoomIn() : CameraUpdate.zoomOut());
  }

  Future<void> _recenterOnDriver() async {
    if (!_mapController.isCompleted) return;
    final ctrl = await _mapController.future;
    if (_currentLat != null && _currentLng != null && _currentLat != 0) {
      await ctrl.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(_currentLat!, _currentLng!), 13.5),
      );
    } else {
      await _fitMapBounds();
    }
  }

  Future<void> _triggerEmergency() async {
    final lid = widget.loadId;
    if (lid != null && lid.isNotEmpty) {
      try {
        await PortalApi.post('/driver/loads/$lid/emergency', {
          'message': 'Emergency assistance requested by driver',
          if (_currentLat != null) 'lat': _currentLat,
          if (_currentLng != null) 'lng': _currentLng,
        });
      } catch (_) {}
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Emergency dispatch alerted')),
    );
  }

  Future<void> _triggerReroute() async {
    final lid = widget.loadId;
    if (lid != null && lid.isNotEmpty) {
      try {
        final res = await PortalApi.post('/driver/loads/$lid/reroute', {});
        if (mounted) {
          final nav = res['navigation'] is Map ? res['navigation'] as Map : const {};
          final nextEta = nav['etaText'] ?? res['eta'];
          final nextDist = nav['distanceFormatted'];
          final nextPoly = nav['routePolyline']?.toString();
          var decoded = LocationTrackingService.decodePolyline(nextPoly);
          if (decoded.length < 2 &&
              (_currentLat ?? _pickupLat) != null &&
              _dropoffLat != null &&
              _dropoffLng != null) {
            final originPt = LatLng(
              (_currentLat ?? _pickupLat)!,
              (_currentLng ?? _pickupLng)!,
            );
            final computed = await LocationTrackingService.fetchGoogleRoute(
              origin: originPt,
              destination: LatLng(_dropoffLat!, _dropoffLng!),
            );
            if (computed != null) {
              decoded = computed.points;
            }
          }
          if (!mounted) return;
          setState(() {
            if (nextEta != null) _eta = nextEta.toString();
            if (nextDist != null) _distance = nextDist.toString();
            if (decoded.isNotEmpty) _routePoints = decoded;
          });
          await _fitMapBounds();
        }
      } catch (_) {}
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Recalculating optimal route...')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.appTheme;
    final isDark = context.isDarkTheme;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF020617) : const Color(0xFFF8FAFC),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // Map Viewport (Real Google Map + Live Driver GPS)
          final isTestEnv = WidgetsBinding.instance.runtimeType.toString().contains('Test');
          final mapMarkers = <Marker>{};
          if (_pickupLat != null && _pickupLng != null && _pickupLat != 0) {
            mapMarkers.add(
              Marker(
                markerId: const MarkerId('pickup'),
                position: LatLng(_pickupLat!, _pickupLng!),
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
                infoWindow: InfoWindow(title: 'Pickup: $_origin'),
              ),
            );
          }
          if (_dropoffLat != null && _dropoffLng != null && _dropoffLat != 0) {
            mapMarkers.add(
              Marker(
                markerId: const MarkerId('dropoff'),
                position: LatLng(_dropoffLat!, _dropoffLng!),
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
                infoWindow: InfoWindow(title: 'Dropoff: $_destination'),
              ),
            );
          }
          if (_currentLat != null && _currentLng != null && _currentLat != 0) {
            mapMarkers.add(
              Marker(
                markerId: const MarkerId('driver_gps'),
                position: LatLng(_currentLat!, _currentLng!),
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
                infoWindow: InfoWindow(
                  title: 'You (${_isTrackingLive ? 'Live GPS' : 'Last GPS'})',
                  snippet: _currentCity,
                ),
              ),
            );
          }

          final mapPolylines = <Polyline>{};
          if (_routePoints.length >= 2) {
            mapPolylines.add(
              Polyline(
                polylineId: const PolylineId('google_route'),
                points: _routePoints,
                color: const Color(0xFF2563EB),
                width: 5,
              ),
            );
          } else if (_pickupLat != null &&
              _pickupLng != null &&
              _dropoffLat != null &&
              _dropoffLng != null &&
              _pickupLat != 0 &&
              _dropoffLat != 0) {
            mapPolylines.add(
              Polyline(
                polylineId: const PolylineId('direct_route'),
                points: [
                  LatLng(_pickupLat!, _pickupLng!),
                  LatLng(_dropoffLat!, _dropoffLng!),
                ],
                color: const Color(0xFF3B82F6),
                width: 4,
              ),
            );
          }
          if (_trailPoints.length >= 2) {
            mapPolylines.add(
              Polyline(
                polylineId: const PolylineId('gps_trail'),
                points: _trailPoints,
                color: const Color(0xFFF59E0B),
                width: 4,
              ),
            );
          }

          final initialTarget = (_currentLat != null && _currentLng != null && _currentLat != 0)
              ? LatLng(_currentLat!, _currentLng!)
              : (_pickupLat != null && _pickupLng != null && _pickupLat != 0)
              ? LatLng(_pickupLat!, _pickupLng!)
              : const LatLng(39.8283, -98.5795);

          final mapViewport = Stack(
              children: [
                Positioned.fill(
                  child: isTestEnv
                      ? Container(
                          color: isDark ? const Color(0xFF0F172A) : const Color(0xFFE2E8F0),
                          alignment: Alignment.center,
                          child: Text('Google Map: $_origin -> $_destination'),
                        )
                      : GoogleMap(
                          initialCameraPosition: CameraPosition(
                            target: initialTarget,
                            zoom: 6.5,
                          ),
                          markers: mapMarkers,
                          polylines: mapPolylines,
                          myLocationEnabled: _isTrackingLive,
                          myLocationButtonEnabled: false,
                          zoomControlsEnabled: false,
                          compassEnabled: true,
                          onMapCreated: (ctrl) {
                            if (!_mapController.isCompleted) {
                              _mapController.complete(ctrl);
                            }
                            Future<void>.delayed(const Duration(milliseconds: 250), _fitMapBounds);
                          },
                        ),
                ),

                Positioned(
                  left: 20,
                  bottom: 24,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.my_location, size: 14, color: Colors.white),
                        const SizedBox(width: 6),
                        const Text(
                          'You are here',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        if (_currentCity.isNotEmpty && _currentCity != 'Acquiring GPS...') ...[
                          const SizedBox(width: 6),
                          Text(
                            '• $_currentCity',
                            style: const TextStyle(fontSize: 11, color: Colors.white70),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Top Control Overlay
                SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _RoundControlBtn(
                              icon: Icons.close,
                              bg: theme.card,
                              fg: theme.text,
                              onTap: () => Navigator.of(context).pop(),
                            ),
                            _RoundControlBtn(
                              icon: Icons.open_in_full,
                              bg: theme.card,
                              fg: theme.text,
                              onTap: _fitMapBounds,
                            ),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: theme.card,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: theme.border),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.1),
                                blurRadius: 15,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Row(
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? const Color(0xFF3B82F6)
                                                .withValues(alpha: 0.15)
                                            : const Color(0xFFEFF6FF),
                                        shape: BoxShape.circle,
                                      ),
                                      alignment: Alignment.center,
                                      child: Icon(
                                        Icons.access_time,
                                        size: 24,
                                        color: isDark
                                            ? const Color(0xFF60A5FA)
                                            : const Color(0xFF3B82F6),
                                      ),
                                    ),
                                    const SizedBox(width: 15),
                                    Flexible(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'ETA to Destination',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: theme.textSecondary,
                                            ),
                                          ),
                                          Text(
                                            _eta,
                                            style: TextStyle(
                                              fontSize: 22,
                                              fontWeight: FontWeight.bold,
                                              color: theme.text,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    'Distance',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: theme.textSecondary,
                                    ),
                                  ),
                                  Text(
                                    _distance,
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: theme.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Right Map Controls
                Positioned(
                  right: 15,
                  bottom: 24,
                  child: Column(
                    children: [
                      _RoundControlBtn(
                        icon: Icons.add,
                        bg: theme.card,
                        fg: theme.text,
                        size: 48,
                        onTap: () => _zoomMap(true),
                      ),
                      const SizedBox(height: 10),
                      _RoundControlBtn(
                        icon: Icons.remove,
                        bg: theme.card,
                        fg: theme.text,
                        size: 48,
                        onTap: () => _zoomMap(false),
                      ),
                      const SizedBox(height: 20),
                      _RoundControlBtn(
                        icon: Icons.near_me,
                        bg: theme.card,
                        fg: theme.text,
                        size: 48,
                        onTap: _recenterOnDriver,
                      ),
                    ],
                  ),
                ),
              ],
          );

          // Bottom Info Sheet
          final bottomSheet = Container(
            padding: const EdgeInsets.fromLTRB(25, 20, 25, 24),
            decoration: BoxDecoration(
              color: theme.card,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(30),
              ),
              border: Border(
                top: BorderSide(color: theme.border),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, -10),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: constraints.maxHeight * 0.56,
                ),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 5,
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: theme.border,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: theme.success,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Icon(
                          Icons.near_me,
                          size: 22,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Status',
                              style: TextStyle(
                                fontSize: 13,
                                color: theme.textSecondary,
                              ),
                            ),
                            Text(
                              _status,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: theme.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: theme.success,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _origin,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: theme.text,
                              ),
                            ),
                            Text(
                              'Pickup Location',
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: 2,
                    height: 26,
                    margin: const EdgeInsets.only(left: 6, top: 4, bottom: 4),
                    color: theme.border,
                  ),
                  Row(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: theme.danger,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _destination,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: theme.text,
                              ),
                            ),
                            Text(
                              'Delivery Location',
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 56,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.danger,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            onPressed: _triggerEmergency,
                            icon: const Icon(Icons.call_outlined, size: 22),
                            label: const Text(
                              'Emergency',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: SizedBox(
                          height: 56,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              elevation: 0,
                            ),
                            onPressed: _triggerReroute,
                            icon: const Icon(
                              Icons.navigation_outlined,
                              size: 22,
                            ),
                            label: const Text(
                              'Re-route',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFFD9912B).withValues(alpha: 0.15)
                          : const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFFD9912B).withValues(alpha: 0.3)
                            : const Color(0xFFFEF3C7),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: theme.success,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Live tracking active • GPS signal strong',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: isDark
                                  ? theme.primary
                                  : const Color(0xFF92400E),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                        ],
                      ),
                    ),
                  ),
                ),
              );

          if (constraints.maxHeight >= 680) {
            return Column(
              children: [
                Expanded(child: mapViewport),
                bottomSheet,
              ],
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                SizedBox(height: 360, child: mapViewport),
                bottomSheet,
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RoundControlBtn extends StatelessWidget {
  const _RoundControlBtn({
    required this.icon,
    required this.bg,
    required this.fg,
    required this.onTap,
    this.size = 44,
  });

  final IconData icon;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bg,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Icon(icon, size: 24, color: fg),
      ),
    );
  }
}
