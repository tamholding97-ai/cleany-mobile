import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:geolocator/geolocator.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:cleany/core/services/location_service.dart';

/// Location on and allowed, but a fix that never comes — a browser with
/// location services off answers just like this.
class _NoFix extends GeolocatorPlatform with MockPlatformInterfaceMixin {
  @override
  Future<bool> isLocationServiceEnabled() async => true;

  @override
  Future<LocationPermission> checkPermission() async =>
      LocationPermission.whileInUse;

  @override
  Future<Position?> getLastKnownPosition({
    bool forceLocationManager = false,
  }) async => null;

  @override
  Future<Position> getCurrentPosition({LocationSettings? locationSettings}) =>
      Completer<Position>().future;
}

void main() {
  late GeolocatorPlatform original;
  setUp(() {
    original = GeolocatorPlatform.instance;
    GeolocatorPlatform.instance = _NoFix();
  });
  tearDown(() => GeolocatorPlatform.instance = original);

  testWidgets("no fix: gives up (null) instead of waiting — lists don't hang", (
    tester,
  ) async {
    LatLng? result = (lat: 0, lng: 0);
    var done = false;
    unawaited(
      const LocationService().current().then((v) {
        result = v;
        done = true;
      }),
    );
    await tester.pump(const Duration(seconds: 11));
    expect(done, isTrue);
    expect(result, isNull);
  });

  testWidgets('asked for by the member: a longer wait, still bounded', (
    tester,
  ) async {
    var done = false;
    unawaited(
      const LocationService().current(ask: true).then((_) => done = true),
    );
    await tester.pump(const Duration(seconds: 20));
    expect(done, isFalse);
    await tester.pump(const Duration(seconds: 11));
    expect(done, isTrue);
  });
}
