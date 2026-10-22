
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import '../../../../gen/assets.gen.dart';
import '../../../config/app_color.dart';
import '../../../core/service/local_data_manager.dart';
import '../../../ui/shared_widgets/custom_filled_button.dart';
import '../../auth/presentation/view/login_page.dart';
import '../../auth/presentation/view/register_page.dart';

final isUserProvider = StateProvider<bool>((ref) => true);

class GetStartedScreen extends ConsumerWidget {
  const GetStartedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
              top: -550,
              left: -280,
              child: Transform.rotate(
                angle: -.4,
                child: Container(
                  height: 800,
                  width: 800,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColor.primaryWhite2.withAlpha(40),
                  ),
                ),
              )),
          Padding(
            padding: const EdgeInsets.only(bottom: 60),
            child: Center(
              child: Image.asset(
                Assets.base.logo.path,
                height: 250.h,
              ),
            ),
          ),
          Positioned(
            bottom: 50,
            left: 10,
            right: 10,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  CustomFilledButton(
                    text: "Start as student".tr,
                    textSize: 18,
                    onPressed: () async {
                      dataManager.setSecondTime();
                      ref.read(isUserProvider.notifier).state = true;
                      Get.offAll(() => LoginPage());
                    },
                  ),
                  Gap(10),
                  CustomFilledButton(
                    text: "Start as doctor".tr,
                    textSize: 18,
                    onPressed: () async {
                      dataManager.setSecondTime();
                      ref.read(isUserProvider.notifier).state = false;
                      Get.offAll(() => LoginPage());
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
