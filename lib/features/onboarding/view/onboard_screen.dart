import 'package:Cleany/config/app_font.dart';
import 'package:Cleany/features/onboarding/view/get_started_screen.dart';
import 'package:Cleany/ui/shared_widgets/scaffold_back_ground.dart';
import 'package:flutter_onboarding_slider/flutter_onboarding_slider.dart'
    show OnBoardingSlider, FinishButtonStyle;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import '../../../../config/app_color.dart';
import '../../../../core/service/local_data_manager.dart';
import '../../../../helper/responsive.dart';
import '../../auth/presentation/view/login_page.dart';
import '../controller/onboarding_controller.dart';

class OnboardScreen extends ConsumerStatefulWidget {
  const OnboardScreen({super.key});

  @override
  ConsumerState<OnboardScreen> createState() => _OnboardScreenState();
}

class _OnboardScreenState extends ConsumerState<OnboardScreen> {
  @override
  Widget build(BuildContext context) {
    responsiveInit(context);
    final provider = ref.watch(onboardListProvider);
    return Stack(
      children: [
        OnBoardingSlider(
          headerBackgroundColor: Colors.transparent,
          pageBackgroundColor: Colors.transparent,
          indicatorPosition: 30,
          centerBackground: true,
          skipIcon: const Icon(Icons.arrow_forward,color: AppColor.backGroundColor,),
          finishButtonTextStyle: AppFont.font18W700Priamry.copyWith(color: AppColor.backGroundColor),
          finishButtonText: "let's get start".tr,
          finishButtonStyle: const FinishButtonStyle(
              backgroundColor: AppColor.primary,
              foregroundColor: AppColor.backGroundColor,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(30)))),
          background: [
            ...provider.map((e) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Gap(100),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Image.asset(e.image ?? ""),
                    ],
                  ),
                ],
              );
            })
          ],
          onFinish: () {
            Get.offAll(()=> const GetStartedScreen());
          },
          totalPage: provider.length,
          speed: 1.8,
          pageBodies: [
            ...provider.map((e) {
              return Stack(children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Gap(40),
                      const SizedBox(
                        height: 400,
                      ),
                      Text(e.title!,
                          textAlign: TextAlign.center,
                          style: AppFont.font24w600White),
                      const Gap(10),
                      Text(e.subTitle!,
                          textAlign: TextAlign.center,
                          style: AppFont.font16W600NearlyWhite),
                    ],
                  ),
                ),
              ]);
            })
          ],
        ),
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
      ],
    );
  }
}
