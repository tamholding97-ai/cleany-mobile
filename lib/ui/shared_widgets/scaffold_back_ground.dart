import 'package:Cleany/config/app_font.dart';
import 'package:Cleany/features/contact/presentation/widgets/contact_us_dialog.dart';
import 'package:Cleany/features/home/presentation/managers/home_provider.dart';
import 'package:Cleany/features/notifications/presentation/view/notifications_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';
import '../../core/service/auth_service.dart';

class ScaffoldBackGround extends StatelessWidget {
  final String title;
  final Widget child;
  final bool isRoot;
  final void Function()? onBackTap;

  const ScaffoldBackGround({
    super.key,
    required this.title,
    required this.child,
    this.isRoot = false,
    this.onBackTap,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Positioned(
          //     top: -550,
          //     left: -280,
          //     child: Transform.rotate(
          //       angle: -.4,
          //       child: Container(
          //         height: 800,
          //         width: 800,
          //         decoration: BoxDecoration(
          //           shape: BoxShape.circle,
          //           color: AppColor.primaryWhite2.withAlpha(40),
          //         ),
          //       ),
          //     )),
          SizedBox(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: Padding(
              padding:
                  EdgeInsets.only(top: MediaQuery.of(context).padding.top + 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      spacing: 16,
                      children: [
                        isRoot
                            ? SizedBox(width: 40)
                            : IconButton(
                                icon: Icon(Icons.arrow_back),
                                color: AppColor.white,
                                onPressed: onBackTap ?? () => Get.back(),
                              ),
                        Text(title, style: AppFont.font20W600White.copyWith(color: Colors.black)),
                      ],
                    ),
                  ),
                  Expanded(child: child),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}

class ScaffoldSliversBackGround extends StatelessWidget {
  final List<Widget> slivers;
  final Widget? appBar;
  final Widget? divider;
  final ScrollController? controller;
  final EdgeInsetsGeometry? padding;
  final bool enablePadding;
  final bool hideAppBar;
  final bool showAppBarSwitcher;
  final bool hideSearchBar;
  final Future<void> Function()? onRefresh;

  const ScaffoldSliversBackGround({
    super.key,
    required this.slivers,
    this.appBar,
    this.divider,
    this.padding,
    this.controller,
    this.hideAppBar = false,
    this.enablePadding = false,
    this.showAppBarSwitcher = false,
    this.hideSearchBar = false,
    this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SizedBox(
            height: MediaQuery.of(context).size.height,
            width: MediaQuery.of(context).size.width,
            child: Padding(
              padding: enablePadding == true
                  ? (padding ?? EdgeInsets.zero)
                  : EdgeInsets.zero,
              child: RefreshIndicator(
                onRefresh: onRefresh ?? () async {},
                color: AppColor.backGroundColor,
                child: CustomScrollView(
                  controller: controller,
                  slivers: [
                    if (!hideAppBar) (appBar ?? const GeneralAppBar()),
                    ...slivers,
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}

class GeneralAppBar extends ConsumerStatefulWidget {
  const GeneralAppBar({
    super.key,
  });

  @override
  ConsumerState<GeneralAppBar> createState() => _GeneralAppBarState();
}

class _GeneralAppBarState extends ConsumerState<GeneralAppBar> {
  Future<void> _showRegionSelector() async {
    final regions = await ref.read(fetchRegionsProvider.future);
    if (!mounted || regions.isEmpty) return;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: ListView.separated(
            shrinkWrap: true,
            itemCount: regions.where((r) => (r.name ?? '').trim().isNotEmpty).length + 1,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              if (index == 0) {
                final noRegion = ref.read(selectedRegionProvider) == null;
                return ListTile(
                  leading: Icon(
                    Icons.public_outlined,
                    color: AppColor.backGroundColor,
                  ),
                  title: Text('region_reset_default'.tr),
                  subtitle: Text(
                    'Select Your Region'.tr,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  trailing: noRegion
                      ? Icon(Icons.check, color: AppColor.backGroundColor)
                      : null,
                  onTap: () {
                    ref.read(selectedRegionProvider.notifier).state = null;
                    Navigator.of(sheetContext).pop();
                  },
                );
              }

              final nonEmptyRegions = regions
                  .where((r) => (r.name ?? '').trim().isNotEmpty)
                  .toList();
              final region = nonEmptyRegions[index - 1];
              final regionName = (region.name ?? '').trim();
              return ListTile(
                title: Text(regionName),
                onTap: () {
                  ref.read(selectedRegionProvider.notifier).state =
                      SelectedRegion(id: region.id, name: regionName);
                  Navigator.of(sheetContext).pop();
                },
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userProvider);
    final regionsAsync = ref.watch(fetchRegionsProvider);
    final selectedRegion = ref.watch(selectedRegionProvider);
    final displayName = () {
      final n = user?.name?.trim();
      return (n != null && n.isNotEmpty) ? n : 'Guest'.tr;
    }();

    return SliverAppBar(
      backgroundColor: Colors.transparent,
      leadingWidth: 70,
       centerTitle: false,
      // leading: Padding(
      //   padding: const EdgeInsetsDirectional.only(start: 14),
      //   child: CustomImageCircle(
      //     image: user?.displayImage ?? Assets.base.personal.path,
      //     radius: 24,
      //   ),
      // ),
      title: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Gap(20),
          Text(
            'Welcome @name'.trParams({'name': displayName}),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          const SizedBox(height: 3),
          InkWell(
            onTap: regionsAsync.isLoading ? null : _showRegionSelector,
            borderRadius: BorderRadius.circular(8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(Icons.location_on, size: 16, color: AppColor.backGroundColor),
                const SizedBox(width: 4),
                Text.rich(
                  TextSpan(
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                      height: 1.2,
                    ),
                    children: [
                      TextSpan(
                        text: selectedRegion?.name ?? 'Select Your Region'.tr,
                      ),
                      WidgetSpan(
                        alignment: PlaceholderAlignment.middle,
                        child: Padding(
                          padding:
                              const EdgeInsetsDirectional.only(start: 2),
                          child: Icon(
                            Icons.keyboard_arrow_down,
                            size: 18,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16, left: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                color: const Color(0xFFecf5fd),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => showContactUsDialog(context),
                  child: SizedBox(
                    height: 40,
                    width: 40,
                    child: Icon(
                      Icons.support_agent_outlined,
                      size: 24,
                      color: AppColor.backGroundColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: const Color(0xFFecf5fd),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Get.to(() => const NotificationsScreen()),
                  child: SizedBox(
                    height: 40,
                    width: 40,
                    child: Icon(
                      Icons.notifications,
                      size: 24,
                      color: AppColor.backGroundColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
