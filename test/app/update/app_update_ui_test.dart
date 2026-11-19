import 'package:cleany/app/providers/app_version_provider.dart';
import 'package:cleany/app/providers/server_notice_provider.dart';
import 'package:cleany/app/shell/app_update_gate.dart';
import 'package:cleany/app/shell/update/update_ui.dart';
import 'package:cleany/core/network/interceptors/server_notice_interceptor.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/fake_http_adapter.dart';
import '../../test_utils/hive_test_utils.dart';

Widget _app(String lang, Widget home, {List overrides = const []}) =>
    ProviderScope(
      overrides: [...overrides],
      child: MaterialApp(
        locale: Locale(lang),
        theme: AppTheme.light(isArabic: lang == 'ar'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: home,
      ),
    );

void _phone(WidgetTester t) {
  t.view.physicalSize = const Size(360, 740) * 3;
  t.view.devicePixelRatio = 3;
  addTearDown(t.view.reset);
}

const _live = {
  'platform': 'android',
  'version': '1.0.5',
  'minVersion': '1.0.4',
  'latestVersion': '1.0.6',
  'updateRequired': false,
  'updateAvailable': true,
  'storeUrl':
      'https://play.google.com/store/apps/details?id=com.sayndtech.cleany',
  'message': null,
};

void main() {
  test('/app/version: versions and store link are read', () {
    final s = AppVersionStatus.fromJson(_live);
    expect(s.updateAvailable, isTrue);
    expect(s.minVersion, '1.0.4');
    expect(s.latestVersion, '1.0.6');
    expect(s.storeUrl, contains('com.sayndtech.cleany'));
    expect(s.message, isNull);
  });

  test('APP_UPDATE_REQUIRED details make a forced status', () {
    final s = AppVersionStatus.required({
      'storeUrl': 'https://x',
      'minVersion': '1.0.4',
      'latestVersion': '1.0.6',
    });
    expect(s.updateRequired, isTrue);
    expect(s.storeUrl, 'https://x');
    expect(s.latestVersion, '1.0.6');
    final filled = AppVersionStatus.required(null)
        .orWith(AppVersionStatus.fromJson(_live));
    expect(filled.storeUrl, contains('play.google'));
  });

  test('the interceptor passes the error details', () async {
    final adapter = FakeHttpAdapter()
      ..on(
        '/bookings',
        (_, _) => FakeRouteResponse(400, {
          'success': false,
          'code': 'APP_UPDATE_REQUIRED',
          'message': 'Please update',
          'details': {'storeUrl': 'https://s', 'minVersion': '1.0.4'},
        }),
      );
    Map<String, dynamic>? seen;
    final dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = adapter
      ..interceptors.add(ServerNoticeInterceptor((_, _, d) => seen = d));
    await expectLater(dio.post<dynamic>('/bookings'), throwsA(anything));
    expect(seen?['storeUrl'], 'https://s');
  });

  group('once a day per latestVersion', () {
    final hive = HiveTestHarness();
    setUp(hive.setUp);
    tearDown(hive.tearDown);

    test('offered once, again the next day or for a newer version', () async {
      var now = DateTime(2026, 11, 20, 9);
      UpdateOfferMemory memory() =>
          UpdateOfferMemory(hive: () => hive.hiveService, now: () => now);
      expect(await memory().take('1.0.6'), isTrue);
      expect(await memory().take('1.0.6'), isFalse);
      expect(await memory().take('1.0.7'), isTrue);
      now = DateTime(2026, 11, 21, 9);
      expect(await memory().take('1.0.7'), isTrue);
    });
  });

  for (final lang in ['en', 'ar']) {
    testWidgets('$lang: force page at 360 dp, font 1.3', (t) async {
      _phone(t);
      final status = AppVersionStatus.required({
        'storeUrl': 'https://s',
        'minVersion': '1.0.4',
        'latestVersion': '1.0.6',
      });
      await t.pumpWidget(
        _app(
          lang,
          ForceUpdateLayer(
            forced: status,
            child: const Scaffold(body: Text('app')),
          ),
        ),
      );
      await t.pump(const Duration(seconds: 1));
      final l = await AppLocalizations.delegate.load(Locale(lang));
      expect(find.text(l.updateRequiredT), findsOneWidget);
      expect(find.text(l.updateNow), findsOneWidget);
      expect(find.textContaining('v1.0.6'), findsOneWidget);
      // No way back, nothing "Later".
      expect(find.text(l.updateLater), findsNothing);
      expect(t.takeException(), isNull);
    });

    testWidgets('$lang: optional sheet, Update / Later', (t) async {
      _phone(t);
      var closed = 0;
      await t.pumpWidget(
        _app(
          lang,
          Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OptionalUpdateSheet(
                    status: AppVersionStatus.fromJson(_live),
                    onClose: () => closed++,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await t.pump();
      final l = await AppLocalizations.delegate.load(Locale(lang));
      expect(find.text(l.updateT), findsOneWidget);
      expect(find.text(l.updateNow), findsOneWidget);
      await t.tap(find.text(l.updateLater));
      expect(closed, 1);
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('APP_UPDATE_REQUIRED from any call forces the page', (t) async {
    _phone(t);
    late WidgetRef ref;
    await t.pumpWidget(
      _app(
        'en',
        Consumer(
          builder: (context, r, _) {
            ref = r;
            return ForceUpdateLayer(
              forced: r.watch(forcedUpdateProvider),
              child: const AppUpdateGate(child: Scaffold(body: Text('app'))),
            );
          },
        ),
        overrides: [appVersionProvider.overrideWith((_) async => null)],
      ),
    );
    await t.pump();
    expect(find.byType(UpdateRequiredPage), findsNothing);
    ref.read(serverNoticeProvider.notifier).report(
      'APP_UPDATE_REQUIRED',
      null,
      {
        'storeUrl': 'https://s',
        'minVersion': '1.0.4',
        'latestVersion': '1.0.6',
      },
    );
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(UpdateRequiredPage), findsOneWidget);
    expect(ref.read(forcedUpdateProvider)?.storeUrl, 'https://s');
  });

  testWidgets('/app/version updateRequired forces the page', (t) async {
    _phone(t);
    await t.pumpWidget(
      _app(
        'en',
        Consumer(
          builder: (context, r, _) => ForceUpdateLayer(
            forced: r.watch(forcedUpdateProvider),
            child: const AppUpdateGate(child: Scaffold(body: Text('app'))),
          ),
        ),
        overrides: [
          appVersionProvider.overrideWith(
            (_) async => AppVersionStatus.fromJson({
              ..._live,
              'updateRequired': true,
              'updateAvailable': false,
            }),
          ),
        ],
      ),
    );
    await t.pump();
    await t.pump(const Duration(seconds: 1));
    expect(find.byType(UpdateRequiredPage), findsOneWidget);
  });
}
