import 'package:Cleany/features/home/presentation/view/home_screen.dart';
import 'package:Cleany/features/order/presentation/view/order_screen.dart';
import 'package:Cleany/features/profile/view/profile_screen.dart';
import 'package:Cleany/features/wallet/view/wallet_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_firebase_chat/flutter_firebase_chat.dart' as chat;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:liquid_circle_floating_nav_bar/curved_navigation_bar_item.dart';
import 'package:liquid_circle_floating_nav_bar/liquid_circle_floating_nav_bar.dart';
import '../../../../config/app_font.dart';
import '../../../../core/guest_mode_guard.dart';
import '../../../../core/service/auth_service.dart';
import '../../../../ui/shared_widgets/auth_required_prompt.dart';
import '../../../../helper/responsive.dart';
import '../../../../packages/flutter_close_app.dart';
import '../../../gen/assets.gen.dart';
import '../controller/root_controller.dart';

final hideNavBarProvider = StateProvider.autoDispose<bool>((ref) {
  return false;
});

class RootView extends ConsumerStatefulWidget {
  const RootView({super.key});

  @override
  ConsumerState<RootView> createState() => _RootViewState();
}

class _RootViewState extends ConsumerState<RootView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(userProvider);
      if (user == null) return;
      chat.ChatServiceInit.initialize(
        userData: chat.UserData(
            id: int.tryParse(user.id.toString() ?? '') ?? 0,
            name: user.name,
            email: user.email,
            profilePicture: user.profilePhoto,
            role: user.role,
            // phone: user.phone
            
            ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    responsiveInit(context);
    final selectedIndex = ref.watch(rootIndex);
    final controller = ref.read(rootIndex.notifier);

    return FlutterCloseAppPage(
      condition: selectedIndex == 0,
      onCloseFailed: () {
        if (selectedIndex != 0) {
          final controller = ref.read(rootIndex.notifier);

          controller.reset();
        } else {
          Fluttertoast.showToast(
            msg: 'Press again to exit'.tr,
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.BOTTOM,
          );
        }
      },
      child: Consumer(
        builder: (context, ref, child) {
          return Scaffold(
            body: Stack(
              children: [
                Consumer(
                  builder: (context, ref, child) {
                    final selectedIndex = ref.watch(rootIndex);
                    final args = ref.read(rootIndex.notifier).args;
                    return getView(
                        selectedIndex, args: args, ref);
                  },
                ),
                Positioned(
                  bottom: MediaQuery.of(context).padding.bottom ,
                  left: 10,
                  right: 10,
                  child: LiquidCircleFloatingNavBar(
                    color:  Color(0xFF233752),
                    backgroundColor:  Color(0xFF233752),
                    index: ref.watch(rootIndex),
                    // enableGlass: true,
                    // iconPadding: 16,
                    height: 70,
                    items: [
                      CurvedNavigationBarItem(
                          child: SvgPicture.asset(
                        'assets/base/home.svg',
                            color: controller.isSelectedIndex(0)
                                ? AppColor.primary
                                : AppColor.white,
                                
                            height: 21,
                          ),
                          label: "Home".tr,
                          labelStyle: AppFont.font14W500White),
                      CurvedNavigationBarItem(
                          child: Image.asset(
                            Assets.base.order,
                            color: controller.isSelectedIndex(1)
                                ? AppColor.primary
                                : AppColor.white,
                            height: 21,
                            errorBuilder: (_, __, ___) => Icon(
                              Icons.receipt_long,
                              size: 21,
                              color: controller.isSelectedIndex(1)
                                  ? AppColor.primary
                                  : AppColor.white,
                            ),
                          ),
                          label: "Order".tr,
                          labelStyle: AppFont.font14W500White),
                      CurvedNavigationBarItem(
                          child: Image.asset(
                            Assets.base.folderOpenSvgrepoCom,
                            color: controller.isSelectedIndex(2)
                                ? AppColor.primary
                                : AppColor.white,
                            height: 21,
                          ),
                          labelStyle: AppFont.font14W500White,
                          label: "wallet".tr),
                    
                      CurvedNavigationBarItem(
                          child: Icon(
                            CupertinoIcons.person,
                            color: controller.isSelectedIndex(4)
                                ? AppColor.primary
                                : AppColor.white,
                            size: 21,
                          ),
                          labelStyle: AppFont.font14W500White,
                          label: "Profile".tr),
                    ],
                    onTap: (index) {
                      if (GuestModeGuard.requiresSignIn && index != 0) {
                        showAuthRequiredPrompt(
                          context,
                          title: 'Sign in required'.tr,
                          message:
                              'Log in or register to use Orders, Wallet, and Profile.'
                                  .tr,
                        );
                        return;
                      }
                      controller.setSelectedIndex(index);
                    },
                  ),
                )
              ],
            ),
          );
        },
      ),
    );
  }

  Widget getView(int index, WidgetRef ref,
      {Map<String, dynamic>? args,
      PageController? controller,
     }) {
    final profileNotCompleted = ref.watch(isNeedToCompleteProfile);
    return switch (index) {
      0 => HomeScreen(profileNotCompleted),
      1 => const OrderScreen(),
      2 => const WalletScreen(),
      _ => const ProfileScreen(),
    };
  }
}
