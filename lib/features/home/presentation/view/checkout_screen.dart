import 'package:Cleany/config/api_path.dart';
import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/core/service/webservice/dio_helper.dart';
import 'package:dio/dio.dart';
import 'package:Cleany/features/home/presentation/view/models/checkout_booking_draft.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:Cleany/features/home/presentation/view/widgets/checkout_payment_methods_widget.dart';
import 'package:Cleany/features/order/data/models/checkout_payment_result_model.dart';
import 'package:Cleany/features/order/data/models/create_booking_result_model.dart';
import 'package:Cleany/features/order/domain/repo/order_repo.dart';
import 'package:Cleany/features/order/domain/use_case/create_checkout_payment_use_case.dart';
import 'package:Cleany/features/root/view/root_view.dart';
import 'package:Cleany/features/wallet/view/payment_web_view_screen.dart';
import 'package:Cleany/main.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_loader.dart';
import 'package:Cleany/ui/ui.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

/// Payment UI: [_CheckoutScreenState._onCheckoutPay] → [CreateCheckoutPaymentUseCase] → [_applyCheckoutPaymentResult] (no separate Cubit).
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({
    super.key,
    this.orderSummary,
    this.bookingDraft,
    this.confirmedBooking,
  });

  final Map<String, dynamic>? orderSummary;
  /// Service / slot context (after booking, used for summary copy).
  final CheckoutBookingDraft? bookingDraft;
  /// Present after `POST /booking` succeeds — screen is payment-only.
  final CreateBookingResult? confirmedBooking;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  int _selectedPaymentIndex = 0;
  bool _checkoutPaymentLoading = false;

  late final TextEditingController _couponController;
  bool _couponLoading = false;
  String? _couponError;
  /// Discount percent from `POST coupon/check` (e.g. 10 → 10%).
  double? _couponPercent;

  @override
  void initState() {
    super.initState();
    _couponController = TextEditingController();
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  static const Color _successSnackColor = Color(0xFF059669);
  static const Color _errorSnackColor = Color(0xFFB91C1C);

  /// Wallet / API errors (e.g. insufficient balance). User stays on checkout — use [ScaffoldMessenger].
  void _showCheckoutPaymentError(String message) {
    final text = message.trim().isEmpty
        ? 'Payment could not be completed.'.tr
        : message.trim();
    if (!mounted) return;
    try {
      UIHelper.showSnackBar(
        text,
        context,
        backgroundColor: _errorSnackColor,
        textColor: Colors.white,
      );
    } catch (_) {
      Fluttertoast.showToast(
        msg: text,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: _errorSnackColor,
        textColor: Colors.white,
        fontSize: 15,
      );
    }
  }

  /// After [Get.offAll] to [RootView], [Get.showSnackbar] / global GetSnackBar often
  /// does not show. Prefer [UIHelper.showSnackBar] with a [BuildContext] that has
  /// [ScaffoldMessenger]; fallback to [Fluttertoast] (same as [RootView] exit hint).
  void _navigateHomeAndShowSuccessMessage(String message) {
    Get.offAll(() => const RootView());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        final ctx = Get.context ?? Get.overlayContext;
        final messenger = ctx != null ? ScaffoldMessenger.maybeOf(ctx) : null;
        if (messenger != null && ctx != null) {
          try {
            UIHelper.showSnackBar(
              message,
              ctx,
              backgroundColor: _successSnackColor,
              textColor: Colors.white,
            );
          } catch (_) {
            Fluttertoast.showToast(
              msg: message,
              toastLength: Toast.LENGTH_LONG,
              gravity: ToastGravity.BOTTOM,
              backgroundColor: _successSnackColor,
              textColor: Colors.white,
              fontSize: 15,
            );
          }
        } else {
          Fluttertoast.showToast(
            msg: message,
            toastLength: Toast.LENGTH_LONG,
            gravity: ToastGravity.BOTTOM,
            backgroundColor: _successSnackColor,
            textColor: Colors.white,
            fontSize: 15,
          );
        }
      });
    });
  }

  /// API `payment_method` values.
  static String _paymentMethodForIndex(int i) {
    switch (i) {
      case 0:
        return 'payment';
      case 1:
        return 'wallet';
      case 2:
        return 'cash_on_hand';
      default:
        return 'payment';
    }
  }

  /// Detects gateway / wallet return URLs (card & wallet often use same hosts).
  static bool _urlLooksLikePaymentSuccess(String url) {
    final u = url.toLowerCase();
    if (u.isEmpty) return false;
    if (u.contains('نجاح') ||
        u.contains('%d9%86%d8%ac%d8%a7%d8%ad')) {
      return true;
    }
    if (u.contains('success') ||
        u.contains('payment_success') ||
        u.contains('status=success') ||
        u.contains('status%3dsuccess') ||
        u.contains('status=succeeded') ||
        u.contains('payment_status=paid') ||
        u.contains('payment_status=succeeded') ||
        u.contains('result=success') ||
        u.contains('respstatus=approved') ||
        u.contains('resp_status=approved')) {
      return true;
    }
    if (u.contains('/complete') ||
        u.contains('/completed') ||
        u.contains('thank_you') ||
        u.contains('thank-you')) {
      return true;
    }
    final looksPaid = u.contains('paid') && !u.contains('unpaid');
    if (looksPaid ||
        u.contains('status=paid') ||
        u.contains('payment=success')) {
      return true;
    }
    if (u.contains('callback') &&
        (u.contains('success') || u.contains('ok') || looksPaid)) {
      return true;
    }
    if (u.contains('return') &&
        (u.contains('success') || u.contains('status=1') || looksPaid)) {
      return true;
    }
    if (u.contains('wallet') &&
        (u.contains('success') || u.contains('complete') || looksPaid)) {
      return true;
    }
    return false;
  }

  double _basePayAmount(CheckoutBookingDraft draft, CreateBookingResult confirmed) {
    if (confirmed.hasBookingsList) {
      final sum = confirmed.bookingsGrandTotal;
      if (sum > 0) return sum;
    }
    final raw = confirmed.totalPrice;
    if (raw != null && raw.trim().isNotEmpty) {
      final digits = raw.replaceAll(RegExp(r'[^\d.]'), '');
      final v = double.tryParse(digits);
      if (v != null && v > 0) return v;
    }
    return draft.estimatedTotal;
  }

  double _effectivePayAmount(CheckoutBookingDraft draft, CreateBookingResult confirmed) {
    final base = _basePayAmount(draft, confirmed);
    final pct = _couponPercent;
    if (pct == null || pct <= 0) return base;
    return base * (1 - pct.clamp(0, 100) / 100.0);
  }

  double _effectivePayAmountEstimateOnly(CheckoutBookingDraft draft) {
    final pct = _couponPercent;
    if (pct == null || pct <= 0) return draft.estimatedTotal;
    return draft.estimatedTotal * (1 - pct.clamp(0, 100) / 100.0);
  }

  double _displayPayAmount(CheckoutBookingDraft? draft, CreateBookingResult? confirmed) {
    if (draft == null) return 140;
    if (confirmed != null) return _effectivePayAmount(draft, confirmed);
    return _effectivePayAmountEstimateOnly(draft);
  }

  double? _baseBeforeCoupon(CheckoutBookingDraft? draft, CreateBookingResult? confirmed) {
    if (draft == null) return null;
    if (confirmed != null) return _basePayAmount(draft, confirmed);
    return draft.estimatedTotal;
  }

  static double? _parseDiscountPercentFromCouponResponse(Map<String, dynamic> res) {
    dynamic pick(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      final s = v.toString().trim().replaceAll(RegExp(r'[^\d.]'), '');
      return double.tryParse(s);
    }

    final data = res['data'];
    if (data is num) return data.toDouble();
    if (data is String) return pick(data);
    if (data is Map) {
      final m = Map<String, dynamic>.from(data);
      for (final k in [
        'discount',
        'percentage',
        'percent',
        'value',
        'rate',
        'discount_percentage',
      ]) {
        final n = pick(m[k]);
        if (n != null && n > 0) return n;
      }
    }
    for (final k in ['discount', 'percentage', 'percent']) {
      final n = pick(res[k]);
      if (n != null && n > 0) return n;
    }
    return null;
  }

  Future<void> _applyCoupon(CheckoutBookingDraft? draft) async {
    if (draft == null) return;
    final code = _couponController.text.trim();
    if (code.isEmpty) {
      setState(() => _couponError = 'Enter a coupon code'.tr);
      return;
    }
    setState(() {
      _couponLoading = true;
      _couponError = null;
    });
    try {
      final res = await getIt<ApiService>().post<Map<String, dynamic>>(
        url: ApiPath.couponCheck,
        requestBody: {'code': code},
        returnDataOnly: false,
      );
      final map = Map<String, dynamic>.from(res);
      if (map['success'] != true) {
        final msg = map['message']?.toString() ?? 'Invalid coupon'.tr;
        if (!mounted) return;
        setState(() {
          _couponLoading = false;
          _couponPercent = null;
          _couponError = msg;
        });
        return;
      }
      final pct = _parseDiscountPercentFromCouponResponse(map);
      if (pct == null || pct <= 0) {
        if (!mounted) return;
        setState(() {
          _couponLoading = false;
          _couponPercent = null;
          _couponError = 'Invalid coupon response'.tr;
        });
        return;
      }
      if (!mounted) return;
      setState(() {
        _couponLoading = false;
        _couponPercent = pct;
        _couponError = null;
      });
    } on DioException catch (e) {
      String msg = 'Coupon could not be applied.'.tr;
      final data = e.response?.data;
      if (data is Map && data['message'] != null) {
        msg = data['message'].toString();
      } else if (e.message != null && e.message!.trim().isNotEmpty) {
        msg = e.message!.trim();
      }
      if (!mounted) return;
      setState(() {
        _couponLoading = false;
        _couponPercent = null;
        _couponError = msg;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _couponLoading = false;
        _couponPercent = null;
        _couponError = e.toString();
      });
    }
  }

  Widget _couponSection(CheckoutBookingDraft? draft) {
    if (draft == null) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Coupon'.tr,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade600,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: _couponController,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) {
                    if (_couponError != null) {
                      setState(() => _couponError = null);
                    }
                  },
                  decoration: InputDecoration(
                    hintText: 'Enter coupon code'.tr,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey.shade300),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 44,
                child: ElevatedButton(
                  onPressed: _couponLoading
                      ? null
                      : () => _applyCoupon(draft),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColor.backGroundColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _couponLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text('Apply'.tr),
                ),
              ),
            ],
          ),
          if (_couponError != null) ...[
            const SizedBox(height: 8),
            Text(
              _couponError!,
              style: TextStyle(
                fontSize: 12,
                color: Colors.red.shade700,
              ),
            ),
          ],
          if (_couponPercent != null && _couponPercent! > 0) ...[
            const SizedBox(height: 8),
            Text(
              '@pct% off applied'.trParams({
                'pct': _couponPercent!.toStringAsFixed(
                  _couponPercent! % 1 == 0 ? 0 : 1,
                ),
              }),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF10B981),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _amountToPayRow(String label, String original, String discounted) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              original,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade500,
                decoration: TextDecoration.lineThrough,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              discounted,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColor.backGroundColor,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _onCheckoutPay(
    CheckoutBookingDraft? draft,
    CreateBookingResult? confirmed,
  ) async {
    final d = draft;
    final c = confirmed;
    if (d == null || c == null) {
      Get.snackbar(
        'Checkout',
        'Complete a booking first to pay.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }
    final bookingId = c.id;
    if (bookingId == null) {
      Get.snackbar(
        'Checkout',
        'Missing booking id. Cannot process payment.',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    setState(() => _checkoutPaymentLoading = true);
    final res = await getIt<CreateCheckoutPaymentUseCase>().call(
      CreateCheckoutPaymentParams(
        bookingId: bookingId,
        paymentMethod: _paymentMethodForIndex(_selectedPaymentIndex),
      ),
    );
    if (!mounted) return;
    setState(() => _checkoutPaymentLoading = false);

    res.fold(
      (f) => _showCheckoutPaymentError(f.message),
      (pay) => _applyCheckoutPaymentResult(pay, d, c),
    );
  }

  void _applyCheckoutPaymentResult(
    CheckoutPaymentResult pay,
    CheckoutBookingDraft draft,
    CreateBookingResult confirmed,
  ) {
    final amount = _effectivePayAmount(draft, confirmed);
    if (pay.hasPaymentUrl) {
      Get.to(
        () => PaymentWebViewScreen(
          paymentUrl: pay.paymentUrl!.trim(),
          amount: amount,
          shouldTreatUrlAsSuccess: _urlLooksLikePaymentSuccess,
          pageSuccessPhrases: [
            ...kDefaultPaymentPageSuccessPhrases,
            ...kCheckoutBookingPaymentExtraPhrases,
          ],
          onPaymentSuccess: () {
            final msg = pay.message?.trim();
            final text = (msg != null && msg.isNotEmpty)
                ? msg
                : 'Payment completed. Your booking is confirmed.'.tr;
            _navigateHomeAndShowSuccessMessage(text);
          },
        ),
      );
      return;
    }

    final cashMsg = pay.message?.trim();
    final cashBody = (cashMsg != null && cashMsg.isNotEmpty)
        ? cashMsg
        : 'Your service booking has been confirmed successfully.'.tr;

    _navigateHomeAndShowSuccessMessage(cashBody);
  }

  @override
  Widget build(BuildContext context) {
    final draft = widget.bookingDraft;
    final confirmed = widget.confirmedBooking;
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: Icon(Icons.arrow_back_ios_new,
              size: 20, color: AppColor.backGroundColor),
        ),
        title: Text(
          'Checkout'.tr,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                 
                  _sectionLabel('SELECT PAYMENT METHOD'.tr),
                  const SizedBox(height: 10),
                  CheckoutPaymentMethodsWidget(
                    selectedIndex: _selectedPaymentIndex,
                    onSelect: (i) => setState(() => _selectedPaymentIndex = i),
                  ),
                  const SizedBox(height: 20),
                   if (draft != null && confirmed != null) ...[
                    confirmed.hasBookingsList
                        ? _multiBookingsSuccessCard(draft, confirmed)
                        : _bookingConfirmedCard(draft, confirmed),
                    const SizedBox(height: 16),
                  ] else if (draft != null) ...[
                    _legacyBookingContextCard(draft),
                    const SizedBox(height: 16),
                  ] else ...[
                    _legacyAddressCard(),
                    const SizedBox(height: 12),
                    _legacyDateTimeCard(),
                  ],
                  const SizedBox(height: 20),
                  _sectionLabel('SERVICE SUMMARY'.tr),
                  const SizedBox(height: 10),
                  _serviceSummary(draft, confirmed),
                  const SizedBox(height: 16),
                  _couponSection(draft),
                  const SizedBox(height: 16),
                  _paymentBreakdown(draft, confirmed),
                  const SizedBox(height: 16),
                  _termsDisclaimer(),
                ],
              ),
            ),
          ),
          _bottomBar(draft, confirmed),
        ],
      ),
    );
  }

  Widget _bookingConfirmedCard(
    CheckoutBookingDraft draft,
    CreateBookingResult r,
  ) {
    final d = draft.selection.bookingDate;
    final dateStr = DateFormat('EEEE, MMM d, yyyy').format(d);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green.shade700, size: 22),
              const SizedBox(width: 8),
              Text(
                'Booking confirmed'.tr,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.green.shade900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(dateStr, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(
            'Window: @slot'.trParams({'slot': draft.selection.slotLabel}),
            style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
          ),
          if (r.endTime != null)
            Text(
              'Ends: @time'.trParams({'time': '${r.endTime}'}),
              style: TextStyle(fontSize: 13, color: Colors.grey.shade800),
            ),
          if (r.transactionId != null)
            Text(
              'Ref: @id'.trParams({'id': '${r.transactionId}'}),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
        ],
      ),
    );
  }

  static String _formatApiBookingDate(String? ymd) {
    if (ymd == null || ymd.trim().isEmpty) return '';
    try {
      final d = DateTime.parse(ymd.trim());
      return DateFormat('EEEE, MMM d, yyyy').format(d);
    } catch (_) {
      return ymd.trim();
    }
  }

  String _bookingLineTitle(CheckoutBookingDraft draft, CreatedBookingLine b) {
    if (draft.serviceId == b.serviceId) {
      final t = localizedText(
        draft.serviceName,
        draft.serviceNameAr,
        context,
      ).trim();
      if (t.isNotEmpty) return t;
    }
    final sid = b.serviceId;
    return 'Service #@id'.trParams({'id': '${sid ?? '—'}'});
  }

  String _bookingLineSubtitle(CreatedBookingLine b) {
    final date = _formatApiBookingDate(b.bookingDate);
    final tr = b.shortTimeRange;
    if (date.isEmpty) return tr;
    if (tr.isEmpty) return date;
    return '$date · $tr';
  }

  Widget _bookingApiLineTile(CheckoutBookingDraft draft, CreatedBookingLine b) {
    final sub = _bookingLineSubtitle(b);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  _bookingLineTitle(draft, b),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1F2937),
                  ),
                ),
              ),
              Text(
                '\$${b.formattedTotal}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          if (sub.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              sub,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            ),
          ],
          if (b.id != null) ...[
            const SizedBox(height: 4),
            Text(
              'Booking #@id'.trParams({'id': '${b.id}'}),
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
            ),
          ],
          if (b.hours != null && b.hours! > 0) ...[
            const SizedBox(height: 4),
            Text(
              '@h h'.trParams({'h': '${b.hours}'}),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
          if (b.countStaff != null && b.countStaff! > 0) ...[
            const SizedBox(height: 2),
            Text(
              'Cleaners: @n'.trParams({'n': '${b.countStaff}'}),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
          if (b.discountApplied != null && b.discountApplied! > 0) ...[
            const SizedBox(height: 4),
            Text(
              'Discount applied: @pct%'.trParams({'pct': '${b.discountApplied}'}),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppColor.backGroundColor.withValues(alpha: 0.8),
              ),
            ),
          ],
          if (b.packageSizes.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              'Packages: @n'.trParams({'n': '${b.packageSizes.length}'}),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ],
      ),
    );
  }

  Widget _multiBookingsSuccessCard(
    CheckoutBookingDraft draft,
    CreateBookingResult r,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.backGroundColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.backGroundColor.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: AppColor.backGroundColor.withValues(alpha: 0.9), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Bookings created'.tr,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColor.backGroundColor.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
          if (r.transactionId != null) ...[
            const SizedBox(height: 8),
            Text(
              'Transaction: @id'.trParams({'id': r.transactionId!.trim()}),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
          ],
          if (r.bookings.length > 1) ...[
            const SizedBox(height: 4),
            Text(
              '@count services in this checkout'.trParams({
                'count': '${r.bookings.length}',
              }),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
          ],
          const SizedBox(height: 12),
          for (int i = 0; i < r.bookings.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _bookingApiLineTile(draft, r.bookings[i]),
          ],
        ],
      ),
    );
  }

  Widget _legacyBookingContextCard(CheckoutBookingDraft draft) {
    final d = draft.selection.bookingDate;
    final dateStr = DateFormat('EEEE, MMM d, yyyy').format(d);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(dateStr, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
          const SizedBox(height: 4),
          Text(
            'Window: @slot'.trParams({'slot': draft.selection.slotLabel}),
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: Colors.grey.shade600,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _legacyAddressCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.location_on_outlined,
                  size: 18, color: AppColor.backGroundColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'PICKUP & DELIVERY ADDRESS'.tr,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade600,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Silver Towers, Business Bay, Dubai.'.tr,
            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _legacyDateTimeCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        'Pickup window: 08:00 AM - 10:00 AM'.tr,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    );
  }

  Widget _serviceSummary(
    CheckoutBookingDraft? draft,
    CreateBookingResult? confirmed,
  ) {
    if (draft != null) {
      if (confirmed != null && confirmed.hasBookingsList) {
        final rows = <(IconData, String, String, String)>[];
        for (final b in confirmed.bookings) {
          final title = _bookingLineTitle(draft, b);
          final sub = _bookingLineSubtitle(b);
          var detail = sub;
          if (b.packageSizes.isNotEmpty) {
            final pk =
                ' · @n packages'.trParams({'n': '${b.packageSizes.length}'});
            detail = sub.isEmpty ? pk.trim() : '$sub$pk';
          }
          rows.add((
            Icons.event_available_outlined,
            title,
            detail,
            '\$${b.formattedTotal}',
          ));
        }
        return _summaryCard(rows);
      }

      final name = () {
        final t = localizedText(
          draft.serviceName,
          draft.serviceNameAr,
          context,
        ).trim();
        return t.isEmpty ? 'Service'.tr : t;
      }();
      final priceLabel = confirmed?.totalPrice != null
          ? '\$${confirmed!.totalPrice}'
          : '\$${draft.estimatedTotal.toStringAsFixed(2)}';
      final line = confirmed?.transactionId != null
          ? 'bag_line_ref'.trParams({
              'count': '${draft.bagQuantity}',
              'ref': '${confirmed!.transactionId}',
            })
          : 'bag_line_est'.trParams({
              'count': '${draft.bagQuantity}',
              'price': '\$${draft.estimatedTotal.toStringAsFixed(2)}',
            });
      return _summaryCard([
        (
          Icons.local_laundry_service_outlined,
          name,
          line,
          priceLabel,
        ),
      ]);
    }
    return _summaryCard([
      (Icons.local_laundry_service_outlined, 'Wash & Fold (Bag)',
          '2x 5kg Standard Bags', 'AED 80.00'),
      (Icons.checkroom_outlined, 'Shirts (Ironing)', '5x Items', 'AED 25.00'),
    ]);
  }

  Widget _summaryCard(List<(IconData, String, String, String)> items) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            _summaryRow(items[i].$1, items[i].$2, items[i].$3, items[i].$4),
            if (i < items.length - 1)
              Divider(height: 24, color: Colors.grey.shade200),
          ],
        ],
      ),
    );
  }

  Widget _summaryRow(
      IconData icon, String title, String subtitle, String price) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: const Color(0xFFf5fafe),
            borderRadius: BorderRadius.circular(10),
          ),
          padding: const EdgeInsets.all(10),
          child: Icon(icon, size: 22, color: Colors.grey.shade600),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
        Text(
          price,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
          ),
        ),
      ],
    );
  }

  Widget _paymentBreakdown(
    CheckoutBookingDraft? draft,
    CreateBookingResult? confirmed,
  ) {
    if (draft != null) {
      final est = '\$${draft.estimatedTotal.toStringAsFixed(2)}';
      if (confirmed != null && confirmed.hasBookingsList) {
        final baseNum = _basePayAmount(draft, confirmed);
        final grand = '\$${baseNum.toStringAsFixed(2)}';
        final hasCoupon = _couponPercent != null && _couponPercent! > 0;
        final pct = _couponPercent ?? 0;
        final discountAmt = baseNum * pct / 100.0;
        final after = _effectivePayAmount(draft, confirmed);
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              for (final b in confirmed.bookings) ...[
                _breakdownRow(
                  'Service @id'.trParams({'id': '${b.serviceId ?? '—'}'}),
                  '\$${b.formattedTotal}',
                  isTotal: false,
                ),
                const SizedBox(height: 8),
              ],
              Divider(height: 1, color: Colors.grey.shade200),
              const SizedBox(height: 12),
              if (hasCoupon) ...[
                _breakdownRow(
                  'Coupon (@pct% off)'
                      .trParams({'pct': pct.toStringAsFixed(pct % 1 == 0 ? 0 : 1)}),
                  '-\$${discountAmt.toStringAsFixed(2)}',
                  isDiscount: true,
                ),
                const SizedBox(height: 10),
                _amountToPayRow(
                  'Amount to pay'.tr,
                  grand,
                  '\$${after.toStringAsFixed(2)}',
                ),
              ] else
                _breakdownRow('Amount to pay'.tr, grand, isTotal: true),
            ],
          ),
        );
      }

      final baseNum = confirmed != null
          ? _basePayAmount(draft, confirmed)
          : draft.estimatedTotal;
      final total = '\$${baseNum.toStringAsFixed(2)}';
      final hasCoupon = _couponPercent != null && _couponPercent! > 0;
      final pct = _couponPercent ?? 0;
      final discountAmt = baseNum * pct / 100.0;
      final after = confirmed != null
          ? _effectivePayAmount(draft, confirmed)
          : _effectivePayAmountEstimateOnly(draft);
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            if (confirmed != null) ...[
              _breakdownRow('Booking total'.tr, total, isTotal: false),
            ] else ...[
              _breakdownRow('Estimated service'.tr, est, isTotal: false),
            ],
            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.grey.shade200),
            const SizedBox(height: 12),
            if (hasCoupon) ...[
              _breakdownRow(
                'Coupon (@pct% off)'
                    .trParams({'pct': pct.toStringAsFixed(pct % 1 == 0 ? 0 : 1)}),
                '-\$${discountAmt.toStringAsFixed(2)}',
                isDiscount: true,
              ),
              const SizedBox(height: 10),
              _amountToPayRow(
                'Amount to pay'.tr,
                total,
                '\$${after.toStringAsFixed(2)}',
              ),
            ] else
              _breakdownRow('Amount to pay'.tr, total, isTotal: true),
          ],
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _breakdownRow('Subtotal', 'AED 150.00', isTotal: false),
          const SizedBox(height: 10),
          _breakdownRow('Service Fee', 'AED 5.00', isTotal: false),
          const SizedBox(height: 10),
          _breakdownRow('Discount (FIRST30)', '-AED 15.00', isDiscount: true),
          const SizedBox(height: 12),
          Divider(height: 1, color: Colors.grey.shade200),
          const SizedBox(height: 12),
          _breakdownRow('Total Payable', 'AED 140.00', isTotal: true),
        ],
      ),
    );
  }

  Widget _breakdownRow(String label, String value,
      {bool isTotal = false, bool isDiscount = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 15 : 14,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
            color: isDiscount ? const Color(0xFF10B981) : const Color(0xFF1F2937),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: FontWeight.w700,
            color: isDiscount
                ? const Color(0xFF10B981)
                : isTotal
                    ? AppColor.backGroundColor
                    : const Color(0xFF1F2937),
          ),
        ),
      ],
    );
  }

  Widget _termsDisclaimer() {
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontSize: 12,
          color: Colors.grey.shade600,
          height: 1.4,
        ),
        children: const [
          TextSpan(text: 'By confirming, you agree to our '),
          TextSpan(
            text: 'Terms of Service',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2676C7),
            ),
          ),
          TextSpan(text: ' and '),
          TextSpan(
            text: 'Privacy Policy',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2676C7),
            ),
          ),
          TextSpan(text: '.'),
        ],
      ),
    );
  }

  Widget _bottomBar(CheckoutBookingDraft? draft, CreateBookingResult? confirmed) {
    final hasAppBooking = draft != null && confirmed != null;
    final baseB = _baseBeforeCoupon(draft, confirmed);
    final pay = _displayPayAmount(draft, confirmed);
    final hasCoupon = baseB != null &&
        _couponPercent != null &&
        _couponPercent! > 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AMOUNT TO PAY',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    if (hasCoupon) ...[
                      Text(
                        '\$${baseB.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey.shade500,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '\$${pay.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColor.backGroundColor,
                        ),
                      ),
                    ] else
                      Text(
                        draft != null || confirmed != null
                            ? '\$${pay.toStringAsFixed(2)}'
                            : 'AED 140.00',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1F2937),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _checkoutPaymentLoading
                    ? null
                    : () => _onCheckoutPay(draft, confirmed),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColor.backGroundColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                  disabledBackgroundColor: Colors.grey.shade400,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_checkoutPaymentLoading)
                      const Padding(
                        padding: EdgeInsets.only(right: 10),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: AccentButtonShimmerLoader(size: 20),
                        ),
                      ),
                    Text(
                      hasAppBooking ? 'Pay now' : 'Add Card Details',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (!_checkoutPaymentLoading) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward, size: 20),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
