import 'dart:async';

import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/features/order/presentation/view/widgets/order_tracking_status_helpers.dart';
import 'package:Cleany/features/order/presentation/view/widgets/past_order_meta_formatters.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Dark panel: scheduled end clock until `in_progress`, then **remaining service duration**
/// (from [Order.hours] and `start_time` → `end_time`), not wall-clock end as a single number.
class ActiveOrderEtaPanel extends StatefulWidget {
  const ActiveOrderEtaPanel({super.key, required this.order});

  final Order order;

  @override
  State<ActiveOrderEtaPanel> createState() => _ActiveOrderEtaPanelState();
}

class _ActiveOrderEtaPanelState extends State<ActiveOrderEtaPanel> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant ActiveOrderEtaPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.order.status != widget.order.status) {
      _syncTimer();
    } else if (oldWidget.order.endTime != widget.order.endTime ||
        oldWidget.order.startTime != widget.order.startTime ||
        oldWidget.order.bookingDate != widget.order.bookingDate ||
        oldWidget.order.hours != widget.order.hours) {
      if (mounted) setState(() {});
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool _shouldRunLiveCountdown(Order o) {
    return orderStatusIsInProgressService(o.status) &&
        !orderStatusIsCancelled(o.status) &&
        !orderStatusIsCompleted(o.status);
  }

  void _syncTimer() {
    _timer?.cancel();
    _timer = null;
    if (!_shouldRunLiveCountdown(widget.order)) {
      if (mounted) setState(() {});
      return;
    }
    _tick();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _tick() {
    if (!mounted) return;
    if (!_shouldRunLiveCountdown(widget.order)) {
      _timer?.cancel();
      _timer = null;
    }
    setState(() {});
  }

  /// [clock] e.g. `09:00:00` on [bookingDate] local calendar day.
  static DateTime? _parseClockOnDate(DateTime? d, String? clock) {
    if (d == null) return null;
    final c = clock?.trim();
    if (c == null || c.isEmpty) return null;
    final parts = c.split(':');
    if (parts.isEmpty) return null;
    final h = int.tryParse(parts[0].trim()) ?? 0;
    final m = parts.length > 1 ? int.tryParse(parts[1].trim()) ?? 0 : 0;
    final s = parts.length > 2 ? int.tryParse(parts[2].trim()) ?? 0 : 0;
    return DateTime(d.year, d.month, d.day, h, m, s);
  }

  static DateTime? _parseBookingStart(Order o) =>
      _parseClockOnDate(o.bookingDate, o.startTime);

  static DateTime? _parseBookingEnd(Order o) =>
      _parseClockOnDate(o.bookingDate, o.endTime);

  /// Booked service length: prefers [Order.hours], else `end - start` on booking day.
  static Duration _bookedServiceDuration(Order o) {
    final h = o.hours;
    if (h != null && h > 0) {
      return Duration(hours: h);
    }
    final startAt = _parseBookingStart(o);
    final endAt = _parseBookingEnd(o);
    if (startAt != null && endAt != null) {
      final diff = endAt.difference(startAt);
      if (diff > Duration.zero) return diff;
    }
    return const Duration(hours: 1);
  }

  /// Time left in the service window while `in_progress` (capped by booked duration).
  static Duration _remainingServiceDuration(Order o) {
    final now = DateTime.now();
    final startAt = _parseBookingStart(o);
    final endAt = _parseBookingEnd(o);
    final booked = _bookedServiceDuration(o);

    if (endAt == null) return Duration.zero;

    if (startAt != null && now.isBefore(startAt)) {
      return booked;
    }

    var remaining = endAt.difference(now);
    if (remaining.isNegative) return Duration.zero;
    if (remaining > booked) remaining = booked;
    return remaining;
  }

  static String _formatHms(Duration d) {
    if (d.isNegative) return '00:00:00';
    final h = d.inHours;
    final m = d.inMinutes.remainder(60);
    final s = d.inSeconds.remainder(60);
    final hh = h.toString().padLeft(2, '0');
    final mm = m.toString().padLeft(2, '0');
    final ss = s.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  /// Booked duration for pending etc. (e.g. `01:00:00` when [Order.hours] == 1).
  static String _formatScheduledDuration(Order o) {
    return _formatHms(_bookedServiceDuration(o));
  }

  String _countdownDisplay() {
    if (orderStatusIsCancelled(widget.order.status)) {
      return '--:--:--';
    }
    if (orderStatusIsCompleted(widget.order.status)) {
      return '00:00:00';
    }
    if (!orderStatusIsInProgressService(widget.order.status)) {
      return _formatScheduledDuration(widget.order);
    }
    return _formatHms(_remainingServiceDuration(widget.order));
  }

  @override
  Widget build(BuildContext context) {
    final end = (widget.order.endTime ?? '').trim();
    final start = (widget.order.startTime ?? '').trim();
    final dateLine = formatPastOrderMetaDate(widget.order);
    final sub = _subtitle(dateLine, start, end);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2B47),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            orderStatusIsCancelled(widget.order.status)
                ? 'ORDER CANCELLED'
                : orderStatusIsCompleted(widget.order.status)
                    ? 'COMPLETED'
                    : orderStatusIsInProgressService(widget.order.status)
                        ? 'TIME REMAINING'
                        : 'BOOKED DURATION',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Colors.blue.shade200,
              letterSpacing: 0.5,
            ),
          ),
          const Gap(6),
          Text(
            _countdownDisplay(),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 2,
            ),
          ),
          const Gap(6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.access_time, size: 14, color: Colors.grey.shade400),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  sub,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static String _subtitle(String dateLine, String start, String end) {
    if (dateLine != '-' && end.isNotEmpty) {
      return '$dateLine - ends $end';
    }
    if (dateLine != '-') {
      return dateLine;
    }
    if (start.isNotEmpty && end.isNotEmpty) {
      return '$start - $end';
    }
    if (end.isNotEmpty) return 'End $end';
    if (start.isNotEmpty) return 'Start $start';
    return 'Schedule details unavailable';
  }
}
