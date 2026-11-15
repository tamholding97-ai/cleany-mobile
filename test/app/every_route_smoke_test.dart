import 'package:cleany/app/app.dart';
import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/app/providers/boot_provider.dart';
import 'package:cleany/app/providers/guest_session_provider.dart';
import 'package:cleany/app/router/app_router.dart';
import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/core/constants/app_config.dart';
import 'package:cleany/core/constants/app_environment.dart';
import 'package:cleany/core/services/screen_loader_service.dart';
import 'package:cleany/core/storage/local_storage_keys.dart';
import 'package:cleany/core/widgets/sheets.dart';
import 'package:cleany/features/auth/domain/entities/user_entity.dart';
import 'package:cleany/features/auth/presentation/pages/welcome_page.dart';
import 'package:cleany/features/auth/presentation/viewmodels/current_user_viewmodel.dart';
import 'package:cleany/features/booking/domain/kit/booking_kit.dart';
import 'package:cleany/features/booking/presentation/providers/booking_providers.dart';
import 'package:cleany/features/profile/presentation/widgets/profile_parts.dart';
import 'package:cleany/features/support/presentation/widgets/contact_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../test_utils/hive_test_utils.dart';

/// Opens every route in [AppRoutes] and the sheets that can be opened from
/// outside their page, on sample data, scrolled top to bottom, for each
/// kind of visitor, language and phone size. Any exception or layout
/// overflow fails, naming the route.

const _seedBookings = [
  'b_seed0',
  'b_seed1',
  'b_seed2',
  'b_seed3',
  'b_seed4',
  'b_seed5',
  'b_seed6',
  'b_seed7',
  'b_seed8',
  'b_seed9',
];

/// Routes open to anyone browsing, member or guest.
List<String> _appRoutes() => [
  AppRoutes.homeTab,
  AppRoutes.bookingsTab,
  AppRoutes.shopTab,
  AppRoutes.searchTab,
  AppRoutes.profileTab,
  AppRoutes.services,
  for (final id in const [
    'regular',
    'deep',
    'move',
    'postfinish',
    'office',
    'ac',
    'pool',
    'upholstery',
  ])
    AppRoutes.serviceOf(id),
  AppRoutes.maintenance,
  AppRoutes.companies,
  '${AppRoutes.companies}?cat=regular',
  for (final tab in const ['services', 'reviews', 'about'])
    '${AppRoutes.companyOf('cleany')}?tab=$tab',
  AppRoutes.companyOf('lumen'),
  AppRoutes.categories,
  AppRoutes.categoryOf('cleaning'),
  AppRoutes.categoryOf('maintenance'),
  for (final key in const [
    'residential_cleaning',
    'deep_cleaning',
    'office_cleaning',
    'ac_maintenance',
    'plumbing',
  ])
    AppRoutes.kitCategoryOf(key),
  AppRoutes.bookCustomer,
  AppRoutes.bookService,
  AppRoutes.bookProperty,
  AppRoutes.bookSchedule,
  AppRoutes.bookExtras,
  AppRoutes.bookReview,
  AppRoutes.bookSentOf('b_seed0'),
  AppRoutes.addressForm,
  '${AppRoutes.addressForm}?id=a_home',
  AppRoutes.payLater,
  for (final id in _seedBookings) ...[
    AppRoutes.bookingOf(id),
    AppRoutes.rescheduleOf(id),
    AppRoutes.receiptOf(id),
    AppRoutes.rateOf(id),
  ],
  AppRoutes.personal,
  AppRoutes.addresses,
  AppRoutes.payments,
  AppRoutes.security,
  AppRoutes.notifPrefs,
  AppRoutes.deleteAccount,
  AppRoutes.help,
  AppRoutes.tickets,
  AppRoutes.newTicket,
  AppRoutes.ticketOf('t_seed0'),
  AppRoutes.notifications,
  AppRoutes.updates,
  for (final key in const [
    'solutions',
    'laundry',
    'kitchen',
    'tools',
    'fragrance',
    'bathroom',
  ])
    AppRoutes.shopCategoryOf(key),
  for (final id in const ['degreaser', 'disinfectant', 'stain'])
    AppRoutes.productOf(id),
  AppRoutes.shopSearch,
  AppRoutes.cart,
  AppRoutes.checkout,
  AppRoutes.orderPlacedOf('so_seed1'),
  AppRoutes.shopOrders,
  AppRoutes.shopOrderOf('so_seed1'),
  // Things that don't exist: a calm page, never a crash.
  AppRoutes.serviceOf('nope'),
  AppRoutes.companyOf('nope'),
  AppRoutes.categoryOf('nope'),
  AppRoutes.kitCategoryOf('nope'),
  AppRoutes.bookingOf('nope'),
  AppRoutes.receiptOf('nope'),
  AppRoutes.rateOf('nope'),
  AppRoutes.ticketOf('nope'),
  AppRoutes.productOf('nope'),
  AppRoutes.shopCategoryOf('nope'),
  AppRoutes.shopOrderOf('nope'),
  AppRoutes.orderPlacedOf('nope'),
  '/no/such/page',
];

