import 'package:dio/dio.dart';
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';
import '../../domain/entities/app_contact_channels.dart';
import '../../domain/repositories/contact_repository.dart';
import '../datasources/contact_remote_data_source.dart';

class ContactRepositoryImpl implements ContactRepository {
  ContactRepositoryImpl({required ContactRemoteDataSource remote})
      : _remote = remote;

  final ContactRemoteDataSource _remote;

  @override
  Future<Either<Failure, AppContactChannels>> fetchContactChannels() async {
    try {
      final model = await _remote.fetchContactChannels();
      return Right(model.toEntity());
    } catch (e) {
      if (e is DioException) {
        return Left(ServerFailure.fromDioError(e));
      }
      return Left(GeneralError(e));
    }
  }
}
