import 'package:Cleany/core/service/notification_service.dart';
import 'package:Cleany/features/home/presentation/view/category_search_screen.dart';
import 'package:Cleany/features/home/presentation/view/widgets/featured_banner_widget.dart';
import 'package:Cleany/ui/shared_widgets/scaffold_back_ground.dart';
import 'package:flutter/cupertino.dart';
import 'package:Cleany/config/app_font.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import 'package:reactive_forms/reactive_forms.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen(this.profileNotCompleted, {super.key});

  final bool profileNotCompleted;

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final FormControl formControl = FormControl();

  @override
  void initState() {
    super.initState();
    NotificationService().init();
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldSliversBackGround(
      
      slivers: [
        SliverGap(20),
        SliverToBoxAdapter(
          child: InkWell(
            onTap: () => Get.to(() => const CategorySearchScreen()),
            child: Container(
              height: 50,
              width: MediaQuery.of(context).size.width,
              margin: EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Color(0xFFf8fafc),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Color(0xFF2676c7).withValues(alpha: 0.1)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    Icon(
                      CupertinoIcons.search,
                      color: Colors.grey,
                    ),
                    Gap(12),
                    Text(
                      "Search".tr,
                      style: AppFont.font16W600NearlyWhite.copyWith(color: Colors.grey),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverGap(20),
        SliverToBoxAdapter(
          child: FeaturedBannerWidget()),
        const SliverGap(150),
      ],
    );
  }
}
