import 'package:get/get.dart';
import '../features/auth/presentation/view/login_page.dart';
import '../features/auth/presentation/view/register_page.dart';
import '../features/offline/no_wifi.dart';
import '../features/root/view/root_view.dart';
import '../features/splash/views/splash_view.dart';

final List<GetPage> appRoutes = [
  GetPage(
    name: '/',
    page: () => const SplashView(),
  ),
  GetPage(
    name: '/no-wifi',
    page: () => const NoWifi(),
  ),
  GetPage(
    name: '/login',
    page: () => const LoginPage(),
  ),
  GetPage(
    name: '/register',
    page: () => const RegisterPage(),
  ),
  GetPage(
    name: '/home',
    page: () => const RootView(),
  ),
];
