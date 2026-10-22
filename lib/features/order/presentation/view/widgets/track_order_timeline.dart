import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:Cleany/features/order/presentation/view/widgets/order_tracking_status_helpers.dart';
import 'package:Cleany/features/order/presentation/view/widgets/track_order_timeline_row.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:get/get.dart';

class TrackOrderTimeline extends StatelessWidget {
  const TrackOrderTimeline({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final layoutRtl = Directionality.of(context) == TextDirection.rtl;
    final phase = trackScreenTimelinePhase(order.status);
    final service = localizedText(
      order.serviceName,
      order.serviceNameAr,
      context,
    ).trim();
    final suffix = service.isNotEmpty ? ' ($service)' : '';

    final subtitles = <String>[
      for (var i = 0; i < 4; i++)
        'timeline_sub_$i'.trParams({'suffix': suffix}),
      'timeline_sub_4'.tr,
    ];
    final titles = List<String>.generate(5, (i) => 'timeline_step_$i'.tr);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Column(
            // Default is [center]: narrow connectors were centered in the screen
            // instead of staying under the 24px step circles.
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < 5; i++) ...[
                TrackOrderTimelineRow(
                  layoutRtl: layoutRtl,
                  isCompleted: _rowCompleted(i, phase),
                  isCurrent: _rowCurrent(i, phase),
                  title: titles[i],
                  subtitle: subtitles[i],
                  trailing: _trailing(i, phase),
                  trailingColor: _trailingColor(i, phase),
                ),
                if (i < 4)
                  TrackOrderTimelineConnector(
                      isActive: _connectorAfter(i, phase)),
              ],
            ],
          ),
        ),
        if (orderStatusIsCancelled(order.status)) ...[
          const Gap(12),
          Text(
            'order_cancelled_banner'.tr,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.red.shade700,
            ),
          ),
        ],
      ],
    );
  }

  static bool _rowCompleted(int i, int phase) {
    if (phase == 5) return true;
    if (phase == -1) return false;
    return i < phase;
  }

  static bool _rowCurrent(int i, int phase) {
    if (phase == 5 || phase == -1) return false;
    return i == phase;
  }

  static bool _connectorAfter(int i, int phase) {
    if (phase == 5) return true;
    if (phase == -1) return false;
    return i < phase;
  }

  static String _trailing(int i, int phase) {
    if (phase == -1) return 'timeline_trailing_dash'.tr;
    if (phase == 5) return 'timeline_trailing_done'.tr;
    if (i < phase) return 'timeline_trailing_done'.tr;
    if (i == phase) return 'timeline_trailing_in_progress'.tr;
    return 'timeline_trailing_pending'.tr;
  }

  static Color _trailingColor(int i, int phase) {
    if (phase == -1) return Colors.grey.shade600;
    if (i == phase && phase != 5) return const Color(0xFF2676C7);
    return Colors.grey.shade600;
  }
}
