import 'package:cleany/features/catalog/data/repositories/device_activity_store.dart';
import 'package:cleany/features/catalog/domain/entities/catalog_activity.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/hive_test_utils.dart';

/// The pop-up's last showing survives a restart (QA r5: shown twice in a
/// day).
void main() {
  test('kept on the device, read back by the next start', () async {
    final hive = MemoryHiveService();
    final first = DeviceActivityStore(hive);
    await first.ready;
    final shown = DateTime.utc(2026, 11, 15, 9);
    first.write(
      'c:1',
      CatalogActivity(
        shownAt: shown,
        viewed: ViewedService(
          category: 'deep_cleaning',
          type: 'deep_home',
          at: shown,
        ),
        searches: const ['sofa'],
      ),
    );
    await Future<void>.delayed(Duration.zero);
    final next = DeviceActivityStore(hive);
    await next.ready;
    final a = next.read('c:1');
    expect(a.shownAt, shown);
    expect(a.viewed?.type, 'deep_home');
    expect(a.searches, ['sofa']);
    expect(next.read('c:2').shownAt, isNull);
  });
}
