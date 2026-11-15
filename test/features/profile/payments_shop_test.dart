import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/core/riverpod/paginated_state.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:cleany/features/profile/domain/entities/account_entities.dart';
import 'package:cleany/features/profile/presentation/pages/payments_page.dart';
import 'package:cleany/features/profile/presentation/providers/account_providers.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../test_utils/live_api.dart';
import '../../test_utils/sample_config.dart';

class _SignedIn extends AuthSessionController {
  @override
  Future<bool> build() async => true;
}

class _Payments extends PaymentsList {
  @override
  Future<PaginatedState<AccountPayment>> build() async => PaginatedState(
    items: [
      AccountPayment(
        id: 's1',
        bookingId: '',
        shopOrderId: 'o142',
        ref: 'CS-2026-0142',
        method: 'cash',
        amount: 42,
        status: 'collected',
        createdAt: DateTime.utc(2026, 11, 15, 13, 44),
        paidAt: DateTime.utc(2026, 11, 15, 13, 44),
        receiptNo: 'CS-2026-0142',
      ),
    ],
    page: 1,
    hasMore: false,
  );
}

/// QA A9: the Shop order paid in cash (CS-2026-0142) was missing.
void main() {
  setUpAll(() => initializeDateFormatting('en'));

  testWidgets('a Shop payment shows, labelled as the Shop', (t) async {
    await t.pumpWidget(
      ProviderScope(
        overrides: [
          sampleConfigOverride,
          authSessionProvider.overrideWith(_SignedIn.new),
          paymentsListProvider.overrideWith(_Payments.new),
          accountBookingsProvider.overrideWith((ref) async => const []),
          catalogProvider.overrideWith((ref) async => liveCatalog()),
        ],
        child: MaterialApp(
          theme: AppTheme.light(isArabic: false),
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const PaymentsPage(),
        ),
      ),
    );
    for (var i = 0; i < 5; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l.payShopOrder), findsOneWidget);
    expect(find.textContaining('CS‑2026‑0142'), findsOneWidget);
    expect(find.text(l.noPaymentsT), findsNothing);
  });
}
