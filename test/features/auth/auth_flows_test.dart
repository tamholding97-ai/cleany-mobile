import 'dart:async';

import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/app/router/pending_link.dart';
import 'package:cleany/core/storage/storage_manager.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/buttons.dart';
import 'package:cleany/features/auth/auth_routes.dart';
import 'package:cleany/features/auth/data/repositories/sample_auth_repository.dart';
import 'package:cleany/features/auth/presentation/providers/auth_providers.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:cleany/l10n/app_localizations_en.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_utils/sample_config.dart';

class _Storage extends Mock implements StorageManager {}

final l = AppLocalizationsEn();

late GoRouter _router;

/// The auth pages over a bare router: this is about each page's own flow.
Future<ProviderContainer> _open(WidgetTester tester, String location) async {
  // `pushTo` ignores a push within 450ms of the last, on the real clock.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 500)),
  );
  // Wide: the test font's glyphs are square, so long labels need the room.
  tester.view.physicalSize = const Size(2400, 2000);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  final storage = _Storage();
  when(
    () => storage.saveSession(
      accessToken: any(named: 'accessToken'),
      userId: any(named: 'userId'),
    ),
  ).thenAnswer((_) async {});
  when(() => storage.saveProfile(any())).thenAnswer((_) async {});
  when(() => storage.hasActiveSession()).thenAnswer((_) async => false);
  final container = ProviderContainer(
    overrides: [
      sampleConfigOverride,
      storageManagerProvider.overrideWithValue(storage),
      authRepositoryProvider.overrideWithValue(SampleAuthRepository(storage)),
    ],
  );
  addTearDown(container.dispose);
  await container.read(authSessionProvider.future);
  final router = _router = GoRouter(
    initialLocation: location,
    routes: [
      ...authRoutes,
      GoRoute(
        path: '/',
        builder: (context, state) => const SizedBox.shrink(key: Key('home')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: AppTheme.light(isArabic: false),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await _settle(tester, 1000);
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
  });
  return container;
}

/// Past the sample delay (up to 640ms) and the page transition after it.
Future<void> _settle(WidgetTester tester, [int ms = 2000]) async {
  for (var i = 0; i < ms / 100; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _type(WidgetTester tester, int field, String text) =>
    tester.enterText(find.byType(EditableText).at(field), text);

Finder _button(String label) => find.widgetWithText(AppButton, label);

bool _signedIn(ProviderContainer c) =>
    c.read(authSessionProvider).value == true;

void main() {
  setUpAll(() => registerFallbackValue(<String, dynamic>{}));

  group('sign in', () {
    testWidgets('with a mobile number and password', (tester) async {
      final c = await _open(tester, AppRoutes.signIn);
      await _type(tester, 0, '5512 3456');
      await _type(tester, 1, 'cleany123');
      await tester.tap(_button(l.signIn));
      await _settle(tester);
      expect(_signedIn(c), isTrue);
    });

    testWidgets('with an email and password', (tester) async {
      final c = await _open(tester, AppRoutes.signIn);
      await _type(tester, 0, 'noor@example.com');
      await _type(tester, 1, 'cleany123');
      await tester.tap(_button(l.signIn));
      await _settle(tester);
      expect(_signedIn(c), isTrue);
    });

    testWidgets('checks the fields first', (tester) async {
      final c = await _open(tester, AppRoutes.signIn);
      await tester.tap(_button(l.signIn));
      await tester.pump();
      expect(find.text(l.errIdentifier), findsOneWidget);
      expect(find.text(l.errPasswordEmpty), findsOneWidget);

      await _type(tester, 0, '5512');
      await tester.tap(_button(l.signIn));
      await tester.pump();
      expect(find.text(l.errPhone), findsOneWidget);

      await _type(tester, 0, 'noor@nope');
      await tester.tap(_button(l.signIn));
      await tester.pump();
      expect(find.text(l.errEmail), findsOneWidget);
      expect(_signedIn(c), isFalse);
    });

    testWidgets('five wrong passwords lock it for a while', (tester) async {
      await _open(tester, AppRoutes.signIn);
      await _type(tester, 0, '5512 3456');
      await _type(tester, 1, 'wrongpassword');
      for (var i = 0; i < 5; i++) {
        await tester.tap(_button(l.signIn));
        await _settle(tester);
        expect(find.text(l.errBadCredentialsIdentifier), findsOneWidget);
      }
      await tester.tap(_button(l.signIn));
      await _settle(tester);
      expect(find.textContaining('Too many attempts'), findsOneWidget);
    });

    testWidgets('a one-time code goes to a known number only', (tester) async {
      await _open(tester, AppRoutes.signIn);
      await _type(tester, 0, '6612 3456');
      await tester.tap(_button(l.signInCode));
      await _settle(tester);
      expect(find.text(l.errNoAccount), findsOneWidget);

      await _type(tester, 0, 'nobody@example.com');
      await tester.tap(_button(l.signInCode));
      await _settle(tester);
      expect(find.text(l.errNoAccountEmail), findsOneWidget);

      await _type(tester, 0, '5512 3456');
      await tester.tap(_button(l.signInCode));
      await _settle(tester);
      expect(find.text(l.verifyT), findsOneWidget);
      expect(find.text(l.verifySub('+974 5512 3456')), findsOneWidget);
    });

    testWidgets('an unverified account is sent to the code', (tester) async {
      final c = await _open(tester, AppRoutes.signIn);
      final created = c
          .read(authRepositoryProvider)
          .createAccount(
            name: 'Sara Ali',
            email: 'sara@example.com',
            password: 'Longenough1!',
            phone: '6611 2233',
          );
      await _settle(tester);
      await created;

      await _type(tester, 0, 'sara@example.com');
      await _type(tester, 1, 'Longenough1!');
      await tester.tap(_button(l.signIn));
      await _settle(tester);
      expect(find.text(l.verifySub('sara@example.com')), findsOneWidget);
      expect(_signedIn(c), isFalse);
      await tester.pump(const Duration(seconds: 2));
    });
  });

  group('sign up', () {
    testWidgets('shows the server\'s field errors', (tester) async {
      await _open(tester, AppRoutes.signUp);
      await tester.tap(_button(l.createAccount));
      await _settle(tester);
      expect(find.text(l.errName), findsOneWidget);
      expect(find.text(l.errPhone), findsOneWidget);
      expect(find.text(l.errEmail), findsOneWidget);
      expect(find.text(l.errPassword), findsOneWidget);
    });

    testWidgets('a weak password is refused before anything is sent', (
      tester,
    ) async {
      await _open(tester, AppRoutes.signUp);
      await _type(tester, 0, 'Sara Ali');
      await _type(tester, 1, '6611 2233');
      await _type(tester, 2, 'sara@example.com');
      await _type(tester, 3, 'longenough');
      await tester.tap(_button(l.createAccount));
      await _settle(tester);
      expect(find.text(l.errPassword), findsOneWidget);
      expect(find.text(l.errName), findsNothing);
      expect(find.text(l.verifySub('+974 6611 2233')), findsNothing);
    });

    testWidgets('the code goes to the mobile', (tester) async {
      final c = await _open(tester, AppRoutes.signUp);
      await _type(tester, 0, 'Sara Ali');
      await _type(tester, 1, '6611 2233');
      await _type(tester, 2, 'sara@example.com');
      await _type(tester, 3, 'Longenough1!');
      await tester.tap(_button(l.createAccount));
      await _settle(tester);
      expect(find.text(l.verifySub('+974 6611 2233')), findsOneWidget);

      await _type(tester, 0, '258025');
      await _settle(tester);
      expect(_signedIn(c), isTrue);
    });
  });

  group('verify', () {
    String path(String id, String mode) => Uri(
      path: AppRoutes.verify,
      queryParameters: {'identifier': id, 'mode': mode},
    ).toString();

    testWidgets('a wrong code clears and can be retried', (tester) async {
      final c = await _open(tester, path('5512 3456', 'login'));
      await _type(tester, 0, '111111');
      await _settle(tester);
      expect(find.text(l.errBadCode), findsOneWidget);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        '',
      );
      expect(_signedIn(c), isFalse);

      await _type(tester, 0, '258025');
      await _settle(tester);
      expect(_signedIn(c), isTrue);
    });

    testWidgets('an email identifier gets email wording', (tester) async {
      await _open(tester, path('noor@example.com', 'login'));
      expect(find.text(l.verifyEmailT), findsOneWidget);
      await _type(tester, 0, '111111');
      await _settle(tester);
      expect(find.text(l.errBadCodeEmail), findsOneWidget);
    });

    testWidgets('resend appears after 30 seconds and restarts', (tester) async {
      await _open(tester, path('5512 3456', 'login'));
      expect(find.text(l.resendIn('0:29')), findsOneWidget);
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      expect(find.text(l.resendIn('0:17')), findsOneWidget);
      for (var i = 0; i < 17; i++) {
        await tester.pump(const Duration(seconds: 1));
      }
      await tester.tap(find.widgetWithText(LinkButton, l.resend));
      await _settle(tester, 700);
      expect(find.text(l.resendIn('0:30')), findsOneWidget);
    });
  });

  group('forgot', () {
    testWidgets('a code, then the new password signs in', (tester) async {
      final c = await _open(tester, AppRoutes.forgot);
      await _type(tester, 0, '5512');
      await tester.tap(_button(l.sendCode));
      await _settle(tester);
      expect(find.text(l.errPhone), findsOneWidget);

      await _type(tester, 0, '55123456');
      await tester.tap(_button(l.sendCode));
      await _settle(tester);
      expect(find.text(l.resetSub2('+974 5512 3456')), findsOneWidget);

      await _type(tester, 0, '123456');
      await _type(tester, 1, 'Newpassword1!');
      await tester.pump();
      await tester.tap(_button(l.updatePassword));
      await _settle(tester);
      expect(find.text(l.errBadCode), findsOneWidget);
      expect(_signedIn(c), isFalse);

      await _type(tester, 0, '258025');
      await tester.pump();
      await tester.tap(_button(l.updatePassword));
      await _settle(tester);
      expect(_signedIn(c), isTrue);
    });

    testWidgets('a short new password is refused', (tester) async {
      await _open(
        tester,
        Uri(
          path: AppRoutes.forgot,
          queryParameters: {'identifier': 'noor@example.com'},
        ).toString(),
      );
      await tester.tap(_button(l.sendCode));
      await _settle(tester);
      expect(find.text(l.resetSub2Email('noor@example.com')), findsOneWidget);
      await _type(tester, 0, '258025');
      await _type(tester, 1, 'short');
      await tester.pump();
      await tester.tap(_button(l.updatePassword));
      await _settle(tester);
      expect(find.text(l.errPassword), findsOneWidget);
    });
  });

  group('gate', () {
    testWidgets('leaving forgets the place, either way', (tester) async {
      final c = await _open(tester, '/');
      c.read(pendingLinkProvider.notifier).keep('/orders/7');
      unawaited(_router.push('${AppRoutes.authGate}?reason=book'));
      await _settle(tester);
      expect(find.text(l.gateTBook), findsOneWidget);
      await tester.tap(find.widgetWithText(LinkButton, l.keepBrowsing));
      await _settle(tester);
      expect(c.read(pendingLinkProvider), isNull);

      c.read(pendingLinkProvider.notifier).keep('/orders/7');
      unawaited(_router.push('${AppRoutes.authGate}?reason=shop'));
      await _settle(tester);
      expect(find.text(l.gateShop1), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(l.back).first);
      await _settle(tester);
      expect(c.read(pendingLinkProvider), isNull);
      await tester.pump(const Duration(seconds: 2));
    });

    testWidgets('going on to sign in keeps the place', (tester) async {
      final c = await _open(tester, '/');
      c.read(pendingLinkProvider.notifier).keep('/orders/7');
      unawaited(_router.push(AppRoutes.authGate));
      await _settle(tester);
      await tester.tap(_button(l.signIn));
      await _settle(tester);
      expect(find.text(l.welcomeBack), findsOneWidget);
      expect(c.read(pendingLinkProvider), '/orders/7');
      await tester.pump(const Duration(seconds: 2));
    });
  });
}
