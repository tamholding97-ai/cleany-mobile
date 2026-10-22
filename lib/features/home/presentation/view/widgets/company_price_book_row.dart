import 'package:Cleany/config/app_color.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Localized hourly rate + primary action; RTL keeps the CTA on the same screen edge as LTR (trailing).
class CompanyPriceBookRow extends StatelessWidget {
  const CompanyPriceBookRow({
    super.key,
    required this.localizedRate,
    required this.onBook,
    this.mainAxisAlignment = MainAxisAlignment.spaceBetween,
    this.priceStyle,
    this.spacing = 12,
  });

  /// Already localized rate text (no "From" / currency wrapper).
  final String localizedRate;
  final VoidCallback onBook;
  final MainAxisAlignment mainAxisAlignment;
  final TextStyle? priceStyle;

  /// Horizontal gap between the rate line and the book button.
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final rate = localizedRate.trim();
    final priceStr =
        rate.isEmpty ? '—' : 'from_hourly_rate'.trParams({'rate': rate});
    final price = Expanded(
      child: Text(
        priceStr,
        style: priceStyle ??
            TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColor.backGroundColor,
            ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.start,
      ),
    );
    final book = Material(
      color: AppColor.backGroundColor,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onBook,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            'book_now'.tr,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
    final gap = SizedBox(width: spacing);
    return Row(
      mainAxisAlignment: mainAxisAlignment,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: rtl
          ? <Widget>[book, gap, price]
          : <Widget>[price, gap, book],
    );
  }
}
