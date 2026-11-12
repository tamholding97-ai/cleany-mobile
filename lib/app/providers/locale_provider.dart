import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/local_storage_keys.dart';
import 'app_providers.dart';

/// The user's chosen locale, persisted in Hive (`SettingsKeys` — not API
/// cache, not sensitive, so neither `CacheManager` nor
/// `SecureStorageService` is the right home for it). `null` means "follow
/// the system locale" — `MaterialApp.router(locale: ...)` treats a `null`
/// locale as "resolve from `supportedLocales`/the device" automatically.
///
/// State starts `null` and hydrates from Hive asynchronously in the
/// background rather than gating app startup on it (unlike
/// `authSessionProvider`, an unpersisted locale choice isn't worth a
/// splash-screen wait) — on a cold start with a saved non-system locale,
/// there's a brief instant where the system locale renders first.
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    _hydrate();
    return null;
  }

  Future<void> _hydrate() async {
    final code = await ref
        .read(hiveServiceProvider)
        .read<String>(SettingsKeys.box, SettingsKeys.locale);
    if (code != null) state = Locale(code);
  }

  Future<void> setLocale(Locale? locale) async {
    state = locale;
    final hive = ref.read(hiveServiceProvider);
    if (locale == null) {
      await hive.delete(SettingsKeys.box, SettingsKeys.locale);
    } else {
      await hive.write(
        SettingsKeys.box,
        SettingsKeys.locale,
        locale.languageCode,
      );
    }
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);
