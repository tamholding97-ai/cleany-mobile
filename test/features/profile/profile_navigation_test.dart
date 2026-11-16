import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/app/router/app_page.dart';
import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/toast.dart';
import 'package:cleany/features/auth/domain/entities/user_entity.dart';
import 'package:cleany/features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import 'package:cleany/features/profile/data/repositories/sample_account_repository.dart';
import 'package:cleany/features/profile/presentation/pages/delete_account_page.dart';
import 'package:cleany/features/profile/presentation/pages/profile_page.dart';
import 'package:cleany/features/profile/presentation/providers/account_providers.dart';
import 'package:cleany/features/support/presentation/pages/new_ticket_page.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:cleany/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../test_utils/sample_config.dart';

final l = AppLocalizationsEn();

class _In extends AuthSessionController {
  @override
  Future<bool> build() async => true;
}

class _Out extends AuthSessionController {
  @override
  Future<bool> build() async => false;
}

class _Noor extends CurrentUserViewModel {
  @override
  Future<UserEntity?> build() async => const UserEntity(
    id: '1',
    name: 'Noor Al-Mansouri',
    email: 'noor@example.com',
    phone: '+974 5512 3456',
    isEmailVerified: true,
  );
}

Future<void> _settle(WidgetTester t) async {
  for (var i = 0; i < 25; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _open(
  WidgetTester t,
  Widget page, {
  bool signedIn = true,
  String path = '/start',
}) async {
  await t.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 500)),
  );
  // Wide: the test font's glyphs are square, so long labels need the room.
  t.view.physicalSize = const Size(2400, 8000);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final router = GoRouter(
    initialLocation: path,
    routes: [
      GoRoute(
        path: path,
        pageBuilder: (_, s) => AppPage(key: s.pageKey, child: page),
      ),
      for (final p in const [
        AppRoutes.personal,
        AppRoutes.help,
        AppRoutes.authGate,
      ])
        GoRoute(path: p, builder: (_, s) => Text('page $p')),
    ],
  );
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        sampleConfigOverride,
        authSessionProvider.overrideWith(signedIn ? _In.new : _Out.new),
        currentUserProvider.overrideWith(_Noor.new),
        accountRepositoryProvider.overrideWithValue(
          SampleAccountRepository(delay: () async {}),
        ),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: AppTheme.light(isArabic: false),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => AppOverlayLayer(child: child!),
      ),
    ),
  );
  await _settle(t);
}

void main() {
  testWidgets('a member sees the account rows and sign out', (t) async {
    await _open(t, const ProfilePage());
    expect(find.text('Noor Al-Mansouri'), findsOneWidget);
    expect(find.text(l.signOut), findsOneWidget);
    expect(find.text(l.leaveGuest), findsNothing);
    await t.tap(find.text(l.personalDetails));
    await _settle(t);
    expect(find.text('page ${AppRoutes.personal}'), findsOneWidget);
  });

  testWidgets('sign out asks first; Cancel keeps the member in (QA B #10)', (
    t,
  ) async {
    await _open(t, const ProfilePage());
    await t.tap(find.text(l.signOut));
    await _settle(t);
    expect(find.text(l.signOutConfirmT), findsOneWidget);
    expect(find.text(l.signOutConfirmB), findsOneWidget);
    await t.tap(find.text(l.cancel).last);
    await _settle(t);
    expect(find.text(l.signOutConfirmT), findsNothing);
    expect(find.text('Noor Al-Mansouri'), findsOneWidget);
  });

  testWidgets('a guest is asked to sign in for personal details', (t) async {
    await _open(t, const ProfilePage(), signedIn: false);
    expect(find.text(l.leaveGuest), findsOneWidget);
    expect(find.text(l.signOut), findsNothing);
    expect(find.text(l.deleteAccount), findsNothing);
    await t.tap(find.text(l.personalDetails));
    await _settle(t);
    expect(find.text('page ${AppRoutes.authGate}'), findsOneWidget);
  });

  testWidgets('the contact sheet offers call, email and requests', (t) async {
    await _open(t, const ProfilePage());
    await t.tap(find.text(l.contactCleany));
    await _settle(t);
    expect(find.text(l.callUs), findsOneWidget);
    expect(find.text('+974 3133 3973'), findsOneWidget);
    expect(find.text('info@cleany.qa'), findsOneWidget);
    expect(find.text(l.sendRequest), findsOneWidget);
  });

  testWidgets('deletion needs the box ticked, then shows as pending', (
    t,
  ) async {
    await _open(t, const DeleteAccountPage());
    await t.tap(find.text(l.requestDeletion));
    await _settle(t);
    expect(find.textContaining('It will be completed by'), findsNothing);
    await t.tap(find.text(l.delConfirm));
    await t.pump(const Duration(milliseconds: 100));
    await t.tap(find.text(l.requestDeletion));
    await _settle(t);
    expect(find.textContaining('It will be completed by'), findsOneWidget);
  });

  testWidgets('a request without details shows each error', (t) async {
    await _open(t, const NewTicketPage());
    await t.tap(find.text(l.sendRequest));
    await _settle(t);
    expect(find.text(l.errType), findsOneWidget);
    expect(find.text(l.errShort), findsOneWidget);
  });

  testWidgets('the booking question shows only for a type about a booking, '
      'nothing preselected (QA B #11)', (t) async {
    await _open(t, const NewTicketPage());
    expect(find.text(l.aboutBooking), findsNothing);
    await t.tap(find.text('Something else'));
    await _settle(t);
    expect(find.text(l.aboutBooking), findsNothing);
    await t.tap(find.text('Late arrival'));
    await _settle(t);
    expect(find.text(l.aboutBooking), findsOneWidget);
  });
}
