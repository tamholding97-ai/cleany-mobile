import 'dart:async';

import 'package:cleany/app/providers/app_providers.dart';
import 'package:cleany/app/providers/auth_session_provider.dart';
import 'package:cleany/app/providers/language_refresh_provider.dart';
import 'package:cleany/app/providers/locale_provider.dart';
import 'package:cleany/features/catalog/domain/entities/catalog.dart';
import 'package:cleany/features/catalog/presentation/providers/catalog_providers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../test_utils/hive_test_utils.dart';
import '../../test_utils/sample_config.dart';

class _SignedOut extends AuthSessionController {
  @override
  Future<bool> build() async => false;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a guest switching language loads the catalogue again', () async {
    var loads = 0;
    final container = ProviderContainer(
      overrides: [
        sampleConfigOverride,
        hiveServiceProvider.overrideWithValue(MemoryHiveService()),
        authSessionProvider.overrideWith(_SignedOut.new),
        catalogProvider.overrideWith((ref) {
          loads++;
          return Completer<Catalog>().future;
        }),
      ],
    );
    addTearDown(container.dispose);
    container.read(languageRefreshProvider);
    await container.read(authSessionProvider.future);
    container.listen(catalogProvider, (_, _) {});
    expect(loads, 1);

    await container
        .read(localeProvider.notifier)
        .setLocale(const Locale('ar'));
    container.read(catalogProvider);
    expect(loads, 2);
  });
}
