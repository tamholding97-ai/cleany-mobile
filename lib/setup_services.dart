import 'package:Cleany/core/service/theme_service/theme_service.dart';
import 'package:Cleany/features/auth/data/data_sources/auth_data_source.dart';
import 'package:Cleany/features/auth/data/repositories/auth_repo_impl.dart';
import 'package:Cleany/features/auth/domain/repositories/auth_repo.dart';
import 'package:Cleany/features/auth/domain/use_cases/create_account_use_case.dart';
import 'package:Cleany/features/auth/domain/use_cases/update_account_use_case.dart';
import 'package:Cleany/features/auth/domain/use_cases/update_fcm_token_use_case.dart';
import 'package:Cleany/features/auth/domain/use_cases/delete_account_use_case.dart';
import 'package:Cleany/features/auth/domain/use_cases/login_user_use_case.dart';
import 'package:Cleany/features/auth/domain/use_cases/register_user_use_case.dart';
import 'package:Cleany/features/auth/domain/use_cases/password_reset_flow_use_cases.dart';
import 'package:Cleany/features/address/data/datasources/address_remote_data_source.dart';
import 'package:Cleany/features/address/data/repositories/address_repo_impl.dart';
import 'package:Cleany/features/address/domain/repositories/address_repo.dart';
import 'package:Cleany/features/address/domain/use_cases/address_use_cases.dart';
import 'package:Cleany/features/home/data/data_source/home_data_source.dart';
import 'package:Cleany/features/home/data/repostories/home_repo_imp.dart';
import 'package:Cleany/features/home/domain/repositories/home_repo.dart';
import 'package:Cleany/features/home/domain/use_case/home_use_case.dart';
import 'package:Cleany/features/order/data/data_source/order_data_source.dart';
import 'package:Cleany/features/order/data/repo/order_repo_imp.dart';
import 'package:Cleany/features/order/domain/repo/order_repo.dart';
import 'package:Cleany/features/order/domain/use_case/create_booking_use_case.dart';
import 'package:Cleany/features/order/domain/use_case/create_checkout_payment_use_case.dart';
import 'package:Cleany/features/order/domain/use_case/fetch_tracking_use_case.dart';
import 'package:Cleany/features/order/domain/use_case/order_use_case.dart';
import 'package:Cleany/features/wallet/data/datasources/wallet_data_source.dart';
import 'package:Cleany/features/wallet/data/repositories/wallet_repo_impl.dart';
import 'package:Cleany/features/wallet/domain/repositories/wallet_repo.dart';
import 'package:Cleany/features/wallet/domain/use_cases/create_payment_link_use_case.dart';
import 'package:Cleany/features/wallet/domain/use_cases/fetch_transactions_use_case.dart';
import 'package:Cleany/features/favourites/data/datasources/favourites_data_source.dart';
import 'package:Cleany/features/favourites/data/repositories/favourites_repo_impl.dart';
import 'package:Cleany/features/favourites/domain/repositories/favourites_repo.dart';
import 'package:Cleany/features/favourites/domain/use_cases/favourites_use_cases.dart';
import 'package:Cleany/features/contact/data/datasources/contact_remote_data_source.dart';
import 'package:Cleany/features/contact/data/repositories/contact_repository_impl.dart';
import 'package:Cleany/features/contact/domain/repositories/contact_repository.dart';
import 'package:Cleany/features/contact/domain/use_cases/fetch_contact_channels_use_case.dart';
import 'package:Cleany/features/notifications/data/datasources/notifications_data_source.dart';
import 'package:Cleany/features/notifications/data/repositories/notifications_repo_impl.dart';
import 'package:Cleany/features/notifications/domain/repositories/notifications_repo.dart';
import 'package:Cleany/features/notifications/domain/use_cases/notifications_use_cases.dart';
import 'package:flutter_firebase_chat/flutter_firebase_chat.dart' show flutterFirebaseChatLocator;

import 'package:local_auth/local_auth.dart';
import 'core/service/device_location_service.dart';
import 'core/service/image_picker_cropper.dart';
import 'core/service/local_data_manager.dart';
import 'core/service/localization_service/localization_service.dart';
import 'core/service/webservice/dio_helper.dart';

