import 'package:Cleany/features/notifications/data/models/notification_models.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class NotificationListTile extends StatelessWidget {
  const NotificationListTile({
    super.key,
    required this.item,
    required this.onTap,
  });

  final AppNotification item;
  final VoidCallback onTap;

  String? _subtitle() {
    final b = item.body?.trim();
    if (b != null && b.isNotEmpty) return b;
    if (item.type != null && item.type!.isNotEmpty) return item.type;
    return null;
  }

  String? _timeLabel() {
    final d = item.createdAt;
    if (d == null) return null;
    return DateFormat('MMM d, y • HH:mm').format(d.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final subtitle = _subtitle();
    final time = _timeLabel();
    return Material(
      color: item.read ? Colors.white : const Color(0xFFEEF4FF),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: item.read
                      ? const Color(0xFFF3F4F6)
                      : const Color(0xFFDBEAFE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  item.read
                      ? Icons.notifications_none
                      : Icons.notifications_active,
                  size: 22,
                  color: item.read
                      ? const Color(0xFF6B7280)
                      : const Color(0xFF2563EB),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title?.trim().isNotEmpty == true
                          ? item.title!.trim()
                          : 'Notification',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight:
                            item.read ? FontWeight.w500 : FontWeight.w700,
                        color: const Color(0xFF1F2937),
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.35,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                    if (time != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        time,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (!item.read)
                Container(
                  width: 8,
                  height: 8,
                  margin: const EdgeInsets.only(top: 6),
                  decoration: const BoxDecoration(
                    color: Color(0xFF2563EB),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
