import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/local_storage_keys.dart';
import 'app_providers.dart';

/// The Shop tab's dot: until the Shop is first opened on this device.
class ShopSeenController extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async =>
      await ref
          .read(hiveServiceProvider)
          .read<bool>(SettingsKeys.box, SettingsKeys.shopSeen) ??
      false;

  Future<void> markSeen() async {
    state = const AsyncData(true);
    await ref
        .read(hiveServiceProvider)
        .write(SettingsKeys.box, SettingsKeys.shopSeen, true);
  }
}

final shopSeenProvider = AsyncNotifierProvider<ShopSeenController, bool>(
  ShopSeenController.new,
);
