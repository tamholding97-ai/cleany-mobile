import 'package:cleany/app/providers/locale_provider.dart';
import 'package:cleany/features/shop/presentation/providers/shop_search_provider.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/sample_config.dart';

class _NoLocale extends LocaleController {
  @override
  Locale? build() => null;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('finds products in English and Arabic', () {
    expect(searchShop('detergent').products.first, 'detergent');
    expect(searchShop('منظف الزجاج').products.first, 'glass');
    expect(searchShop('oud').products.first, 'roomspray');
    expect(searchShop('معطر').shopCats, contains('fragrance'));
  });

  test('every word must start a word of the entry', () {
    expect(searchShop('xyz').products, isEmpty);
    expect(searchShop('kitchen deg').products.first, 'kitchen');
  });

  test('normalises Arabic spellings and the article', () {
    expect(searchShop('الغسيل').products, isNotEmpty);
    expect(shopNorm('شمعة'), 'شمعه');
  });

  test('shopSearchProvider keeps its shape', () async {
    final container = ProviderContainer.test(
      overrides: [
        sampleConfigOverride,
        localeProvider.overrideWith(_NoLocale.new),
      ],
    );
    final hits = await container.read(shopSearchProvider('oud').future);
    expect(hits, isNotEmpty);
    expect(hits.any((h) => h.isCategory && h.id == 'fragrance'), isTrue);
    expect(hits.first.price, isNotNull);
  });
}
