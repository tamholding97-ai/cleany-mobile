import 'package:cleany/app/router/app_routes.dart';
import 'package:cleany/core/theme/app_theme.dart';
import 'package:cleany/core/utils/i18n.dart';
import 'package:cleany/features/booking/data/datasources/address_remote_data_source.dart';
import 'package:cleany/features/booking/data/repositories/api_address_repository.dart';
import 'package:cleany/features/booking/domain/entities/booking_entities.dart';
import 'package:cleany/features/booking/presentation/providers/booking_providers.dart';
import 'package:cleany/features/home/presentation/providers/home_seams.dart';
import 'package:cleany/features/home/domain/entities/upcoming_visit.dart';
import 'package:cleany/features/home/presentation/widgets/location_sheet.dart';
import 'package:cleany/core/network/network_exception.dart';
import 'package:cleany/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _Remote extends Mock implements AddressRemoteDataSource {}

const _a = SavedAddress(
  id: 'a1',
  kind: 'home',
  area: 'sadd',
  zone: '38',
  street: '850',
  building: '12',
  buildingName: 'Tower B',
  unit: '1204',
  floor: '12',
  isDefault: true,
);
const _b = SavedAddress(id: 'a2', kind: 'work', area: 'pearl', zone: '66');
const _c = SavedAddress(id: 'a3', kind: 'other', label: "Mum's", area: 'sadd');
const _d = SavedAddress(id: 'a4', kind: 'other', label: 'Gym', area: 'sadd');

/// Records "set as default" instead of calling the server.
class _Homes extends HomeAddresses {
  final selected = <String>[];
  @override
  List<HomeAddress> build() => const [];
  @override
  void select(String id) => selected.add(id);
}

Future<void> _settle() => Future<void>.delayed(Duration.zero);

