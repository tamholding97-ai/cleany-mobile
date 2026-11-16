import 'package:cleany/app/providers/api_mode_provider.dart';
import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/features/auth/domain/entities/user_entity.dart';
import 'package:cleany/features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import 'package:cleany/features/profile/presentation/pages/personal_page.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/hive_test_utils.dart';
import '../../test_utils/sample_config.dart';

/// The sign-up email is the account's (`GET /profile`), unconfirmed until
/// `emailVerified`: Personal details shows it with "Not verified", "Enter
/// code" and "Send email again" — nothing is kept on the device.
class _Member extends CurrentUserViewModel {
  _Member(this.user, [this.server]);
  final UserEntity user;

  /// What `GET /profile` answers now (the email confirmed elsewhere).
  final UserEntity Function()? server;
  var reads = 0;

  @override
  Future<UserEntity?> build() async => user;

  @override
  Future<AppException?> refreshQuietly() async {
    reads++;
    final next = server?.call();
    if (next != null) state = AsyncData(next);
    return null;
  }
}

Future<void> _open(WidgetTester t, UserEntity user, [_Member? member]) async {
  t.view.physicalSize = const Size(780, 1688);
  t.view.devicePixelRatio = 2;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    ProviderScope(
      overrides: [
        sampleConfigOverride,
        useApiProvider.overrideWithValue(true),
        hiveServiceProvider.overrideWithValue(MemoryHiveService()),
        currentUserProvider.overrideWith(() => member ?? _Member(user)),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        theme: AppTheme.light(isArabic: false),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const PersonalPage(),
      ),
    ),
  );
  await t.pump();
  await t.pump();
}

void main() {
  testWidgets('an unconfirmed email shows Not verified and its actions', (
    t,
  ) async {
    await _open(
      t,
      const UserEntity(
        id: 'm1',
        name: 'Mona',
        email: 'mona@example.qa',
        phone: '+97455123456',
        isPhoneVerified: true,
      ),
    );
    expect(find.text('mona@example.qa'), findsOneWidget);
    expect(find.text('Not verified'), findsOneWidget);
    expect(find.text('Enter code'), findsOneWidget);
    expect(find.text('Send email again'), findsOneWidget);
  });

  testWidgets('a confirmed email has no confirm actions', (t) async {
    await _open(
      t,
      const UserEntity(
        id: 'm1',
        name: 'Mona',
        email: 'mona@example.qa',
        phone: '+97455123456',
        isPhoneVerified: true,
        isEmailVerified: true,
      ),
    );
    expect(find.text('mona@example.qa'), findsOneWidget);
    expect(find.text('Not verified'), findsNothing);
    expect(find.text('Send email again'), findsNothing);
  });

  testWidgets('verified mobile and email change with a code (QA B #9)', (
    t,
  ) async {
    await _open(
      t,
      const UserEntity(
        id: 'm1',
        name: 'Mona',
        email: 'mona@example.qa',
        phone: '+97455123456',
        isPhoneVerified: true,
        isEmailVerified: true,
      ),
    );
    expect(find.textContaining('contact support'), findsNothing);
    expect(find.text('Change'), findsNWidgets(2));
    expect(
      find.text("We'll send a code to confirm the new one."),
      findsNWidgets(2),
    );
  });

  testWidgets('confirmed with the email button: the profile is read again, '
      'on open and when the app comes back', (t) async {
    const unconfirmed = UserEntity(
      id: 'm1',
      name: 'Mona',
      email: 'mona@example.qa',
      phone: '+97455123456',
      isPhoneVerified: true,
    );
    var confirmed = false;
    final member = _Member(
      unconfirmed,
      () => confirmed
          ? const UserEntity(
              id: 'm1',
              name: 'Mona',
              email: 'mona@example.qa',
              phone: '+97455123456',
              isPhoneVerified: true,
              isEmailVerified: true,
            )
          : unconfirmed,
    );
    await _open(t, unconfirmed, member);
    expect(member.reads, greaterThanOrEqualTo(1));
    expect(find.text('Not verified'), findsOneWidget);

    // The member taps the email's button, then comes back to the app.
    confirmed = true;
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    t.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await t.pump();
    await t.pump();
    expect(find.text('Not verified'), findsNothing);
  });
}
