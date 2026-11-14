import 'package:flutter/widgets.dart';

import '../../../app/router/app_page.dart';
import '../../../app/router/app_routes.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/entities/catalog.dart';
import 'providers/catalog_providers.dart';

/// `startForm`/`startVisit`: every way into the booking form. Opens
/// `/book/customer` with what's already known as query parameters:
/// `provider`, `category`, `types` (comma-separated), `date`, `window` and
/// `intro=1`. The booking feature reads them, shows Good to know when
/// `intro=1`, and gates guests.
void startBooking(
  BuildContext context, {
  String? providerId,
  String? category,
  List<String> types = const [],
  String? date,
  String? window,
}) {
  final query = {
    'provider': ?providerId,
    'category': ?category,
    if (types.isNotEmpty) 'types': types.join(','),
    'date': ?date,
    'window': ?window,
    if (category != null) 'intro': '1',
  };
  context.pushTo(
    Uri(
      path: AppRoutes.bookCustomer,
      queryParameters: query.isEmpty ? null : query,
    ).toString(),
  );
}

/// `startVisit` with one hourly service: its category and type.
void startServiceBooking(
  BuildContext context,
  String serviceId, {
  String? date,
  String? window,
}) {
  final kit = _catalog(context)?.serviceKit(serviceId);
  if (kit == null) return;
  startBooking(
    context,
    providerId: 'cleany',
    category: kit.$1,
    types: [kit.$2],
    date: date,
    window: window,
  );
}

/// `startQuote`: a quoted service opens the form on its category.
void startQuoteBooking(
  BuildContext context,
  String quoteId, {
  String providerId = 'cleany',
}) {
  final kit = _catalog(context)?.quoteKitOf(quoteId);
  if (kit == null) return;
  startBooking(
    context,
    providerId: providerId,
    category: kit.$1,
    types: [?kit.$2],
  );
}

/// The loaded catalogue (the form's categories and types come from it).
Catalog? _catalog(BuildContext context) => ProviderScope.containerOf(
  context,
  listen: false,
).read(catalogProvider).value;
