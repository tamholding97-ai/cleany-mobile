import 'package:Cleany/helper/locale_helper.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Single row from `GET transaction` (wallet ledger).
class WalletTransactionModel {
  const WalletTransactionModel({
    this.id,
    this.transactionId,
    this.orderId,
    required this.amount,
    this.amountAr,
    required this.type,
    this.typeAr,
    this.paymentMethod,
    this.paymentMethodAr,
    this.status,
    this.statusAr,
    this.notes,
    this.notesAr,
    this.serviceId,
    this.serviceName,
    this.serviceNameAr,
    this.createdAt,
    this.updatedAt,
  });

  final int? id;
  final String? transactionId;
  final int? orderId;
  final String amount;
  final String? amountAr;
  final String type;
  final String? typeAr;
  final String? paymentMethod;
  final String? paymentMethodAr;
  final String? status;
  final String? statusAr;
  final String? notes;
  final String? notesAr;
  final int? serviceId;
  final String? serviceName;
  final String? serviceNameAr;
  final String? createdAt;
  final String? updatedAt;

  factory WalletTransactionModel.fromJson(Map<String, dynamic> json) {
    return WalletTransactionModel(
      id: json['id'] as int?,
      transactionId: json['transaction_id']?.toString(),
      orderId: json['order_id'] as int?,
      amount: json['amount']?.toString() ?? '0',
      amountAr: json['amount_ar']?.toString(),
      type: json['type']?.toString() ?? '',
      typeAr: json['type_ar']?.toString(),
      paymentMethod: json['payment_method']?.toString(),
      paymentMethodAr: json['payment_method_ar']?.toString(),
      status: json['status']?.toString(),
      statusAr: json['status_ar']?.toString(),
      notes: json['notes']?.toString(),
      notesAr: json['notes_ar']?.toString(),
      serviceId: json['service_id'] as int?,
      serviceName: json['service_name']?.toString(),
      serviceNameAr: json['service_name_ar']?.toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  String get typeLower => type.toLowerCase().trim();

  /// Deposit & refund increase balance (show green +).
  bool get isCredit =>
      typeLower == 'deposit' || typeLower == 'refund';

  DateTime? get parsedCreatedAt {
    final s = createdAt;
    if (s == null || s.isEmpty) return null;
    try {
      return DateTime.parse(s.replaceFirst(' ', 'T'));
    } catch (_) {
      return null;
    }
  }

  String get displayTitle {
    final name = serviceName?.trim();
    if (name != null && name.isNotEmpty) return name;
    return _capitalize(type.isEmpty ? 'transaction' : type);
  }

  /// Prefer in UI: uses [Translations] for service names and transaction types.
  String get displayTitleLocalized {
    final name = serviceName?.trim();
    if (name != null && name.isNotEmpty) {
      final t = name.tr;
      return t;
    }
    final ty = type.isEmpty ? 'transaction' : type.toLowerCase();
    switch (ty) {
      case 'deposit':
        return 'Deposit'.tr;
      case 'refund':
        return 'Refund'.tr;
      case 'withdrawal':
        return 'withdrawal'.tr;
      default:
        return _capitalize(type.isEmpty ? 'transaction' : type).tr;
    }
  }

  String get subtitleLine1 {
    final d = parsedCreatedAt;
    if (d == null) return status ?? '';
    return DateFormat('MMM d • hh:mm a').format(d);
  }

  /// Locale-aware date/time (Arabic month names when locale is `ar`).
  String get subtitleLine1Localized {
    final d = parsedCreatedAt;
    if (d == null) return _localizedStatusLabel(status);
    final loc = Get.locale?.languageCode == 'ar' ? 'ar' : 'en';
    return DateFormat('MMM d • hh:mm a', loc).format(d);
  }

  static String _localizedStatusLabel(String? raw) {
    if (raw == null || raw.isEmpty) return '';
    final s = raw.toLowerCase();
    switch (s) {
      case 'success':
      case 'completed':
        return 'wallet_tx_status_success'.tr;
      case 'pending':
        return 'wallet_tx_status_pending'.tr;
      case 'failed':
        return 'wallet_tx_status_failed'.tr;
      case 'processing':
        return 'wallet_tx_status_processing'.tr;
      case 'cancelled':
      case 'canceled':
        return 'wallet_tx_status_cancelled'.tr;
      default:
        final t = raw.tr;
        return t == raw ? raw : t;
    }
  }

  /// For transaction list status chip (localized, falls back to title case).
  String get statusDisplayLocalized {
    final s = status?.trim();
    if (s == null || s.isEmpty) return '—';
    return _localizedStatusLabel(s);
  }

  String formattedSignedAmount() {
    final v = double.tryParse(amount) ?? 0;
    final abs = '\$${v.abs().toStringAsFixed(2)}';
    if (isCredit) return '+ $abs';
    return '- $abs';
  }

  static String _capitalize(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  String get localizedAmount {
    if (LocaleHelper.isArabic()) {
      return amountAr ?? amount;
    }
    return amount;
  }

  String get localizedType {
    if (LocaleHelper.isArabic()) {
      return typeAr ?? type;
    }
    return type;
  }

  String get localizedPaymentMethod {
    if (LocaleHelper.isArabic()) {
      return paymentMethodAr ?? paymentMethod ?? '';
    }
    return paymentMethod ?? paymentMethodAr ?? '';
  }

  String get localizedStatus {
    if (LocaleHelper.isArabic()) {
      return statusAr ?? status ?? '';
    }
    return status ?? statusAr ?? '';
  }

  String get localizedNotes {
    if (LocaleHelper.isArabic()) {
      return notesAr ?? notes ?? '';
    }
    return notes ?? notesAr ?? '';
  }

  String get localizedServiceName {
    if (LocaleHelper.isArabic()) {
      return serviceNameAr ?? serviceName ?? '';
    }
    return serviceName ?? serviceNameAr ?? '';
  }
}

extension WalletTransactionListFilter on List<WalletTransactionModel> {
  /// 0 ALL, 1 PAYMENTS (non-credit), 2 DEPOSITS, 3 REFUNDS.
  List<WalletTransactionModel> forTabIndex(int tabIndex) {
    switch (tabIndex) {
      case 1:
        return where((t) => !t.isCredit).toList();
      case 2:
        return where((t) => t.typeLower == 'deposit').toList();
      case 3:
        return where((t) => t.typeLower == 'refund').toList();
      default:
        return List<WalletTransactionModel>.from(this);
    }
  }
}
