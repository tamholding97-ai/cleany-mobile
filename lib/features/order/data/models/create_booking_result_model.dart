import 'package:Cleany/helper/locale_helper.dart';

/// Per-cleaner add-on (hourly) when API omits staff fee fields.
const double _kDefaultCleanerAddonPerStaff = 15.0;

/// One row from `data.bookings[]` after multi-service create.
class CreatedBookingLine {
  const CreatedBookingLine({
    this.id,
    this.serviceId,
    this.bookingDate,
    this.startTime,
    this.endTime,
    this.hours,
    this.countStaff,
    this.unitPrice,
    this.discountApplied,
    this.totalPrice,
    this.status,
    this.transactionId,
    this.packageSizes = const [],
    this.apiStaffTotal,
    this.apiStaffRatePerCleaner,
  });

  final int? id;
  final int? serviceId;
  final String? bookingDate;
  final String? startTime;
  final String? endTime;
  final int? hours;
  final int? countStaff;
  final String? unitPrice;
  final int? discountApplied;
  /// API may send [num] or [String] (not trusted for display when packages/hourly math differs).
  final dynamic totalPrice;
  final String? status;
  final String? transactionId;
  final List<Map<String, dynamic>> packageSizes;
  /// One-shot staff add-on from API (`staff_total`, `cleaners_total`, …).
  final double? apiStaffTotal;
  /// Per-cleaner rate from API (`price_staff`, …) × [countStaff].
  final double? apiStaffRatePerCleaner;

  factory CreatedBookingLine.fromJson(Map<String, dynamic> json) {
    final pk = json['package_sizes'];
    List<Map<String, dynamic>> packages = const [];
    if (pk is List) {
      packages = pk
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();
    }
    return CreatedBookingLine(
      id: _asInt(json['id']),
      serviceId: _asInt(json['service_id']),
      bookingDate: json['booking_date']?.toString(),
      startTime: json['start_time']?.toString(),
      endTime: json['end_time']?.toString(),
      hours: _asInt(json['hours']),
      countStaff: _asInt(json['count_staff']),
      unitPrice: json['unit_price']?.toString(),
      discountApplied: _asInt(json['discount_applied']),
      totalPrice: json['total_price'],
      status: json['status']?.toString(),
      transactionId: json['transaction_id']?.toString(),
      packageSizes: packages,
      apiStaffTotal: _firstPositiveMoney(json, const [
        'staff_total',
        'cleaners_total',
        'staff_charge',
        'staff_addon_total',
        'cleaners_fee',
      ]),
      apiStaffRatePerCleaner: _firstPositiveMoney(json, const [
        'price_staff',
        'staff_price',
        'cleaner_rate',
        'cleaner_unit_price',
      ]),
    );
  }

  static int? _asInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    return int.tryParse(v.toString());
  }

  static double _parseMoney(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    final s = v.toString().trim().replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(s) ?? 0;
  }

  static double _asQuantity(dynamic v) {
    if (v == null) return 0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0;
  }

  static double? _firstPositiveMoney(
    Map<String, dynamic> json,
    List<String> keys,
  ) {
    for (final k in keys) {
      final v = json[k];
      if (v == null) continue;
      final p = _parseMoney(v);
      if (p > 0) return p;
    }
    return null;
  }

  /// Package lines: Σ(quantity × unit price). Hourly: hours×unit_price + staff add-on.
  double get lineSubtotalBeforeDiscount {
    if (packageSizes.isNotEmpty) {
      var sum = 0.0;
      for (final m in packageSizes) {
        sum += _asQuantity(m['quantity']) * _parseMoney(m['price']);
      }
      return sum;
    }
    final h = (hours ?? 0).toDouble();
    final u = _parseMoney(unitPrice);
    final hourly = h * u;
    return hourly + _staffAddonAmount();
  }

  double _staffAddonAmount() {
    if (packageSizes.isNotEmpty) return 0;
    if (apiStaffTotal != null && apiStaffTotal! > 0) return apiStaffTotal!;
    final n = countStaff ?? 0;
    if (n <= 0) return 0;
    if (apiStaffRatePerCleaner != null && apiStaffRatePerCleaner! > 0) {
      return apiStaffRatePerCleaner! * n;
    }
    return _kDefaultCleanerAddonPerStaff * n;
  }

  /// Amount to show / pay for this line (subtotal with optional %-discount).
  double get lineTotalComputed {
    final sub = lineSubtotalBeforeDiscount;
    final d = discountApplied;
    if (d == null || d <= 0) return sub;
    if (d <= 100) {
      return sub * (1 - d / 100.0);
    }
    return sub;
  }

  /// Raw API total (may disagree with [lineTotalComputed]).
  double get totalPriceValue {
    final t = totalPrice;
    if (t == null) return 0;
    if (t is num) return t.toDouble();
    final s = t.toString().trim();
    final digits = s.replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(digits) ?? 0;
  }

  String get formattedTotal => lineTotalComputed.toStringAsFixed(2);

  String get shortTimeRange {
    final a = _shortTime(startTime);
    final b = _shortTime(endTime);
    if (a.isEmpty && b.isEmpty) return '';
    if (b.isEmpty) return a;
    return '$a – $b';
  }

  static String _shortTime(String? raw) {
    if (raw == null || raw.trim().isEmpty) return '';
    final t = raw.trim();
    if (t.length >= 8 && t.contains(':')) {
      return t.substring(0, 5);
    }
    return t;
  }
}

