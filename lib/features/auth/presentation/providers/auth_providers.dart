import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/app_providers.dart';
import '../../data/datasources/auth_remote_data_source.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/sample_auth_repository.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';

/// DI wiring for auth: AuthRemoteDataSource -> AuthRepository -> UseCases
/// -> ViewModels.
final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ref.watch(appConfigProvider).useSampleData
      ? SampleAuthRepository(ref.watch(storageManagerProvider))
      : AuthRepositoryImpl(
          AuthRemoteDataSource(ref.watch(dioClientProvider)),
          ref.watch(storageManagerProvider),
          ref.watch(secureStorageServiceProvider),
        ),
);

final loginUseCaseProvider = Provider<LoginUseCase>(
  (ref) => LoginUseCase(ref.watch(authRepositoryProvider)),
);

final createAccountUseCaseProvider = Provider<CreateAccountUseCase>(
  (ref) => CreateAccountUseCase(ref.watch(authRepositoryProvider)),
);

final verifyEmailUseCaseProvider = Provider<VerifyEmailUseCase>(
  (ref) => VerifyEmailUseCase(ref.watch(authRepositoryProvider)),
);

final sendOtpUseCaseProvider = Provider<SendOtpUseCase>(
  (ref) => SendOtpUseCase(ref.watch(authRepositoryProvider)),
);

final requestLoginCodeUseCaseProvider = Provider<RequestLoginCodeUseCase>(
  (ref) => RequestLoginCodeUseCase(ref.watch(authRepositoryProvider)),
);

final resetPasswordUseCaseProvider = Provider<ResetPasswordUseCase>(
  (ref) => ResetPasswordUseCase(ref.watch(authRepositoryProvider)),
);

final getCurrentUserUseCaseProvider = Provider<GetCurrentUserUseCase>(
  (ref) => GetCurrentUserUseCase(ref.watch(authRepositoryProvider)),
);

final updateAccountUseCaseProvider = Provider<UpdateAccountUseCase>(
  (ref) => UpdateAccountUseCase(ref.watch(authRepositoryProvider)),
);

final updateFcmTokenUseCaseProvider = Provider<UpdateFcmTokenUseCase>(
  (ref) => UpdateFcmTokenUseCase(ref.watch(authRepositoryProvider)),
);

final logoutUseCaseProvider = Provider<LogoutUseCase>(
  (ref) => LogoutUseCase(ref.watch(authRepositoryProvider)),
);

final deleteAccountUseCaseProvider = Provider<DeleteAccountUseCase>(
  (ref) => DeleteAccountUseCase(ref.watch(authRepositoryProvider)),
);
