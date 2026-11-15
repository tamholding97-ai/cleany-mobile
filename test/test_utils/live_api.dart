import 'dart:convert';
import 'dart:io';

import 'package:cleany/features/booking/domain/kit/booking_kit.dart';
import 'package:cleany/features/catalog/data/repositories/api_catalog_repository.dart';
import 'package:cleany/features/catalog/domain/entities/catalog.dart';

/// Real public replies from app-api.cleany.qa (14 Nov 2026):
/// `GET /catalog?include=types,providers`, `/booking/form`, `/app/config`,
/// `/companies`, `/support` and `/areas` (each reply's `data`).
Map<String, dynamic> live() => jsonDecode(
  File('test/fixtures/api/live_2026-11-14.json').readAsStringSync(),
) as Map<String, dynamic>;

Map<String, dynamic> liveOf(String key) => live()[key] as Map<String, dynamic>;

/// The live catalogue, built as the app builds it in API mode.
Catalog liveCatalog() {
  final l = live();
  final companies = l['companies'] as Map<String, dynamic>;
  return buildCatalog(
    root: l['catalog'] as Map<String, dynamic>,
    companies: [
      for (final x in companies['items'] as List) x as Map<String, dynamic>,
    ],
    now: DateTime.utc(2026, 11, 14),
  );
}

/// `GET /booking/form` as the live server answered it on 16 Nov 2026:
/// `workers` in each family's `property` step, `limits.fields`,
/// `limits.saved_address`, `limits.cancel_note`, `options.access_suggestions`
/// and `request_suggestions`.
Map<String, dynamic> liveForm16() => jsonDecode(
  File('test/fixtures/api/booking_form_live_2026-11-16.json')
      .readAsStringSync(),
) as Map<String, dynamic>;

/// Puts the live server's booking form in place of the demo kit (API
/// mode); undo with `BK.useSampleRules`. [latest]: the 16 Nov form.
void useLiveServerKit({bool latest = false}) {
  final l = live();
  final catalog = liveCatalog();
  BK.useServerKit(
    form: latest ? liveForm16() : l['form'] as Map<String, dynamic>,
    catalog: l['catalog'] as Map<String, dynamic>,
    rates: catalog.cleany.typeRates ?? const {},
  );
}
