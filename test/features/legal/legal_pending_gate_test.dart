import 'package:cleany/app/providers/api_mode_provider.dart';
import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/storage/local_storage_keys.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/auth/domain/entities/user_entity.dart';
import 'package:cleany/features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import 'package:cleany/features/legal/domain/entities/legal_document.dart';
import 'package:cleany/features/legal/domain/repositories/legal_repository.dart';
import 'package:cleany/features/legal/presentation/providers/legal_providers.dart';
import 'package:cleany/features/legal/presentation/widgets/legal_pending_gate.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/hive_test_utils.dart';
import '../../test_utils/sample_config.dart';

/// Signing in is the acceptance (its screen says "By continuing you
/// agree…"): what's pending then is accepted without a sheet. A version
/// published later still opens the sheet. (The seeded test account had
/// never accepted, so the sheet showed right after its sign-in.)
class _Legal implements LegalRepository {
  _Legal({this.failAccept = false});
  final bool failAccept;
  var pendingList = const [PendingLegal(kind: 'terms', version: 3)];
  final accepted = <(String, int)>[];

  @override
  Future<ApiResult<LegalDocument>> document(String kind) async =>
      ApiResult.success(
        LegalDocument(kind: kind, version: 3, title: kind, body: ''),
      );

  @override
  Future<ApiResult<List<PendingLegal>>> pending() async =>
      ApiResult.success(pendingList);

  @override
  Future<ApiResult<List<PendingLegal>>> accept(String kind, int v) async {
    if (failAccept) {
      return const ApiResult.error(NoInternetException());
    }
    accepted.add((kind, v));
    pendingList = const [];
    return const ApiResult.success([]);
  }
}

class _Session extends AuthSessionController {
  _Session(this.start);
  final bool start;

  @override
  Future<bool> build() async => start;
}

class _Member extends CurrentUserViewModel {
  _Member(this.legal);
  final _Legal legal;

  @override
  Future<UserEntity?> build() async => UserEntity(
    id: 'm1',
    name: 'Mona',
    email: '',
    legalPending: legal.pendingList,
  );

  @override
  Future<AppException?> refreshQuietly() async {
    state = AsyncData(
      UserEntity(
        id: 'm1',
        name: 'Mona',
        email: '',
        legalPending: legal.pendingList,
      ),
    );
    return null;
  }
}

Future<ProviderContainer> _pump(
  WidgetTester t, {
  required _Legal legal,
  required bool signedIn,
  MemoryHiveService? hive,
}) async {
  final scope = ProviderScope(
    overrides: [
      sampleConfigOverride,
      useApiProvider.overrideWithValue(true),
      hiveServiceProvider.overrideWithValue(hive ?? MemoryHiveService()),
      legalRepositoryProvider.overrideWithValue(legal),
      authSessionProvider.overrideWith(() => _Session(signedIn)),
      currentUserProvider.overrideWith(() => _Member(legal)),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      theme: AppTheme.light(isArabic: false),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const LegalPendingGate(child: Scaffold(body: Text('home'))),
    ),
  );
  await t.pumpWidget(scope);
  await t.pump();
  return ProviderScope.containerOf(t.element(find.text('home')));
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  testWidgets('right after signing in: accepted silently, no sheet', (t) async {
    final legal = _Legal();
    final c = await _pump(t, legal: legal, signedIn: false);
    c.read(authSessionProvider.notifier).markLoggedIn();
    await _settle(t);
    expect(legal.accepted, [('terms', 3)]);
    expect(find.text('Please review our updated terms'), findsNothing);
  });

  testWidgets('a failed silent accept retries at the next start, no sheet', (
    t,
  ) async {
    final hive = MemoryHiveService();
    final failing = _Legal(failAccept: true);
    final c = await _pump(t, legal: failing, signedIn: false, hive: hive);
    c.read(authSessionProvider.notifier).markLoggedIn();
    await _settle(t);
    expect(find.text('Please review our updated terms'), findsNothing);
    expect(
      await hive.read<bool>(SettingsKeys.box, legalRetryKey('m1')),
      isTrue,
    );

    // The next start (a session restored), now online.
    await t.pumpWidget(const SizedBox());
    final legal = _Legal();
    await _pump(t, legal: legal, signedIn: true, hive: hive);
    await _settle(t);
    expect(legal.accepted, [('terms', 3)]);
    expect(find.text('Please review our updated terms'), findsNothing);
  });

  testWidgets('a version pending later in a session opens the sheet', (
    t,
  ) async {
    final legal = _Legal();
    await _pump(t, legal: legal, signedIn: true);
    await _settle(t);
    expect(legal.accepted, isEmpty);
    expect(find.text('Please review our updated terms'), findsOneWidget);
  });

  testWidgets('version 2 published while signed in: the sheet once, accept '
      'sends POST /legal/accept and it doesn\'t come back', (t) async {
    final legal = _Legal()
      ..pendingList = const [PendingLegal(kind: 'terms', version: 2)];
    await _pump(t, legal: legal, signedIn: true);
    await _settle(t);
    expect(find.text('Please review our updated terms'), findsOneWidget);
    final l = await AppLocalizations.delegate.load(const Locale('en'));
    await t.tap(find.text(l.legalAccept));
    await _settle(t);
    expect(legal.accepted, [('terms', 2)]);
    expect(find.text('Please review our updated terms'), findsNothing);
    // The profile is read again: nothing pending, no sheet.
    await _settle(t);
    expect(find.text('Please review our updated terms'), findsNothing);
  });

  // QA: the updated-terms sheet closed with Back and came back at every
  // start; Back must not close it (it stays until accepted).
  testWidgets('the updated-terms sheet: Back doesn\'t close it', (t) async {
    final legal = _Legal()
      ..pendingList = const [PendingLegal(kind: 'terms', version: 2)];
    await _pump(t, legal: legal, signedIn: true);
    await _settle(t);
    expect(find.text('Please review our updated terms'), findsOneWidget);
    await t.binding.handlePopRoute();
    await _settle(t);
    expect(find.text('Please review our updated terms'), findsOneWidget);
    expect(legal.accepted, isEmpty);
  });
}
