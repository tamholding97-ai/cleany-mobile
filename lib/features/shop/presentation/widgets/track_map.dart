import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/custom_colors.dart';
import '../../domain/entities/shop_entities.dart';
import 'store_parts.dart';

/// False in widget tests: a drawn map stands in for Google's.
final shopLiveMapProvider = Provider<bool>((ref) => true);

/// Google's encoded polyline → points.
List<LatLng> decodePolyline(String encoded) {
  final out = <LatLng>[];
  var i = 0, lat = 0, lng = 0;
  while (i < encoded.length) {
    for (var k = 0; k < 2; k++) {
      var shift = 0, result = 0, b = 0;
      do {
        b = encoded.codeUnitAt(i++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20 && i < encoded.length);
      final d = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      if (k == 0) {
        lat += d;
      } else {
        lng += d;
      }
    }
    out.add(LatLng(lat / 1e5, lng / 1e5));
  }
  return out;
}

/// The live map: the store, the home, the driver (rotated by heading,
/// moving smoothly between reads) with a bubble, and the route (the
/// server's polyline, else a dashed straight line). The camera keeps the
/// driver and the next stop in view and follows, until the customer
/// moves the map; [TrackMapState.recenter] brings it back.
class TrackMap extends ConsumerStatefulWidget {
  const TrackMap({
    super.key,
    required this.tracking,
    required this.bubble,
    required this.storeName,
    this.bottomInset = 0,
  });

  final ShopTracking tracking;
  final String bubble;
  final String storeName;

  /// The part of the map under the sheet: kept out of the camera's fit.
  final double bottomInset;

  @override
  ConsumerState<TrackMap> createState() => TrackMapState();
}

class TrackMapState extends ConsumerState<TrackMap>
    with SingleTickerProviderStateMixin {
  final _map = Completer<GoogleMapController>();
  late final AnimationController _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..addListener(() => setState(() {}));
  bool _follow = true;
  GeoPoint? _from, _to;
  BitmapDescriptor? _store, _home, _driver, _bubble;
  String? _bubbleText;

  GeoPoint? get _driverAt {
    final a = _from, b = _to;
    if (b == null) return null;
    if (a == null) return b;
    final t = Curves.easeInOut.transform(_move.value);
    return GeoPoint(
      a.lat + (b.lat - a.lat) * t,
      a.lng + (b.lng - a.lng) * t,
      heading: b.heading ?? a.heading,
    );
  }

  @override
  void initState() {
    super.initState();
    _to = widget.tracking.driver?.location;
    unawaited(_icons());
  }

  @override
  void didUpdateWidget(TrackMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final next = widget.tracking.driver?.location;
    if (next != null && next != _to) {
      _from = _driverAt;
      _to = next;
      _move.forward(from: 0);
    }
    if (widget.bubble != _bubbleText) unawaited(_bubbleIcon());
    if (_follow) unawaited(_fit());
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  Future<void> _icons() async {
    final store = await _bitmap(const Size(52, 52), (c, s) {
      _storeIcon(c, s, widget.storeName);
    });
    final home = await _bitmap(const Size(46, 46), _homeIcon);
    final driver = await _bitmap(const Size(46, 46), _scooterIcon);
    if (!mounted) return;
    setState(() {
      _store = store;
      _home = home;
      _driver = driver;
    });
    await _bubbleIcon();
  }

  Future<void> _bubbleIcon() async {
    final text = widget.bubble;
    _bubbleText = text;
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: CustomColors.white,
        ),
      ),
      textDirection: Directionality.of(context),
    )..layout(maxWidth: 240);
    final size = Size(tp.width + 24, tp.height + 18);
    final icon = await _bitmap(size, (c, s) {
      final body = RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, s.width, s.height - 6),
        const Radius.circular(12),
      );
      c.drawRRect(body, Paint()..color = CustomColors.night);
      c.drawPath(
        Path()
          ..moveTo(s.width / 2 - 6, s.height - 6)
          ..lineTo(s.width / 2, s.height)
          ..lineTo(s.width / 2 + 6, s.height - 6)
          ..close(),
        Paint()..color = CustomColors.night,
      );
      tp.paint(c, const Offset(12, 6));
    });
    if (mounted && _bubbleText == text) setState(() => _bubble = icon);
  }

  /// The driver and where it goes next (the store before pickup).
  List<LatLng> _focus() {
    final t = widget.tracking;
    final d = _to;
    final next = t.pickedUp ? t.destination : t.storeLocation;
    return [
      if (d != null) LatLng(d.lat, d.lng),
      if (next != null) LatLng(next.lat, next.lng),
    ];
  }

  Future<void> _fit() async {
    if (!_map.isCompleted) return;
    final pts = _focus();
    if (pts.isEmpty) return;
    final c = await _map.future;
    if (pts.length == 1) {
      await c.animateCamera(CameraUpdate.newLatLngZoom(pts.first, 15));
      return;
    }
    var s = pts.first.latitude, n = s, w = pts.first.longitude, e = w;
    for (final p in pts) {
      s = math.min(s, p.latitude);
      n = math.max(n, p.latitude);
      w = math.min(w, p.longitude);
      e = math.max(e, p.longitude);
    }
    // Room for the sheet: the box stretched downwards.
    final extra = (n - s) * (widget.bottomInset / 300).clamp(0, 1.5);
    await c.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(s - extra - 0.002, w - 0.002),
          northeast: LatLng(n + 0.002, e + 0.002),
        ),
        64,
      ),
    );
  }

  /// Back to following the driver.
  void recenter() {
    _follow = true;
    unawaited(_fit());
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.tracking;
    final d = _driverAt;
    final store = t.storeLocation;
    final home = t.destination;
    final next = t.pickedUp ? home : store;
    final route = t.polyline != null && t.polyline!.isNotEmpty
        ? decodePolyline(t.polyline!)
        : null;
    if (!ref.watch(shopLiveMapProvider)) {
      return const MapPinArt();
    }
    return Listener(
      onPointerDown: (_) => _follow = false,
      child: GoogleMap(
        initialCameraPosition: CameraPosition(
          target: d == null
              ? const LatLng(25.2854, 51.5310)
              : LatLng(d.lat, d.lng),
          zoom: 13.5,
        ),
        style: _style,
        onMapCreated: (c) {
          if (!_map.isCompleted) _map.complete(c);
          unawaited(_fit());
        },
        myLocationButtonEnabled: false,
        zoomControlsEnabled: false,
        mapToolbarEnabled: false,
        compassEnabled: false,
        tiltGesturesEnabled: false,
        gestureRecognizers: {
          Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
        },
        padding: EdgeInsets.only(bottom: widget.bottomInset),
        polylines: {
          if (route != null)
            Polyline(
              polylineId: const PolylineId('route'),
              points: route,
              color: CustomColors.goldInk,
              width: 5,
            )
          else if (d != null && next != null)
            Polyline(
              polylineId: const PolylineId('line'),
              points: [LatLng(d.lat, d.lng), LatLng(next.lat, next.lng)],
              color: CustomColors.goldInk,
              width: 4,
              patterns: [PatternItem.dash(18), PatternItem.gap(12)],
            ),
        },
        markers: {
          if (store != null && _store != null)
            Marker(
              markerId: const MarkerId('store'),
              position: LatLng(store.lat, store.lng),
              icon: _store!,
              anchor: const Offset(0.5, 0.5),
            ),
          if (home != null && _home != null)
            Marker(
              markerId: const MarkerId('home'),
              position: LatLng(home.lat, home.lng),
              icon: _home!,
              anchor: const Offset(0.5, 0.5),
            ),
          if (d != null && _driver != null)
            Marker(
              markerId: const MarkerId('driver'),
              position: LatLng(d.lat, d.lng),
              icon: _driver!,
              rotation: d.heading ?? 0,
              flat: true,
              anchor: const Offset(0.5, 0.5),
              zIndexInt: 2,
            ),
          if (d != null && _bubble != null)
            Marker(
              markerId: const MarkerId('bubble'),
              position: LatLng(d.lat, d.lng),
              icon: _bubble!,
              anchor: const Offset(0.5, 1.9),
              zIndexInt: 3,
            ),
        },
      ),
    );
  }
}