class CreateBookingResult {
  const CreateBookingResult({
    this.id,
    this.bookingDate,
    this.startTime,
    this.endTime,
    this.hours,
    this.totalPrice,
    this.totalPriceAr,
    this.status,
    this.statusAr,
    this.transactionId,
    this.bookings = const [],
  });

  final int? id;
  final String? bookingDate;
  final String? startTime;
  final String? endTime;
  final int? hours;
  final String? totalPrice;
  final String? totalPriceAr;
  final String? status;
  final String? statusAr;
  final String? transactionId;
  /// Populated when API returns `data.bookings` (single or multi).
  final List<CreatedBookingLine> bookings;

  bool get hasBookingsList => bookings.isNotEmpty;

  double get bookingsGrandTotal =>
      bookings.fold(0.0, (a, b) => a + b.lineTotalComputed);

  factory CreateBookingResult.fromJson(Map<String, dynamic> json) {
    return CreateBookingResult(
      id: _asInt(json['id']),
      bookingDate: json['booking_date']?.toString(),
      startTime: json['start_time']?.toString(),
      endTime: json['end_time']?.toString(),
      hours: _asInt(json['hours']),
      totalPrice: json['total_price']?.toString(),
      totalPriceAr: json['total_price_ar']?.toString(),
      status: json['status']?.toString(),
      statusAr: json['status_ar']?.toString(),
      transactionId: json['transaction_id']?.toString(),
      bookings: const [],
    );
  }

  static int? _asInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    return int.tryParse(v.toString());
  }

  /// Parses full API envelope `{ success, status, message?, data? }`.
  factory CreateBookingResult.fromApiResponse(Map<String, dynamic> res) {
    final data = res['data'];
    if (data is! Map) {
      throw StateError('Invalid booking response');
    }
    final m = Map<String, dynamic>.from(data);
    final bookingsRaw = m['bookings'];
    if (bookingsRaw is List && bookingsRaw.isNotEmpty) {
      final list = <CreatedBookingLine>[];
      for (final item in bookingsRaw) {
        if (item is Map) {
          list.add(
            CreatedBookingLine.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
      if (list.isEmpty) {
        return CreateBookingResult.fromJson(m);
      }
      final trx = m['transaction_id']?.toString();
      final sum = list.fold(0.0, (double a, CreatedBookingLine b) {
        return a + b.lineTotalComputed;
      });
      final first = list.first;
      return CreateBookingResult(
        id: first.id,
        bookingDate: first.bookingDate,
        startTime: first.startTime,
        endTime: first.endTime,
        hours: first.hours,
        totalPrice: sum.toStringAsFixed(2),
        totalPriceAr: null,
        status: first.status,
        statusAr: null,
        transactionId: trx ?? first.transactionId,
        bookings: list,
      );
    }
    return CreateBookingResult.fromJson(m);
  }

  String get localizedStatus {
    if (LocaleHelper.isArabic()) {
      return statusAr ?? status ?? '';
    }
    return status ?? statusAr ?? '';
  }

  String get localizedTotalPrice {
    if (LocaleHelper.isArabic()) {
      return totalPriceAr ?? totalPrice ?? '';
    }
    return totalPrice ?? totalPriceAr ?? '';
  }
}