void main() {
  group('when Home asks for an address', () {
    test('only once the list is really read and empty', () {
      expect(needsAddressPrompt(loaded: true, count: 0), isTrue);
      expect(needsAddressPrompt(loaded: true, count: 1), isFalse);
      // Loading, offline, failed read: never a false prompt.
      expect(needsAddressPrompt(loaded: false, count: 0), isFalse);
      expect(needsAddressPrompt(loaded: true, count: null), isFalse);
    });

    test('the Home pill waits for the first read (no false "Add")', () {
      expect(addressKnown(pending: true, count: 0), isFalse);
      expect(addressKnown(pending: true, count: null), isFalse);
      expect(addressKnown(pending: false, count: 0), isTrue);
      expect(addressKnown(pending: true, count: 2), isTrue);
    });

    test('pending until the first read lands; not after a failure', () async {
      final remote = _Remote();
      when(remote.list).thenAnswer((_) async => []);
      final repo = ApiAddressRepository(remote, customerId: () => 'u1');
      repo.list();
      expect(repo.pending, isTrue);
      await _settle();
      expect(repo.pending, isFalse);
      final offline = _Remote();
      when(offline.list).thenThrow(const NoInternetException());
      final repo2 = ApiAddressRepository(offline, customerId: () => 'u1');
      repo2.list();
      await _settle();
      expect(repo2.pending, isFalse);
    });

    test('the repository is "loaded" only after a good read', () async {
      final remote = _Remote();
      when(remote.list).thenAnswer((_) async => []);
      final repo = ApiAddressRepository(remote, customerId: () => 'u1');
      expect(repo.loaded, isFalse);
      expect(repo.list(), isEmpty);
      expect(repo.loaded, isFalse);
      await _settle();
      expect(repo.loaded, isTrue);

      final offline = _Remote();
      when(offline.list).thenThrow(const NoInternetException());
      final repo2 = ApiAddressRepository(offline, customerId: () => 'u1');
      repo2.list();
      await _settle();
      expect(repo2.list(), isEmpty);
      expect(repo2.loaded, isFalse);

      final guest = ApiAddressRepository(remote, customerId: () => null);
      expect(guest.loaded, isFalse);
    });
  });

  for (final picking in [false, true]) {
    testWidgets(
      picking
          ? 'the booking form picks an address: the default stays'
          : 'Home picks an address: it becomes the default',
      (t) async {
        final homes = _Homes();
        final picked = <String?>[];
        await t.pumpWidget(
          ProviderScope(
            overrides: [
              bookingAddressesProvider.overrideWith(
                (_) => Stream.value(const [_a, _b]),
              ),
              homeAddressesProvider.overrideWith(() => homes),
            ],
            child: MaterialApp(
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: Scaffold(
                body: LocationSheet(
                  onClose: () {},
                  open: (_) {},
                  onPicked: picking ? (a) => picked.add(a.id) : null,
                ),
              ),
            ),
          ),
        );
        await t.pump();
        await t.pump();
        await t.tap(find.byType(LocationRow).at(1));
        await t.pump();
        expect(homes.selected, picking ? isEmpty : ['a2']);
        expect(picked, picking ? ['a2'] : isEmpty);
        await t.pump(const Duration(seconds: 5));
      },
    );
  }

  for (final lang in ['en', 'ar']) {
    Future<(AppLocalizations, List<String>)> pump(
      WidgetTester t,
      List<SavedAddress> list,
    ) async {
      t.view.physicalSize = const Size(360, 740) * 3;
      t.view.devicePixelRatio = 3;
      addTearDown(t.view.reset);
      final opened = <String>[];
      await t.pumpWidget(
        ProviderScope(
          overrides: [
            bookingAddressesProvider.overrideWith((_) => Stream.value(list)),
          ],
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
            home: Scaffold(
              body: Align(
                alignment: Alignment.bottomCenter,
                child: LocationSheet(onClose: () {}, open: opened.add),
              ),
            ),
          ),
        ),
      );
      await t.pump();
      await t.pump();
      return (await AppLocalizations.delegate.load(Locale(lang)), opened);
    }

    testWidgets('$lang: no address: only "+ Add new address"', (t) async {
      final (l, opened) = await pump(t, const []);
      expect(find.text(l.chooseLocationT), findsOneWidget);
      expect(find.byType(LocationRow), findsNothing);
      expect(find.text(l.showAllAddresses), findsNothing);
      await t.tap(find.text(l.addNewAddress));
      // Straight to the new-address form, as the default.
      expect(opened, [AppRoutes.addressFormDefault]);
      expect(t.takeException(), isNull);
      await t.pump(const Duration(seconds: 2));
    });

    testWidgets('$lang: first three, default checked, ⋮, show all', (t) async {
      final (l, opened) = await pump(t, const [_a, _b, _c, _d]);
      expect(find.byType(LocationRow), findsNWidgets(3));
      expect(find.text("Gym", findRichText: true), findsNothing);
      final row = t.widget<LocationRow>(find.byType(LocationRow).first);
      expect(row.selected, isTrue);
      expect(
        t.widget<LocationRow>(find.byType(LocationRow).at(1)).selected,
        isFalse,
      );
      // Apartment, floor, building, street, zone.
      expect(find.text(locationDetails(l, _a)), findsOneWidget);
      expect(locationDetails(l, _a), contains(l.floorShort(iso('12'))));
      expect(locationDetails(l, _b), l.plateZ(iso('66')));
      expect(t.takeException(), isNull);

      // ⋮ on the second (not the default): Edit / Set as default / Delete.
      await t.tap(find.byTooltip(l.addrMore).at(1));
      await t.pumpAndSettle();
      expect(find.text(l.addrMenuEdit), findsOneWidget);
      expect(find.text(l.addrSetDefault), findsOneWidget);
      expect(find.text(l.addrMenuDelete), findsOneWidget);
      await t.tap(find.text(l.addrMenuEdit));
      await t.pumpAndSettle();
      expect(opened, ['${AppRoutes.addressForm}?id=a2']);

      await t.tap(find.text(l.showAllAddresses));
      await t.tap(find.text(l.addNewAddress));
      expect(opened.sublist(1), [AppRoutes.addresses, AppRoutes.addressForm]);
      expect(t.takeException(), isNull);
      await t.pump(const Duration(seconds: 2));
    });
  }
}
