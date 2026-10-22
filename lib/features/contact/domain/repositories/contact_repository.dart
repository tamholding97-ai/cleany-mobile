import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failure.dart';
import '../entities/app_contact_channels.dart';

abstract class ContactRepository {
  Future<Either<Failure, AppContactChannels>> fetchContactChannels();
}
