import 'package:Cleany/features/address/data/models/saved_address_model.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';

abstract class AddressRepo {
  Future<Either<Failure, List<SavedAddressModel>>> getAddresses();
  Future<Either<Failure, SavedAddressModel>> createAddress(
    Map<String, String> fields,
  );
}
