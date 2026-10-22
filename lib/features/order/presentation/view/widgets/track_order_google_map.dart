import 'dart:async';

import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/features/order/domain/use_case/fetch_tracking_use_case.dart';
import 'package:Cleany/main.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Doha, Qatar — fallback when address is missing or geocoding fails.
const LatLng _kDefaultLatLng = LatLng(25.2854, 51.5310);

class TrackOrderGoogleMap extends StatefulWidget {
  const TrackOrderGoogleMap({
    super.key,
    required this.order,
    required this.onMapTap,
    this.mapHeightIsExpanded = false,
  });

  final Order order;
  final VoidCallback onMapTap;

  /// Slightly different camera behavior when the map fills the screen.
  final bool mapHeightIsExpanded;

  @override
  State<TrackOrderGoogleMap> createState() => _TrackOrderGoogleMapState();
}

class _TrackOrderGoogleMapState extends State<TrackOrderGoogleMap> {
  GoogleMapController? _controller;
  Timer? _timer;

  LatLng _delivery = _kDefaultLatLng;
  LatLng? _driver;
  LatLng? _firstDriver;
  bool _deliveryGeocoded = false;

  @override
  void initState() {
    super.initState();
    _resolveDeliveryAddress();
    _startPolling();
  }

  void _startPolling() {
    final id = widget.order.id;
    if (id == null) return;
    _pollOnce();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _pollOnce());
  }

  Future<void> _pollOnce() async {
    final id = widget.order.id;
    if (id == null || !mounted) return;
    final res = await getIt<FetchTrackingUseCase>().call(id);
    res.fold((_) {}, (pos) {
      if (pos == null || !mounted) return;
      final ll = pos.latLng;
      setState(() {
        _driver = ll;
        _firstDriver ??= ll;
      });
      _moveCameraToDriver();
    });
  }

  Future<void> _resolveDeliveryAddress() async {
    final addr = widget.order.address?.trim();
    if (addr == null || addr.isEmpty) {
      setState(() => _deliveryGeocoded = true);
      return;
    }
    try {
      final locations = await locationFromAddress(addr);
      if (!mounted || locations.isEmpty) {
        setState(() => _deliveryGeocoded = true);
        return;
      }
      final loc = locations.first;
      setState(() {
        _delivery = LatLng(loc.latitude, loc.longitude);
        _deliveryGeocoded = true;
      });
    } catch (_) {
      if (mounted) setState(() => _deliveryGeocoded = true);
    }
  }

  void _moveCameraToDriver() {
    final d = _driver;
    if (d == null || _controller == null || !mounted) return;
    final zoom = widget.mapHeightIsExpanded ? 15.5 : 15.0;
    _controller!.animateCamera(CameraUpdate.newLatLngZoom(d, zoom));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Set<Marker> get _markers => {
        Marker(
          markerId: const MarkerId('delivery'),
          position: _delivery,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(title: 'Delivery'.tr),
        ),
        if (_driver != null)
          Marker(
            markerId: const MarkerId('driver'),
            position: _driver!,
            icon:
                BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
            infoWindow: InfoWindow(title: 'Driver'.tr),
          ),
      };

  /// Static line: first sampled driver position → customer address (does not redraw each tick).
  Set<Polyline> get _polylines {
    if (!_deliveryGeocoded) return {};
    final first = _firstDriver;
    if (first == null) return {};
    return {
      Polyline(
        polylineId: const PolylineId('static_route'),
        color: const Color(0xFF2563EB),
        width: 4,
        points: [first, _delivery],
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final target = _driver ?? _delivery;
    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: target,
        zoom: 14,
      ),
      onMapCreated: (c) {
        _controller = c;
        c.animateCamera(CameraUpdate.newLatLngZoom(target, 14));
      },
      markers: _markers,
      polylines: _polylines,
      onTap: (_) => widget.onMapTap(),
      myLocationButtonEnabled: false,
      zoomControlsEnabled: widget.mapHeightIsExpanded,
      mapToolbarEnabled: false,
      compassEnabled: widget.mapHeightIsExpanded,
    );
  }
}
