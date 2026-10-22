import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/features/order/presentation/view/widgets/order_tracking_status_helpers.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// In Progress → Completed, driven by API [status].
class ActiveOrderTwoStepProgress extends StatelessWidget {
  const ActiveOrderTwoStepProgress({super.key, required this.status});

  final String? status;

  @override
  Widget build(BuildContext context) {
    final cancelled = orderStatusIsCancelled(status);
    final completed = orderStatusIsCompleted(status);
    final liveService = orderStatusIsInProgressService(status);
    final firstColumnActive = !cancelled && (liveService || completed);

    return Row(
      children: [
        _dotColumn(
          label: 'IN PROGRESS'.tr,
          filledPast: completed,
          current: liveService,
          activeColor: firstColumnActive,
        ),
        Expanded(
          child: Container(
            height: 2,
            margin: const EdgeInsets.only(bottom: 18),
            color: !cancelled && completed
                ? AppColor.backGroundColor
                : Colors.grey.shade300,
          ),
        ),
        _dotColumn(
          label: 'COMPLETED'.tr,
          filledPast: completed,
          current: completed,
          activeColor: !cancelled && completed,
        ),
      ],
    );
  }

  Widget _dotColumn({
    required String label,
    required bool filledPast,
    required bool current,
    required bool activeColor,
  }) {
    final Color dotFill;
    if (!activeColor) {
      dotFill = Colors.grey.shade300;
    } else if (filledPast) {
      dotFill = AppColor.backGroundColor;
    } else if (current) {
      dotFill = Colors.white;
    } else {
      dotFill = Colors.grey.shade300;
    }

    final labelColor = !activeColor
        ? Colors.grey.shade600
        : (filledPast || current)
            ? AppColor.backGroundColor
            : Colors.grey.shade600;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: dotFill,
            border: current && activeColor
                ? Border.all(color: AppColor.backGroundColor, width: 2)
                : null,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 72,
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: labelColor,
              letterSpacing: 0.2,
              height: 1.1,
            ),
          ),
        ),
      ],
    );
  }
}
