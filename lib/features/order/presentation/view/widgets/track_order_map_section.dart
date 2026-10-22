import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:Cleany/features/order/presentation/view/widgets/track_order_google_map.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

/// Map + optional summary card overlay (hidden when [expanded] is true).
class TrackOrderMapSection extends StatelessWidget {
  const TrackOrderMapSection({
    super.key,
    required this.order,
    required this.onMapTap,
    required this.expanded,
  });

  final Order order;
  final VoidCallback onMapTap;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final id = order.id;
    final subtitle = id != null
        ? 'order_ref_ord'.trParams({'id': '$id'})
        : 'track_map_subtitle'.tr;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: TrackOrderGoogleMap(
              order: order,
              onMapTap: onMapTap,
              mapHeightIsExpanded: expanded,
            ),
          ),
        ),
        if (!expanded)
          Positioned(
            left: 16,
            right: 16,
            bottom: 30,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF4FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.local_laundry_service_outlined,
                      color: AppColor.backGroundColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _serviceTitle(order, context),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const Gap(2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  static String _serviceTitle(Order order, BuildContext context) {
    final t = localizedText(
      order.serviceName,
      order.serviceNameAr,
      context,
    ).trim();
    return t.isEmpty ? 'Service'.tr : t;
  }
}
