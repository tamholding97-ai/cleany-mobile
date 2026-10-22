import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/use_cases/use_case.dart';
import '../entities/app_contact_channels.dart';
import '../repositories/contact_repository.dart';

class FetchContactChannelsUseCase extends UseCaseNoParam<AppContactChannels> {
  FetchContactChannelsUseCase({required ContactRepository repository})
      : _repository = repository;

  final ContactRepository _repository;

  @override
  Future<Either<Failure, AppContactChannels>> call([void param]) async {
    return _repository.fetchContactChannels();
  }
}