Future<BitmapDescriptor> _bitmap(
  Size size,
  void Function(Canvas c, Size s) paint,
) async {
  const ratio = 3.0;
  final rec = ui.PictureRecorder();
  final c = Canvas(rec)..scale(ratio);
  paint(c, size);
  final img = await rec.endRecording().toImage(
    (size.width * ratio).ceil(),
    (size.height * ratio).ceil(),
  );
  final bytes = await img.toByteData(format: ui.ImageByteFormat.png);
  return BitmapDescriptor.bytes(
    bytes!.buffer.asUint8List(),
    width: size.width,
    height: size.height,
  );
}

void _storeIcon(Canvas c, Size s, String name) {
  final r = RRect.fromRectAndRadius(
    Offset.zero & s,
    Radius.circular(s.width * 0.3),
  );
  c.drawRRect(r, Paint()..color = CustomColors.card);
  final inner = r.deflate(3);
  c.drawRRect(
    inner,
    Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFE6CD98), CustomColors.gold, Color(0xFFA9853F)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(inner.outerRect),
  );
  final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  final initials = words.take(2).map((w) => w.characters.first).join();
  final tp = TextPainter(
    text: TextSpan(
      text: initials.toUpperCase(),
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        color: CustomColors.night,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(c, Offset((s.width - tp.width) / 2, (s.height - tp.height) / 2));
}

void _homeIcon(Canvas c, Size s) {
  final o = Offset(s.width / 2, s.height / 2);
  c.drawCircle(o, s.width / 2, Paint()..color = CustomColors.card);
  c.drawCircle(o, s.width / 2 - 3, Paint()..color = CustomColors.night);
  final data = AppIcon.homeOn.data;
  if (data == null) return;
  final tp = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(data.codePoint),
      style: TextStyle(
        fontFamily: data.fontFamily,
        fontSize: 22,
        color: CustomColors.gold,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  tp.paint(c, o - Offset(tp.width / 2, tp.height / 2));
}

/// A scooter seen from above, pointing up (north): rotated by heading.
void _scooterIcon(Canvas c, Size s) {
  final o = Offset(s.width / 2, s.height / 2);
  c.drawCircle(o, s.width / 2, Paint()..color = const Color(0x33C9A86A));
  c.drawCircle(o, s.width / 2 - 6, Paint()..color = CustomColors.card);
  final ink = Paint()..color = CustomColors.night;
  // Wheels, front and back.
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: o.translate(0, -12), width: 5, height: 8),
      const Radius.circular(2.5),
    ),
    ink,
  );
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: o.translate(0, 12), width: 6, height: 8),
      const Radius.circular(3),
    ),
    ink,
  );
  // Body and handlebar.
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: o, width: 9, height: 20),
      const Radius.circular(4.5),
    ),
    ink,
  );
  c.drawLine(
    o.translate(-8, -8),
    o.translate(8, -8),
    Paint()
      ..color = CustomColors.night
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round,
  );
  // The rider's helmet, and the box behind.
  c.drawCircle(o.translate(0, -1), 4.6, Paint()..color = CustomColors.gold);
  c.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromCenter(center: o.translate(0, 8), width: 12, height: 7),
      const Radius.circular(2),
    ),
    Paint()..color = CustomColors.goldInk,
  );
}

/// Calm, warm map tones (Cleany's paper), labels kept.
const _style = '''
[
 {"elementType":"geometry","stylers":[{"color":"#f3eee6"}]},
 {"elementType":"labels.text.fill","stylers":[{"color":"#6f6357"}]},
 {"elementType":"labels.text.stroke","stylers":[{"color":"#faf7f2"}]},
 {"featureType":"poi","stylers":[{"visibility":"off"}]},
 {"featureType":"transit","stylers":[{"visibility":"off"}]},
 {"featureType":"road","elementType":"geometry","stylers":[{"color":"#fffdfa"}]},
 {"featureType":"road.arterial","elementType":"geometry","stylers":[{"color":"#ffffff"}]},
 {"featureType":"road.highway","elementType":"geometry","stylers":[{"color":"#ebe4d9"}]},
 {"featureType":"water","elementType":"geometry","stylers":[{"color":"#d9e4ea"}]},
 {"featureType":"landscape.natural","elementType":"geometry","stylers":[{"color":"#ede6da"}]}
]
''';
