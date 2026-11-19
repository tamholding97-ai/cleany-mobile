import 'dart:async';
import 'dart:typed_data';

import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/core/cache/network_image_cache_manager.dart';
import 'package:cleany/core/widgets/app_image.dart';
import 'package:cleany/core/widgets/icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// A cache whose download never ends (still loading) or fails.
class _Cache extends NetworkImageCacheManager {
  _Cache({this.fail = false});
  final bool fail;

  @override
  Uint8List? peek(String key) => null;

  @override
  Future<Uint8List> getBytes(
    String url, {
    Duration ttl = NetworkImageCacheManager.defaultTtl,
    String? key,
  }) => fail
      ? Future<Uint8List>.error(Exception('offline'))
      : Completer<Uint8List>().future;
}

Future<void> _pump(WidgetTester t, {required Size size, bool fail = false}) =>
    t.pumpWidget(
      ProviderScope(
        overrides: [
          networkImageCacheManagerProvider.overrideWithValue(
            _Cache(fail: fail),
          ),
        ],
        child: MaterialApp(
          home: Center(
            child: SizedBox.fromSize(
              size: size,
              child: const AppImage('https://api.cleany.qa/media/x.webp'),
            ),
          ),
        ),
      ),
    );

/// Owner, 19 Nov: a Cleany placeholder until a picture arrives, then a fade.
void main() {
  testWidgets('loading: the Cleany wordmark on the paper fill', (t) async {
    await _pump(t, size: const Size(200, 150));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(CleanyImagePlaceholder), findsOneWidget);
    expect(find.byType(Logo), findsOneWidget);
  });

  testWidgets('failed: the placeholder stays (no broken icon)', (t) async {
    await _pump(t, size: const Size(200, 150), fail: true);
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(CleanyImagePlaceholder), findsOneWidget);
    expect(find.byType(Logo), findsOneWidget);
    await t.pump(const Duration(seconds: 40)); // let the retry timers run
  });

  testWidgets('a small box (an avatar): the fill only, no wordmark', (t) async {
    await _pump(t, size: const Size(40, 40));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(CleanyImagePlaceholder), findsOneWidget);
    expect(find.byType(Logo), findsNothing);
  });
}
