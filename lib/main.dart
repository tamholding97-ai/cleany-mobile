import 'dart:io';
import 'package:Cleany/config/app_theme.dart';
import 'package:Cleany/firebase_options.dart';
import 'package:Cleany/setup_services.dart';
import 'package:Cleany/ui/ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'config/app_routes.dart';
import 'config/app_string.dart';
import 'config/app_translation.dart';
import 'config/constants.dart';
import 'core/enum/language.dart';
import 'core/service/localization_service/localization_service.dart';
import 'core/service/theme_mode_service.dart';
import 'features/offline/no_wifi.dart';
import 'features/splash/controllers/splash_controller.dart';
import 'features/splash/views/splash_view.dart';
import 'helper/responsive.dart';

final GetIt getIt = GetIt.instance;

final ProviderContainer providerContainer = ProviderContainer(
  observers: [
    if (kDebugMode && Constants.loggerRiverPod) _Logger(),
  ],
);

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }
  debugPrint('FCM background message: ${message.messageId}');
}

Future<void> _ensureFirebaseCoreInitialized() async {
  if (Firebase.apps.isNotEmpty) return;
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  await _ensureFirebaseCoreInitialized();
  await setupLocator();
  Get.updateLocale(localeService.getLocale().locale);
  runApp(UncontrolledProviderScope(
    container: providerContainer,
    child: const MyApp(),
  ));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, ref) {
    responsiveInit(context);
    return ScreenUtilInit(
      fontSizeResolver: FontSizeResolvers.height,
      minTextAdapt: true,
      splitScreenMode: true,
      designSize: const Size(375, 812),
      builder: (context, child) {
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            FocusManager.instance.primaryFocus?.unfocus();
          },
          child: GetMaterialApp(
            supportedLocales: Language.values.map((e) => e.locale).toList(),
            locale: Get.locale ?? localeService.handleLocaleInMain,
            fallbackLocale: Language.english.locale,
            defaultTransition: Platform.isIOS ? Transition.cupertino : null,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            translations: Translation(),
            debugShowCheckedModeBanner: false,
            builder: (context, widget) {
              final locale = Get.locale ?? localeService.handleLocaleInMain;
              final isArabicUi = locale.languageCode == 'ar';
              final themed = Theme(
                data: isArabicUi ? getLightThemeArabic() : getLightTheme(),
                child: MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.noScaling),
                  child: Consumer(
                      child: widget,
                      builder: (context, ref, child) {
                        final hasConnection = ref.watch(isInternetOk);
                        return AnnotatedRegion<SystemUiOverlayStyle>(
                          value: UIHelper.getSystemOverlayStyle(
                              ref.watch(isDarkModeProvider)),
                          child: IndexedStack(
                            index: kDebugMode
                                ? 0
                                : hasConnection
                                    ? 0
                                    : 1,
                            children: [
                              child!,
                              const NoWifi(),
                            ],
                          ),
                        );
                      }),
                ),
              );
              return Directionality(
                textDirection: isArabicUi
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: themed,
              );
            },
            theme: getLightTheme(),
            darkTheme: getDarkTheme(),
            transitionDuration: Duration(milliseconds: 800),
            title: AppString.appName,
            themeMode: ThemeMode.light,
            // initialRoute: '/',
            getPages: appRoutes,
            home: const SplashView(),
          ),
        );
      },
    );
  }
}

class _Logger extends ProviderObserver {
  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    Logger().e(
      '''
{
  "provider": "${provider.name ?? provider.runtimeType}",
  "previousValue": "$previousValue",
  "newValue": "$newValue"
}''',
    );
  }
}
