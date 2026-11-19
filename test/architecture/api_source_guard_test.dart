import 'dart:convert';
import 'dart:io';

import 'package:cleany/features/auth/presentation/pages/auth_gate_page.dart';
import 'package:cleany/features/shop/data/repositories/api_shop_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// docs/api-source-audit.md: business facts on screen come from the API or
/// don't show.
void main() {
  group('auth gate payment line (V-7)', () {
    const methods = [
      {'key': 'cash', 'name': 'Cash', 'available': true},
      {'key': 'card_on_site', 'name': 'Card', 'available': true},
      {'key': 'online', 'name': 'Online', 'available': false},
    ];

    test('cash only: only the cash name', () {
      expect(gatePayNames(methods, cashOnly: true), ['Cash']);
    });

    test('only what the server lists as available', () {
      expect(gatePayNames(methods, cashOnly: false), ['Cash', 'Card']);
    });

    test('no methods from the server: no payment claim', () {
      expect(gatePayNames(const [], cashOnly: true), isEmpty);
    });
  });

  group('Shop "used by our team" (V-15)', () {
    test('comes from usedByTeam, not from bestSeller', () {
      final p = shopProductFromJson({
        'id': 'p1',
        'name': 'Spray',
        'price': 10,
        'bestSeller': true,
        'usedByTeam': false,
      });
      expect(p.team, isFalse);
      final q = shopProductFromJson({
        'id': 'p2',
        'name': 'Cloth',
        'price': 5,
        'usedByTeam': true,
      });
      expect(q.team, isTrue);
    });
  });

  group('ARB: no invented business claims', () {
    final en = jsonDecode(
      File('lib/l10n/app_en.arb').readAsStringSync(),
    ) as Map<String, dynamic>;
    final values = [
      for (final e in en.entries)
        // The sample's own terms (`terms*`) are never shown in API mode.
        if (!e.key.startsWith('@') &&
            !e.key.startsWith('terms') &&
            e.value is String)
          e.value as String,
    ];

    for (final claim in const [
      'by card or online',
      'Pay online, by card',
      'trained Cleany staff',
      'checked by Cleany',
      'checked and signed up by Cleany',
      'usually within minutes',
      "own services can't be cancelled",
      'rescheduled but not cancelled',
      'No VAT is charged in Qatar',
      'until your order is packed',
      'Delivered by the Cleany team',
      'Fully booked this week',
      'may call you',
      "we don't reply",
    ]) {
      test('"$claim" is gone', () {
        expect(values.where((v) => v.contains(claim)), isEmpty);
      });
    }
  });

  test('deleted sample photos are not referenced (owner, 19 Nov)', () {
    final names = RegExp(
      r"'(co-(breeze|cleany|lumen|najma|sahab|wadi)|home-sofa|"
      r'mt-(ac|aluminium|carpentry|ceiling|electrical|painting|parquet|'
      r"plumbing|pool)|svc-(deep|move|office|postfinish|regular))'",
    );
    final hits = [
      for (final f in Directory('lib').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            names.hasMatch(f.readAsStringSync()))
          f.path,
    ];
    expect(hits, isEmpty);
  });
}
