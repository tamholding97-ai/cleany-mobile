import 'dart:async';
import 'dart:convert';

import 'package:Cleany/config/app_color.dart';
import 'package:Cleany/ui/shared_widgets/shimmer_skeletons.dart';
import 'package:Cleany/config/app_font.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Default snippets searched in page title + body when [onPaymentSuccess] is set.
const List<String> kDefaultPaymentPageSuccessPhrases = [
  'تم الدفع',
  'تم الدفع بنجاح',
  'بنجاح',
  'نجاح',
  'عملية ناجحة',
  'تمت العملية',
  'تمت العملية بنجاح',
  'شكرا لك',
  'شكراً لك',
  'Payment successful',
  'payment successful',
  'Paid successfully',
  'paid successfully',
  'successfully paid',
  'Your payment was successful',
  'payment complete',
  'Payment Complete',
  'Thank you for your payment',
  'succeeded',
  'Transaction successful',
  'transaction successful',
  'Approved',
  'approved',
  'Paid',
  'تم شحن',
  'شحن المحفظة',
];

/// Merged with [kDefaultPaymentPageSuccessPhrases] for booking checkout WebView.
const List<String> kCheckoutBookingPaymentExtraPhrases = [
  'تم الحجز',
  'تم تأكيد الحجز',
  'Order confirmed',
  'Payment received',
];

/// Loads a payment URL. When [onPaymentSuccess] is set, success is detected from:
/// - [shouldTreatUrlAsSuccess] on each navigation URL, and
/// - optional DOM scan for [pageSuccessPhrases] after each page load (catches Arabic
///   “تم الدفع بنجاح” when the URL does not change).
class PaymentWebViewScreen extends StatefulWidget {
  const PaymentWebViewScreen({
    super.key,
    required this.paymentUrl,
    required this.amount,
    this.shouldTreatUrlAsSuccess,
    this.onPaymentSuccess,
    this.pageSuccessPhrases,
    this.scanDomForSuccess = true,
  });

  final String paymentUrl;
  final double amount;

  /// When this returns true for a loaded URL, [onPaymentSuccess] runs once.
  final bool Function(String url)? shouldTreatUrlAsSuccess;
  final VoidCallback? onPaymentSuccess;

  /// Substrings to find in `document.title` + `body.innerText` (Arabic + English).
  final List<String>? pageSuccessPhrases;

  /// When true and [onPaymentSuccess] is non-null, run DOM scan after load.
  final bool scanDomForSuccess;

  @override
  State<PaymentWebViewScreen> createState() => _PaymentWebViewScreenState();
}

class _PaymentWebViewScreenState extends State<PaymentWebViewScreen> {
  late final WebViewController _controller;
  var _loading = true;
  var _successHandled = false;
  Timer? _domScanDebounce;
  Timer? _domScanBackup;

  @override
  void dispose() {
    _domScanDebounce?.cancel();
    _domScanBackup?.cancel();
    super.dispose();
  }

  void _firePaymentSuccess() {
    if (_successHandled) return;
    _successHandled = true;
    _domScanDebounce?.cancel();
    _domScanBackup?.cancel();
    final cb = widget.onPaymentSuccess;
    if (cb == null) return;
    // Avoid navigating inside WebView sync callbacks; clear full stack to home.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future.microtask(cb);
    });
  }

  void _tryCompleteOnUrl(String url) {
    if (_successHandled) return;
    final fn = widget.shouldTreatUrlAsSuccess;
    if (fn != null && fn(url)) {
      _firePaymentSuccess();
    }
  }

  void _scheduleDomScan() {
    if (!widget.scanDomForSuccess || widget.onPaymentSuccess == null) return;
    if (_successHandled) return;
    _domScanDebounce?.cancel();
    _domScanDebounce = Timer(const Duration(milliseconds: 600), () {
      if (!mounted || _successHandled) return;
      _runDomSuccessScan();
    });
    _domScanBackup?.cancel();
    _domScanBackup = Timer(const Duration(milliseconds: 2000), () {
      if (!mounted || _successHandled) return;
      _runDomSuccessScan();
    });
  }

  Future<void> _runDomSuccessScan() async {
    if (!mounted || _successHandled) return;
    final phrases = widget.pageSuccessPhrases ?? kDefaultPaymentPageSuccessPhrases;
    if (phrases.isEmpty) return;

    try {
      final jsonList = jsonEncode(phrases);
      final script = '''
(function() {
  try {
    var phrases = $jsonList;
    var raw = (document.title || '') + '\\n' +
      ((document.body && document.body.innerText) ? document.body.innerText : '');
    for (var i = 0; i < phrases.length; i++) {
      var p = phrases[i];
      if (p && raw.indexOf(p) !== -1) return '1';
    }
    return '0';
  } catch (e) { return '0'; }
})()
''';
      final result = await _controller.runJavaScriptReturningResult(script);
      final ok = result == true ||
          result == 1 ||
          result == '1' ||
          (result is String && result.replaceAll('"', '') == '1');
      if (ok && mounted) {
        _firePaymentSuccess();
      }
    } catch (_) {
      // Ignore JS errors (e.g. page not ready).
    }
  }

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: _tryCompleteOnUrl,
          onPageFinished: (String url) {
            if (mounted) setState(() => _loading = false);
            _tryCompleteOnUrl(url);
            _scheduleDomScan();
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.paymentUrl));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Color(0xFF161d31)),
          onPressed: () => Get.back(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment',
              style: AppFont.font18W700Black.copyWith(
                color: const Color(0xFF161d31),
              ),
            ),
            Text(
              '\$${widget.amount.toStringAsFixed(2)}',
              style: AppFont.font12W600Grey2.copyWith(
                fontSize: 13,
                color: AppColor.backGroundColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      body: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading)
            ColoredBox(
              color: AppColor.white.withValues(alpha: 0.85),
              child: const Center(
                child: ShimmerBanner(
                  width: 280,
                  height: 160,
                  borderRadius: 16,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
