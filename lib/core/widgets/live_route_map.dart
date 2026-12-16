import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../services/location_tracking_service.dart';

/// Shared live Google Map widget displaying Pickup, Dropoff, encoded or fetched
/// driving route polyline, driver GPS breadcrumbs, and real-time driver pin.
class LiveRouteMap extends StatefulWidget {
  const LiveRouteMap({
    super.key,
    this.pickupLat,
    this.pickupLng,
    this.pickupTitle,
    this.dropoffLat,
    this.dropoffLng,
    this.dropoffTitle,
    this.driverLat,
    this.driverLng,
    this.driverTitle,
    this.driverSubtitle,
    this.encodedPolyline,
    this.trailPoints = const [],
    this.height = 220,
    this.interactive = true,
  });

  final double? pickupLat;
  final double? pickupLng;
  final String? pickupTitle;
  final double? dropoffLat;
  final double? dropoffLng;
  final String? dropoffTitle;
  final double? driverLat;
  final double? driverLng;
  final String? driverTitle;
  final String? driverSubtitle;
  final String? encodedPolyline;
  final List<LatLng> trailPoints;
  final double height;
  final bool interactive;

  @override
  State<LiveRouteMap> createState() => _LiveRouteMapState();
}

class _LiveRouteMapState extends State<LiveRouteMap> {
  final Completer<GoogleMapController> _controller = Completer<GoogleMapController>();
  List<LatLng> _fetchedRoute = const [];
  String _lastRouteKey = '';

  static bool _isValidCoord(double? lat, double? lng) {
    if (lat == null || lng == null || !lat.isFinite || !lng.isFinite) return false;
    return lat != 0 || lng != 0;
  }

  @override
  void initState() {
    super.initState();
    _maybeFetchRoute();
  }