List<String> _guestRoutes() => [
  AppRoutes.signIn,
  AppRoutes.signUp,
  '${AppRoutes.verify}?identifier=noor@example.com',
  AppRoutes.forgot,
  for (final reason in const ['book', 'cart', 'profile'])
    '${AppRoutes.authGate}?reason=$reason',
];

List<String> _signedOutRoutes() => [
  AppRoutes.welcome,
  AppRoutes.signIn,
  AppRoutes.signUp,
  '${AppRoutes.verify}?identifier=noor@example.com',
  AppRoutes.forgot,
];

/// Book flow routes again, with answers in the draft.
BookingPayload _filledDraft(String category, String type) {
  final p = BK.blank();
  (p['customer'] as Map)
    ..['name'] = 'Noor Al-Mansouri'
    ..['phone'] = '+974 5512 3456';
  (p['service'] as Map)
    ..['category'] = category
    ..['types'] = [type];
  (p['property'] as Map)
    ..['type'] = 'apartment'
    ..['bedrooms'] = 2
    ..['bathrooms'] = 2;
  (p['location'] as Map)
    ..['area'] = 'pearl'
    ..['street'] = '360'
    ..['zone'] = '66'
    ..['building_number'] = '12'
    ..['unit'] = '1504';
  (p['schedule'] as Map)
    ..['date'] = '2026-11-16'
    ..['window'] = 'morning';
  (p['review'] as Map)['consent'] = true;
  return p;
}

Future<void> _loadFonts() async {
  for (final (family, files) in const [
    ('Bricolage Grotesque', ['BricolageGrotesque-Variable.ttf']),
    ('Instrument Sans', ['InstrumentSans-Variable.ttf']),
    ('Alexandria', ['Alexandria-Variable.ttf']),
    (
      'IBM Plex Sans Arabic',
      [
        'IBMPlexSansArabic-Regular.ttf',
        'IBMPlexSansArabic-Medium.ttf',
        'IBMPlexSansArabic-SemiBold.ttf',
        'IBMPlexSansArabic-Bold.ttf',
      ],
    ),
    ('Phosphor', ['Phosphor.ttf']),
    ('PhosphorLight', ['Phosphor-Light.ttf']),
    ('PhosphorBold', ['Phosphor-Bold.ttf']),
    ('PhosphorFill', ['Phosphor-Fill.ttf']),
  ]) {
    final loader = FontLoader(family);
    for (final file in files) {
      loader.addFont(rootBundle.load('assets/fonts/$file'));
    }
    await loader.load();
  }
}

class _Done extends BootController {
  @override
  BootPhase build() => BootPhase.done;
}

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

class _Nobody extends CurrentUserViewModel {
  @override
  Future<UserEntity?> build() async => null;
}

class _GuestOn extends GuestSessionController {
  @override
  Future<bool> build() async => true;
}

class _GuestOff extends GuestSessionController {
  @override
  Future<bool> build() async => false;
}

enum _Who { member, guest, signedOut }

