import 'package:cleany/app/providers/boot_provider.dart';
import 'package:cleany/features/catalog/data/repositories/sample_catalog_repository.dart';
import 'package:cleany/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/sample_config.dart';

void main() {
  Future<bool> anyOwn(bool isNoor) async {
    final repo = SampleCatalogRepository(isSampleCustomer: () async => isNoor);
    final reviews = (await repo.getReviews('cleany')).dataOrNull!.items;
    return reviews.any((r) => r.own);
  }

  test('the seeded reviews are the signed-in sample member\'s', () async {
    expect(await anyOwn(true), isTrue);
    expect(await anyOwn(false), isFalse);
  });

  Future<bool> shopTab(Map<String, dynamic> config) async {
    final c = ProviderContainer(
      overrides: [
        sampleConfigOverride,
        catalogRepositoryProvider.overrideWith(
          (ref) => SampleCatalogRepository(rawConfig: config),
        ),
      ],
    );
    addTearDown(c.dispose);
    await c.read(dashboardConfigProvider.future);
    return c.read(shopEnabledProvider);
  }

  test('the Shop tab follows the config', () async {
    expect(
      await shopTab({
        'shop': {'enabled': true},
      }),
      isTrue,
    );
    // Nothing said about the Shop: no Shop (nothing guessed).
    expect(await shopTab({}), isFalse);
    expect(
      await shopTab({
        'shop': {'enabled': false},
      }),
      isFalse,
    );
  });
}
