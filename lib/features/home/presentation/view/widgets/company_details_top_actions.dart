import 'package:Cleany/core/guest_mode_guard.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_loader.dart';
import 'package:Cleany/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';

class CompanyDetailsTopActions extends StatelessWidget {
  const CompanyDetailsTopActions({
    super.key,
    required this.isFavourite,
    required this.favouriteBusy,
    required this.onFavouriteTap,
    required this.shareText,
    required this.shareSubject,
  });

  final bool isFavourite;
  final bool favouriteBusy;
  final VoidCallback onFavouriteTap;
  final String shareText;
  final String shareSubject;

  Future<void> _share(BuildContext context) async {
    if (GuestModeGuard.blockIfNeedsSignIn(
      context,
      message: 'Please log in to share.'.tr,
    )) {
      return;
    }
    try {
      await SharePlus.instance.share(
        ShareParams(
          text: shareText,
          subject: shareSubject,
        ),
      );
    } catch (_) {
      if (context.mounted) {
        UIHelper.showSnackBar('Could not open share sheet.'.tr, context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 8,
      right: 16,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: Colors.white.withOpacity(0.9),
            shape: const CircleBorder(),
            child: InkWell(
              onTap: favouriteBusy ? null : onFavouriteTap,
              customBorder: const CircleBorder(),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: favouriteBusy
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: ShimmerLoader(
                          width: 22,
                          height: 22,
                          borderRadius: 11,
                        ),
                      )
                    : Icon(
                        isFavourite ? Icons.favorite : Icons.favorite_border,
                        size: 22,
                        color: isFavourite
                            ? const Color(0xFFE11D48)
                            : const Color(0xFF1F2937),
                      ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: Colors.white.withOpacity(0.9),
            shape: const CircleBorder(),
            child: InkWell(
              onTap: () => _share(context),
              customBorder: const CircleBorder(),
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Icon(Icons.share_outlined,
                    size: 22, color: Color(0xFF1F2937)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
