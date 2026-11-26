import 'package:cleany/core/utils/i18n.dart' show Bilingual;
import 'package:cleany/features/shop/domain/entities/shop_entities.dart';
import 'package:cleany/features/shop/presentation/providers/shop_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Owner, 26 Nov: the Cleany Mart page always, even with Cleany's shop
/// alone; today's single-shop page only when the server lists none.
void main() {
  Future<bool> multi(List<Storefront> stores) async {
    final c = ProviderContainer(
      overrides: [shopStoresProvider.overrideWith((ref) async => stores)],
    );
    addTearDown(c.dispose);
    await c.read(shopStoresProvider.future);
    return c.read(shopMultiStoreProvider);
  }

  test("Cleany's shop alone: the Mart page", () async {
    expect(
      await multi(const [
        Storefront(
          id: 'cleany',
          name: Bilingual('Cleany Shop', 'متجر كلين'),
          open: true,
        ),
      ]),
      isTrue,
    );
  });

  test('no shop listed: the single-shop page', () async {
    expect(await multi(const []), isFalse);
  });
}