Future<void> _settle(WidgetTester t, {int steps = 30}) async {
  for (var i = 0; i < steps; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// Every vertical scrollable on screen, to the end and back, so lazily
/// built rows are laid out too.
Future<void> _scrollThrough(WidgetTester t) async {
  final states = t
      .stateList<ScrollableState>(find.byType(Scrollable, skipOffstage: false))
      .where(
        (s) =>
            s.mounted &&
            s.position.hasContentDimensions &&
            s.position.axis == Axis.vertical &&
            s.position.maxScrollExtent > 0,
      )
      .toList();
  for (final s in states) {
    final max = s.position.maxScrollExtent;
    for (var f = .5; f <= 1; f += .5) {
      s.position.jumpTo(max * f);
      await t.pump(const Duration(milliseconds: 60));
    }
    s.position.jumpTo(0);
    await t.pump(const Duration(milliseconds: 60));
  }
}

void _closeSheets() {
  final ctx = ScreenLoaderService.navigatorKey.currentContext;
  if (ctx != null) closeAllSheets(ctx);
}

Future<void> _run(
  WidgetTester t,
  _Who who,
  String lang,
  Size size, {
  double textScale = 1,
}) async {
  await t.runAsync(_loadFonts);
  t.view.physicalSize = size * 3;
  t.view.devicePixelRatio = 3;
  t.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(t.view.reset);
  addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);

  final problems = <String>[];
  var where = 'startup';
  final original = FlutterError.onError;
  FlutterError.onError = (d) {
    final text = d.exceptionAsString().split('\n').first;
    final frame = d.stack
        ?.toString()
        .split('\n')
        .where((l) => l.contains('package:cleany'))
        .take(2)
        .map((l) => l.replaceAll(RegExp(r'^#\d+\s+'), ''))
        .join(' < ');
    // An overflow has no useful stack: it names the widget instead.
    final widget = RegExp(r'lib/[^\s]+\.dart:\d+:\d+')
        .firstMatch(d.toString())
        ?.group(0);
    final line =
        '$where: $text'
        '${widget == null ? '' : ' ($widget)'}'
        '${frame == null || frame.isEmpty ? '' : ' [$frame]'}';
    if (!problems.contains(line)) problems.add(line);
  };
  addTearDown(() => FlutterError.onError = original);

  final hive = MemoryHiveService();
  await hive.write(SettingsKeys.box, SettingsKeys.locale, lang);
  final container = ProviderContainer(
    overrides: [
      appConfigProvider.overrideWithValue(
        AppConfig(
          apiBaseUrl: 'https://example.invalid',
          apiTimeout: const Duration(seconds: 1),
          environment: AppEnvironment.dev,
          useSampleData: true,
        ),
      ),
      hiveServiceProvider.overrideWithValue(hive),
      bootProvider.overrideWith(_Done.new),
      authSessionProvider.overrideWith(who == _Who.member ? _In.new : _Out.new),
      guestSessionProvider.overrideWith(
        who == _Who.guest ? _GuestOn.new : _GuestOff.new,
      ),
      currentUserProvider.overrideWith(
        who == _Who.member ? _Noor.new : _Nobody.new,
      ),
    ],
  );
  await t.pumpWidget(
    UncontrolledProviderScope(container: container, child: const App()),
  );
  await _settle(t);

  final router = container.read(appRouterProvider);

  Future<void> open(String location, {String? label}) async {
    where = label ?? location;
    _closeSheets();
    router.go(location);
    await _settle(t);
    await _scrollThrough(t);
  }

  Future<void> sheet(String name, void Function(BuildContext) show) async {
    where = 'sheet $name';
    show(ScreenLoaderService.navigatorKey.currentContext!);
    await _settle(t, steps: 12);
    await _scrollThrough(t);
    _closeSheets();
    await _settle(t, steps: 12);
  }

  final routes = switch (who) {
    _Who.member => _appRoutes(),
    _Who.guest => [..._appRoutes(), ..._guestRoutes()],
    _Who.signedOut => _signedOutRoutes(),
  };
  for (final route in routes) {
    await open(route);
  }

  if (who != _Who.signedOut) {
    // The booking steps again, part-way through a real booking.
    for (final (category, type) in const [
      ('residential_cleaning', 'res_regular'),
      ('ac_maintenance', 'ac_repair'),
    ]) {
      container
          .read(bookingDraftProvider)
          .start(payload: _filledDraft(category, type), provider: 'cleany');
      for (final route in const [
        AppRoutes.bookCustomer,
        AppRoutes.bookService,
        AppRoutes.bookProperty,
        AppRoutes.bookSchedule,
        AppRoutes.bookExtras,
        AppRoutes.bookReview,
      ]) {
        await open(route, label: '$route ($category)');
      }
    }
  }

  if (who != _Who.signedOut) await open(AppRoutes.help);
  await sheet('contact', showContactSheet);
  await sheet('language', openLanguage);
  await sheet('terms', (c) => openLegal(c, 'terms'));
  await sheet('privacy', (c) => openLegal(c, 'privacy'));

  await t.pumpWidget(const SizedBox.shrink());
  container.dispose();
  await t.pump(const Duration(seconds: 10));
  FlutterError.onError = original;

  expect(problems, isEmpty, reason: problems.join('\n'));
}

void main() {
  // A 360 dp phone with large text (1.3): nothing overflows (QA r4).
  for (final lang in const ['en', 'ar']) {
    testWidgets(
      'member $lang 360x780 text 1.3',
      (t) => _run(t, _Who.member, lang, const Size(360, 780), textScale: 1.3),
      timeout: const Timeout(Duration(minutes: 6)),
    );
  }
  for (final who in _Who.values) {
    for (final lang in const ['en', 'ar']) {
      for (final size in const [Size(390, 844), Size(320, 568)]) {
        testWidgets(
          '${who.name} $lang ${size.width.toInt()}x${size.height.toInt()}',
          (t) => _run(t, who, lang, size),
          timeout: const Timeout(Duration(minutes: 5)),
        );
      }
    }
  }
}
