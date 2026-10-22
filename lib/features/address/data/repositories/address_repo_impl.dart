import 'package:Cleany/core/errors/failure.dart';
import 'package:Cleany/features/address/data/datasources/address_remote_data_source.dart';
import 'package:Cleany/features/address/data/models/saved_address_model.dart';
import 'package:Cleany/features/address/domain/repositories/address_repo.dart';
import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

class AddressRepoImpl implements AddressRepo {
  AddressRepoImpl({required this.remote});

  final AddressRemoteDataSource remote;

  @override
  Future<Either<Failure, List<SavedAddressModel>>> getAddresses() async {
    try {
      final list = await remote.fetchAddresses();
      return Right(list);
    } on DioException catch (e) {
      return Left(ServerFailure.fromDioError(e));
    } catch (e) {
      return Left(GeneralError(e));
    }
  }

  @override
  Future<Either<Failure, SavedAddressModel>> createAddress(
    Map<String, String> fields,
  ) async {
    try {
      final row = await remote.createAddress(fields);
      return Right(row);
    } on DioException catch (e) {
      return Left(ServerFailure.fromDioError(e));
    } catch (e) {
      return Left(GeneralError(e));
    }
  }
}