import 'main.dart';

Future setupLocator() async {
  //DATABASE
  getIt.registerSingleton<LocalDataManager>(
      await GetStorageManagerImpl().init());

  // Chat package uses its own [LocalDataManager] type in GetIt (distinct from Cleany's).
  await flutterFirebaseChatLocator();

  //NETWORK
  getIt.registerSingleton<ApiService>(ApiService());
  //LOCALIZATION
  getIt.registerSingleton<LocaleService>(
      LocaleService(getIt<LocalDataManager>()));
  //THEME
  getIt
      .registerSingleton<ThemeService>(ThemeService(getIt<LocalDataManager>()));
  //IMAGE PICKER
  getIt.registerLazySingleton<ImagePickerService>(
      () => ImagePickerServiceImpl());
  getIt.registerLazySingleton<DeviceLocationService>(
      () => DeviceLocationServiceImpl());

  getIt.registerLazySingleton<LocalAuthentication>(() => LocalAuthentication());


 
    /// auth
  getIt.registerLazySingleton<AuthDataSource>(
      () => AuthDataSourceImpl(getIt<ApiService>()));
  getIt.registerLazySingleton<AuthRepo>(
      () => AuthRepoImpl(getIt<AuthDataSource>()));
  getIt.registerLazySingleton<LoginUserUseCase>(
      () => LoginUserUseCase(getIt<AuthRepo>()));
  getIt.registerLazySingleton<RegisterUserUseCase>(
      () => RegisterUserUseCase(getIt<AuthRepo>()));
  getIt.registerLazySingleton<CreateAccountUseCase>(
      () => CreateAccountUseCase(getIt<AuthRepo>()));
  getIt.registerLazySingleton<UpdateAccountUseCase>(
      () => UpdateAccountUseCase(getIt<AuthRepo>()));
  getIt.registerLazySingleton<LogOutUserUseCase>(
      () => LogOutUserUseCase(getIt<AuthRepo>()));
  getIt.registerLazySingleton<DeleteAccountUseCase>(
      () => DeleteAccountUseCase(getIt<AuthRepo>()));
  getIt.registerLazySingleton<UpdateFcmTokenUseCase>(
      () => UpdateFcmTokenUseCase(getIt<AuthRepo>()));
  getIt.registerLazySingleton<SendPasswordResetOtpUseCase>(
      () => SendPasswordResetOtpUseCase(getIt<AuthRepo>()));
  getIt.registerLazySingleton<ResetPasswordUseCase>(
      () => ResetPasswordUseCase(getIt<AuthRepo>()));

    getIt.registerLazySingleton<HomeDataSource>(
      () => HomeDataSourceImp(apiService: getIt<ApiService>()));
  getIt.registerLazySingleton<HomeRepo>(
      () => HomeRepoImp(homeDataSource: getIt<HomeDataSource>()));
  getIt.registerLazySingleton<FetchCategoriesUseCase>(
      () => FetchCategoriesUseCase(homeRepo:  getIt<HomeRepo>()));

  getIt.registerLazySingleton<FetchCompaniesUseCase>(
      () => FetchCompaniesUseCase(homeRepo:  getIt<HomeRepo>()));   
  getIt.registerLazySingleton<FetchCategoryDetailsUseCase>(
      () => FetchCategoryDetailsUseCase(homeRepo:  getIt<HomeRepo>())); 
    getIt.registerLazySingleton<FetchCompanyDetailsUseCase>(
      () => FetchCompanyDetailsUseCase(homeRepo:  getIt<HomeRepo>()));   
    getIt.registerLazySingleton<FetchAvaiableSlots>(
      () => FetchAvaiableSlots(homeRepo:  getIt<HomeRepo>())); 
    getIt.registerLazySingleton<FetchOfferUseCase>(
      () => FetchOfferUseCase(homeRepo: getIt<HomeRepo>())
    );
    getIt.registerLazySingleton<FetchRegionsUseCase>(
      () => FetchRegionsUseCase(homeRepo: getIt<HomeRepo>())
    );
    getIt.registerLazySingleton<OrderDataSource>(
      () => OrderDataSourceImp(apiService: getIt<ApiService>())
    );
    getIt.registerLazySingleton<OrderRepo>(
      () => OrderRepoImp(orderDataSource: getIt<OrderDataSource>()),
    );
    getIt.registerLazySingleton<FetchOrderUseCase>(
      () => FetchOrderUseCase(orderRepo: getIt<OrderRepo>()),
    );
    getIt.registerLazySingleton<FetchTrackingUseCase>(
      () => FetchTrackingUseCase(orderRepo: getIt<OrderRepo>()),
    );
    getIt.registerLazySingleton<CreateBookingUseCase>(
      () => CreateBookingUseCase(orderRepo: getIt<OrderRepo>()),
    );
    getIt.registerLazySingleton<CreateCheckoutPaymentUseCase>(
      () => CreateCheckoutPaymentUseCase(orderRepo: getIt<OrderRepo>()),
    );

    getIt.registerLazySingleton<WalletDataSource>(
      () => WalletDataSourceImpl(apiService: getIt<ApiService>()),
    );
    getIt.registerLazySingleton<WalletRepo>(
      () => WalletRepoImpl(walletDataSource: getIt<WalletDataSource>()),
    );
    getIt.registerLazySingleton<CreatePaymentLinkUseCase>(
      () => CreatePaymentLinkUseCase(walletRepo: getIt<WalletRepo>()),
    );
    getIt.registerLazySingleton<FetchTransactionsUseCase>(
      () => FetchTransactionsUseCase(walletRepo: getIt<WalletRepo>()),
    );

    getIt.registerLazySingleton<FavouritesDataSource>(
      () => FavouritesDataSourceImpl(apiService: getIt<ApiService>()),
    );
    getIt.registerLazySingleton<FavouritesRepo>(
      () => FavouritesRepoImpl(dataSource: getIt<FavouritesDataSource>()),
    );
    getIt.registerLazySingleton<FetchFavouritesUseCase>(
      () => FetchFavouritesUseCase(repo: getIt<FavouritesRepo>()),
    );
    getIt.registerLazySingleton<ToggleFavouriteUseCase>(
      () => ToggleFavouriteUseCase(repo: getIt<FavouritesRepo>()),
    );

    getIt.registerLazySingleton<NotificationsDataSource>(
      () => NotificationsDataSourceImpl(apiService: getIt<ApiService>()),
    );
    getIt.registerLazySingleton<NotificationsRepo>(
      () => NotificationsRepoImpl(dataSource: getIt<NotificationsDataSource>()),
    );
    getIt.registerLazySingleton<FetchNotificationsUseCase>(
      () => FetchNotificationsUseCase(repo: getIt<NotificationsRepo>()),
    );
    getIt.registerLazySingleton<MarkNotificationReadUseCase>(
      () => MarkNotificationReadUseCase(repo: getIt<NotificationsRepo>()),
    );
    getIt.registerLazySingleton<MarkAllNotificationsReadUseCase>(
      () => MarkAllNotificationsReadUseCase(repo: getIt<NotificationsRepo>()),
    );

    getIt.registerLazySingleton<ContactRemoteDataSource>(
      () => ContactRemoteDataSourceImpl(apiService: getIt<ApiService>()),
    );
    getIt.registerLazySingleton<ContactRepository>(
      () => ContactRepositoryImpl(remote: getIt<ContactRemoteDataSource>()),
    );
    getIt.registerLazySingleton<FetchContactChannelsUseCase>(
      () => FetchContactChannelsUseCase(repository: getIt<ContactRepository>()),
    );

  getIt.registerLazySingleton<AddressRemoteDataSource>(
    () => AddressRemoteDataSourceImpl(apiService: getIt<ApiService>()),
  );
  getIt.registerLazySingleton<AddressRepo>(
    () => AddressRepoImpl(remote: getIt<AddressRemoteDataSource>()),
  );
  getIt.registerLazySingleton<FetchSavedAddressesUseCase>(
    () => FetchSavedAddressesUseCase(repo: getIt<AddressRepo>()),
  );
  getIt.registerLazySingleton<CreateSavedAddressUseCase>(
    () => CreateSavedAddressUseCase(repo: getIt<AddressRepo>()),
  );
}