  @override
  void didUpdateWidget(covariant LiveRouteMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.pickupLat != widget.pickupLat ||
        oldWidget.pickupLng != widget.pickupLng ||
        oldWidget.dropoffLat != widget.dropoffLat ||
        oldWidget.dropoffLng != widget.dropoffLng ||
        oldWidget.encodedPolyline != widget.encodedPolyline) {
      _maybeFetchRoute();
    }
    if (oldWidget.driverLat != widget.driverLat ||
        oldWidget.driverLng != widget.driverLng) {
      _fitCamera();
    }
  }

  Future<void> _maybeFetchRoute() async {
    if (WidgetsBinding.instance.runtimeType.toString().contains('Test')) {
      return;
    }
    final decoded = LocationTrackingService.decodePolyline(widget.encodedPolyline);
    if (decoded.length >= 2) {
      if (mounted) {
        setState(() {
          _fetchedRoute = decoded;
        });
      }
      return;
    }
    if (!_isValidCoord(widget.pickupLat, widget.pickupLng) ||
        !_isValidCoord(widget.dropoffLat, widget.dropoffLng)) {
      return;
    }

    final routeKey =
        '${widget.pickupLat},${widget.pickupLng}->${widget.dropoffLat},${widget.dropoffLng}';
    if (_lastRouteKey == routeKey) return;
    _lastRouteKey = routeKey;

    final computed = await LocationTrackingService.fetchGoogleRoute(
      origin: LatLng(widget.pickupLat!, widget.pickupLng!),
      destination: LatLng(widget.dropoffLat!, widget.dropoffLng!),
    );
    if (mounted && computed != null && computed.points.isNotEmpty) {
      setState(() {
        _fetchedRoute = computed.points;
      });
    }
  }

  Future<void> _fitCamera() async {
    if (!_controller.isCompleted) return;
    final ctrl = await _controller.future;
    final points = <LatLng>[];
    if (_isValidCoord(widget.pickupLat, widget.pickupLng)) {
      points.add(LatLng(widget.pickupLat!, widget.pickupLng!));
    }
    if (_isValidCoord(widget.dropoffLat, widget.dropoffLng)) {
      points.add(LatLng(widget.dropoffLat!, widget.dropoffLng!));
    }
    if (_isValidCoord(widget.driverLat, widget.driverLng)) {
      points.add(LatLng(widget.driverLat!, widget.driverLng!));
    }

    if (points.length >= 2) {
      var minLat = points.first.latitude;
      var maxLat = points.first.latitude;
      var minLng = points.first.longitude;
      var maxLng = points.first.longitude;
      for (final p in points) {
        if (p.latitude < minLat) minLat = p.latitude;
        if (p.latitude > maxLat) maxLat = p.latitude;
        if (p.longitude < minLng) minLng = p.longitude;
        if (p.longitude > maxLng) maxLng = p.longitude;
      }
      if ((maxLat - minLat).abs() < 0.002 && (maxLng - minLng).abs() < 0.002) {
        await ctrl.animateCamera(CameraUpdate.newLatLngZoom(points.last, 12));
        return;
      }
      await ctrl.animateCamera(
        CameraUpdate.newLatLngBounds(
          LatLngBounds(
            southwest: LatLng(minLat, minLng),
            northeast: LatLng(maxLat, maxLng),
          ),
          48,
        ),
      );
    } else if (points.length == 1) {
      await ctrl.animateCamera(CameraUpdate.newLatLngZoom(points.first, 11));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTestEnv = WidgetsBinding.instance.runtimeType.toString().contains('Test');
    final hasPickup = _isValidCoord(widget.pickupLat, widget.pickupLng);
    final hasDropoff = _isValidCoord(widget.dropoffLat, widget.dropoffLng);
    final hasDriver = _isValidCoord(widget.driverLat, widget.driverLng);

    final initialCenter = hasDriver
        ? LatLng(widget.driverLat!, widget.driverLng!)
        : hasPickup
        ? LatLng(widget.pickupLat!, widget.pickupLng!)
        : hasDropoff
        ? LatLng(widget.dropoffLat!, widget.dropoffLng!)
        : const LatLng(39.8283, -98.5795);

    final markers = <Marker>{};
    if (hasPickup) {
      markers.add(
        Marker(
          markerId: const MarkerId('pickup'),
          position: LatLng(widget.pickupLat!, widget.pickupLng!),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
          infoWindow: InfoWindow(title: widget.pickupTitle ?? 'Pickup Location'),
        ),
      );
    }
    if (hasDropoff) {
      markers.add(
        Marker(
          markerId: const MarkerId('dropoff'),
          position: LatLng(widget.dropoffLat!, widget.dropoffLng!),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(title: widget.dropoffTitle ?? 'Dropoff Location'),
        ),
      );
    }
    if (hasDriver) {
      markers.add(
        Marker(
          markerId: const MarkerId('driver_gps'),
          position: LatLng(widget.driverLat!, widget.driverLng!),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
          infoWindow: InfoWindow(
            title: widget.driverTitle ?? 'Live Driver GPS',
            snippet: widget.driverSubtitle ?? 'Active location',
          ),
        ),
      );
    }

    final polylines = <Polyline>{};
    final routePoints = _fetchedRoute.length >= 2
        ? _fetchedRoute
        : LocationTrackingService.decodePolyline(widget.encodedPolyline);
    if (routePoints.length >= 2) {
      polylines.add(
        Polyline(
          polylineId: const PolylineId('planned_route'),
          points: routePoints,
          color: const Color(0xFF2563EB),
          width: 5,
        ),
      );
    } else if (hasPickup && hasDropoff) {
      polylines.add(
        Polyline(
          polylineId: const PolylineId('direct_route'),
          points: [
            LatLng(widget.pickupLat!, widget.pickupLng!),
            LatLng(widget.dropoffLat!, widget.dropoffLng!),
          ],
          color: const Color(0xFF3B82F6),
          width: 4,
        ),
      );
    }

    if (widget.trailPoints.length >= 2) {
      polylines.add(
        Polyline(
          polylineId: const PolylineId('gps_trail'),
          points: widget.trailPoints,
          color: const Color(0xFFF59E0B),
          width: 4,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: isTestEnv
            ? Container(
                color: const Color(0xFFE2E8F0),
                alignment: Alignment.center,
                child: const Text('Live Google Map'),
              )
            : GoogleMap(
                initialCameraPosition: CameraPosition(
                  target: initialCenter,
                  zoom: hasDriver || hasPickup || hasDropoff ? 6.5 : 4.0,
                ),
                markers: markers,
                polylines: polylines,
                myLocationEnabled: false,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: false,
                mapToolbarEnabled: true,
                scrollGesturesEnabled: widget.interactive,
                zoomGesturesEnabled: widget.interactive,
                onMapCreated: (ctrl) {
                  if (!_controller.isCompleted) {
                    _controller.complete(ctrl);
                  }
                  Future<void>.delayed(const Duration(milliseconds: 250), _fitCamera);
                },
              ),
      ),
    );
  }
}
