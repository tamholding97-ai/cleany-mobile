import 'package:Cleany/features/address/data/models/saved_address_model.dart';
import 'package:Cleany/features/address/domain/repositories/address_repo.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';

class FetchSavedAddressesUseCase
    extends UseCaseNoParam<List<SavedAddressModel>> {
  FetchSavedAddressesUseCase({required this.repo});

  final AddressRepo repo;

  @override
  Future<Either<Failure, List<SavedAddressModel>>> call([void param]) {
    return repo.getAddresses();
  }
}

class CreateSavedAddressUseCase
    extends UseCaseParam<SavedAddressModel, Map<String, String>> {
  CreateSavedAddressUseCase({required this.repo});

  final AddressRepo repo;

  @override
  Future<Either<Failure, SavedAddressModel>> call(
    Map<String, String> params,
  ) {
    return repo.createAddress(params);
  }
}
