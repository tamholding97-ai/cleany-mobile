import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/core/network/api_result.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/widgets/otp_input.dart';
import 'package:cleany/features/auth/auth_routes.dart';
import 'package:cleany/features/auth/domain/entities/user_entity.dart';
import 'package:cleany/features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import 'package:cleany/features/profile/domain/entities/account_entities.dart';
import 'package:cleany/features/profile/domain/repositories/account_repository.dart';
import 'package:cleany/features/profile/presentation/providers/account_providers.dart';
import 'package:cleany/features/profile/presentation/widgets/pending_email.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../test_utils/sample_config.dart';

/// Sign-up's email step: after the mobile, the code goes to the email typed
/// at sign-up, and Home comes only once it's right.

class _Repo extends Mock implements AccountRepository {}

const _user = UserEntity(
  id: 'u1',
  name: 'Noor',
  email: '',
  phone: '+974 5566 7788',
  isPhoneVerified: true,
);

class _NewMember extends CurrentUserViewModel {
  @override
  Future<UserEntity?> build() async => _user;

  @override
  Future<AppException?> refreshQuietly() async => null;
}

class _SignedOut extends AuthSessionController {
  @override
  Future<bool> build() async => false;
}

/// Still holding the account signed in before, with its own verified email.
class _StaleMember extends CurrentUserViewModel {
  @override
  Future<UserEntity?> build() async => const UserEntity(
    id: 'old',
    name: 'Old',
    email: 'old@example.com',
    isEmailVerified: true,
  );

  @override
  Future<AppException?> refreshQuietly() async => null;
}

Future<ProviderContainer> _open(
  WidgetTester t,
  _Repo repo, {
  CurrentUserViewModel Function() user = _NewMember.new,
}) async {
  t.view.physicalSize = const Size(2400, 2000);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  final container = ProviderContainer(
    overrides: [
      sampleConfigOverride,
      accountRepositoryProvider.overrideWithValue(repo),
      currentUserProvider.overrideWith(user),
      authSessionProvider.overrideWith(_SignedOut.new),
    ],
  );
  addTearDown(container.dispose);
  container.read(pendingEmailProvider.notifier).keep('noor@example.com');
  await container.read(currentUserProvider.future);
  final router = GoRouter(
    initialLocation: AppRoutes.verifyEmailStep,
    routes: [
      ...authRoutes,
      GoRoute(
        path: AppRoutes.homeTab,
        builder: (context, state) => const SizedBox.shrink(key: Key('home')),
      ),
    ],
  );
  addTearDown(router.dispose);
  await t.pumpWidget(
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
  for (var i = 0; i < 10; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
  addTearDown(() async {
    await t.pumpWidget(const SizedBox.shrink());
    await t.pump(const Duration(seconds: 3));
  });
  return container;
}

void main() {
  setUpAll(() {
    registerFallbackValue('');
  });

  testWidgets('sends the code to the sign-up email, then Home', (t) async {
    final repo = _Repo();
    when(
      () => repo.requestContactChange(email: true, value: 'noor@example.com'),
    ).thenAnswer(
      (_) async => const ApiResult.success(
        ContactCodeSent(destination: 'n•••@example.com'),
      ),
    );
    when(
      () => repo.confirmContactChange(
        email: true,
        value: 'noor@example.com',
        code: '123456',
      ),
    ).thenAnswer(
      (_) async => const ApiResult.success(
        UserEntity(
          id: 'u1',
          name: 'Noor',
          email: 'noor@example.com',
          phone: '+974 5566 7788',
          isPhoneVerified: true,
          isEmailVerified: true,
        ),
      ),
    );
    final container = await _open(t, repo);

    verify(
      () => repo.requestContactChange(email: true, value: 'noor@example.com'),
    ).called(1);
    expect(find.textContaining('n•••@example.com'), findsOneWidget);
    expect(find.byType(OtpInput), findsOneWidget);

    await t.enterText(find.byType(TextField), '123456');
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('home')), findsOneWidget);
    expect(container.read(pendingEmailProvider), isNull);
  });

  testWidgets('a wrong code stays on the step, with the error', (t) async {
    final repo = _Repo();
    when(
      () => repo.requestContactChange(
        email: any(named: 'email'),
        value: any(named: 'value'),
      ),
    ).thenAnswer(
      (_) async => const ApiResult.success(
        ContactCodeSent(destination: 'n•••@example.com'),
      ),
    );
    when(
      () => repo.confirmContactChange(
        email: any(named: 'email'),
        value: any(named: 'value'),
        code: any(named: 'code'),
      ),
    ).thenAnswer(
      (_) async => const ApiResult.error(
        ValidationException('Wrong code', errorCode: 'bad_code'),
      ),
    );
    final container = await _open(t, repo);

    await t.enterText(find.byType(TextField), '000000');
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.byKey(const Key('home')), findsNothing);
    expect(find.byType(OtpInput), findsOneWidget);
    expect(container.read(pendingEmailProvider), 'noor@example.com');
  });

  testWidgets('a verified email of another account never skips the step', (
    t,
  ) async {
    final repo = _Repo();
    when(
      () => repo.requestContactChange(
        email: any(named: 'email'),
        value: any(named: 'value'),
      ),
    ).thenAnswer(
      (_) async => const ApiResult.success(
        ContactCodeSent(destination: 'n•••@example.com'),
      ),
    );
    await _open(t, repo, user: _StaleMember.new);

    verify(
      () => repo.requestContactChange(email: true, value: 'noor@example.com'),
    ).called(1);
    expect(find.byKey(const Key('home')), findsNothing);
    expect(find.byType(OtpInput), findsOneWidget);
  });
}
