import 'package:Cleany/core/guest_mode_guard.dart';
import 'package:Cleany/features/favourites/presentation/providers/favourites_provider.dart';
import 'package:Cleany/features/favourites/presentation/view/widgets/favourite_company_tile.dart';
import 'package:Cleany/helper/riverpod.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_skeletons.dart';
import 'package:Cleany/ui/shared_widgets/sign_in_required_placeholder.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class FavouritesScreen extends ConsumerWidget {
  const FavouritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (GuestModeGuard.requiresSignIn) {
      return Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1F2937)),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            'Favourites'.tr,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: SignInRequiredPlaceholder(
            title: 'Sign in for favourites'.tr,
            message:
                'Log in to save companies and see your favourites here.'.tr,
            icon: Icons.favorite_outline,
          ),
        ),
      );
    }

    final async = ref.watch(fetchFavouritesProvider);
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF1F2937)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Favourites'.tr,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF1F2937),
          ),
        ),
        centerTitle: true,
      ),
      body: async.customWhen(
        ref: ref,
        refreshable: fetchFavouritesProvider.future,
        loading: () => ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          itemCount: 6,
          separatorBuilder: (_, __) => const Gap(12),
          itemBuilder: (_, __) => const ShimmerDoctorCard(),
        ),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.favorite_border,
                        size: 64, color: Colors.grey.shade400),
                    const Gap(16),
                    Text(
                      'No favourites yet',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade700,
                      ),
                    ),
                    const Gap(8),
                    Text(
                      'Save companies you love from their page.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: () => ref.refresh(fetchFavouritesProvider.future),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              itemCount: list.length,
              separatorBuilder: (_, __) => const Gap(12),
              itemBuilder: (context, i) => FavouriteCompanyTile(company: list[i]),
            ),
          );
        },
      ),
    );
  }
}
