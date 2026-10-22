import 'package:Cleany/config/app_color.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

class TrackOrderTimelineRow extends StatelessWidget {
  const TrackOrderTimelineRow({
    super.key,
    required this.layoutRtl,
    required this.isCompleted,
    required this.isCurrent,
    required this.title,
    required this.subtitle,
    required this.trailing,
    required this.trailingColor,
  });

  /// App-wide RTL (read outside forced-LTR timeline layout).
  final bool layoutRtl;
  final bool isCompleted;
  final bool isCurrent;
  final String title;
  final String subtitle;
  final String trailing;
  final Color trailingColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isCompleted
                ? AppColor.backGroundColor
                : isCurrent
                    ? Colors.white
                    : Colors.grey.shade300,
            border: isCurrent
                ? Border.all(color: AppColor.backGroundColor, width: 2)
                : null,
          ),
          child: isCompleted
              ? const Icon(Icons.check, size: 14, color: Colors.white)
              : isCurrent
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AppColor.backGroundColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: layoutRtl
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Text(
                title,
                textAlign: layoutRtl ? TextAlign.right : TextAlign.left,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                ),
              ),
              const Gap(2),
              Text(
                subtitle,
                textAlign: layoutRtl ? TextAlign.right : TextAlign.left,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class TrackOrderTimelineConnector extends StatelessWidget {
  const TrackOrderTimelineConnector({super.key, required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 11, top: 4, bottom: 4),
      child: Container(
        width: 2,
        height: 24,
        color: isActive ? AppColor.backGroundColor : Colors.grey.shade300,
      ),
    );
  }
}
