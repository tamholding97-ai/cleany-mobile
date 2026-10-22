import 'package:Cleany/features/address/data/models/saved_address_model.dart';
import 'package:Cleany/features/address/domain/use_cases/address_use_cases.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../main.dart';

/// Saved addresses for checkout (Bearer).
final fetchSavedAddressesProvider =
    FutureProvider.autoDispose<List<SavedAddressModel>>((ref) async {
  final res = await getIt<FetchSavedAddressesUseCase>().call();
  return res.fold((l) => throw l, (r) => r);
});

/// Submit-button loading for [CreateAddressScreen].
final addAddressesProvider = StateProvider<bool>((ref) => false);
