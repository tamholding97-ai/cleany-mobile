import 'package:Cleany/features/auth/presentation/view/register_page.dart';
import 'package:Cleany/features/profile/presentation/providers/device_location_provider.dart';
import 'package:Cleany/features/offline/no_wifi.dart';
import 'package:Cleany/helper/riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';

// import 'package:safe_device/safe_device.dart';
import '../../../../config/app_font.dart';
import '../../../../helper/responsive.dart';
import '../../../../ui/shared_widgets/error_widget.dart';
import '../../../../ui/shared_widgets/shimmer_loader.dart';
import '../../../../ui/shared_widgets/logo_widget.dart';
import '../../auth/presentation/view/login_page.dart';
import '../../onboarding/view/onboard_screen.dart';
import '../../root/view/root_view.dart';

import '../../../../core/service/auth_service.dart';
import '../controllers/splash_controller.dart';

class SplashView extends ConsumerStatefulWidget {
  const SplashView({super.key});

  @override
  ConsumerState<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends ConsumerState<SplashView>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(duration: const Duration(seconds: 3), vsync: this);
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
    _controller.repeat(reverse: true);
    WidgetsBinding.instance.addPostFrameCallback((duration) async {
      ref.read(currentDeviceAddressProvider.future);
      Future.delayed(const Duration(seconds: 1));
      if (!await isRealDevice()) {
        Get.offAll(() => const ViolationScreen());
      }
    });
  }

  Future<bool> isRealDevice() async {
    await Future.delayed(const Duration(seconds: 1));
    // final isRealDevice = await SafeDevice.isRealDevice;
    // final isSafeDevice = await SafeDevice.isSafeDevice;
    //
    // return kDebugMode ? true : (isRealDevice && isSafeDevice);
    return true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    responsiveInit(context);
    final provider = ref.watch(splashProvider);
    ref.listen(splashProvider, (previous, next) {
      if (previous?.hasValue == false && next.hasValue) {
        switch (next.value!) {
          case SplashNavigate.home:
            // Set user from fetch result before navigating so home shows profile, not Guest
            final user = ref.read(fetchUserProvider).valueOrNull;
            if (user != null) {
              ref.read(userProvider.notifier).state = user;
            }
            Get.offAll(() => const RootView());
            break;
          case SplashNavigate.login:
            Get.offAll(() => const LoginPage());
            break;
        }
      }
    });
    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Consumer(
        builder: (context, ref, child) {
          final isUpdateAvailable = ref.watch(isUpdateAvailableProvider);
          if (isUpdateAvailable) {
            return Text(
              "${"Loading some updates".tr} ...",
              style: AppFont.font16W600Gray2,
            );
          } else {
            return const SizedBox.shrink();
          }
        },
      ),
      body: Container(
        decoration: BoxDecoration(
               color:Colors.white.withAlpha(100),
            
             ),
        child: provider.customWhen(
            refreshable: splashProvider.future,
            ref: ref,
            data: (data) {
              return Center(
                child: ScaleTransition(
                  scale: _animation,
                  child: const LogoWidget(),
                ),
              );
            },
            error: (o, b) {
              return Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const LogoWidget(),
                        CustomErrorWidget(
                          object: o,
                          stackTrace: b,
                          onRetry: () => ref.refresh(splashProvider.future),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
            loading: () => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ScaleTransition(
                        scale: _animation,
                        child: const LogoWidget(),
                      ),
                      const SizedBox(height: 28),
                      const ShimmerLoader(
                        width: 160,
                        height: 10,
                        borderRadius: 5,
                      ),
                    ],
                  ),
                )),
      ),
    );
  }
}
