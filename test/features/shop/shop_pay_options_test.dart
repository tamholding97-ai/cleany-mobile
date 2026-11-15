import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/features/shop/data/repositories/api_shop_repository.dart';
import 'package:cleany/features/shop/domain/entities/shop_entities.dart';
import 'package:cleany/features/shop/presentation/pages/checkout_page.dart';
import 'package:flutter_test/flutter_test.dart';

/// `/app/config` `values.shopPaymentMethods` (live 15 Nov): only cash is
/// available.
const _live = [
  {'key': 'cash', 'available': true, 'name': 'Cash on delivery'},
  {'key': 'card_on_delivery', 'available': false, 'name': 'Card on delivery'},
  {'key': 'online', 'available': false, 'name': 'Online'},
];

void main() {
  test('the checkout offers what the server has on', () {
    expect(shopPayOptions(server: _live, cashOnly: false, online: true), [
      ShopPay.cash,
    ]);
    expect(
      shopPayOptions(
        server: [
          for (final m in _live) {...m, 'available': true},
        ],
        cashOnly: false,
        online: false,
      ),
      [ShopPay.cardOnDelivery, ShopPay.cash],
    );
  });

  test('cash only still holds; nothing sent: the app\'s own', () {
    expect(
      shopPayOptions(
        server: [
          for (final m in _live) {...m, 'available': true},
        ],
        cashOnly: true,
        online: true,
      ),
      [ShopPay.cash],
    );
    expect(shopPayOptions(server: const [], cashOnly: false, online: false), [
      ShopPay.cardOnDelivery,
      ShopPay.cash,
    ]);
  });

  test('ALREADY_CANCELLED and CARD_PAYMENT_OFF have their own keys', () {
    expect(shopErrorCode('ALREADY_CANCELLED'), 'already_cancelled');
    expect(shopErrorCode('CARD_PAYMENT_OFF'), 'card_off');
    expect(
      const BadRequestException('x', errorCode: 'card_off').errorCode,
      'card_off',
    );
  });
}
