import 'package:Cleany/features/order/data/models/get_order_model.dart';
import 'package:Cleany/features/order/presentation/view/widgets/past_order_meta_formatters.dart';
import 'package:Cleany/helper/localized_text.dart';
import 'package:flutter/widgets.dart';

/// Plain-text receipt from [Order] for share / copy until a PDF API exists.
String buildPastOrderReceiptPlainText(Order o, BuildContext context) {
  final lines = <String>['Cleany - order summary', ''];
  if (o.id != null) lines.add('Order ID: ORD-${o.id}');
  final date = formatPastOrderMetaDate(o);
  if (date != '-') lines.add('Date: $date');
  final time = pastOrderTimeRange(o);
  if (time.isNotEmpty) lines.add('Time: $time');
  final svc = localizedText(o.serviceName, o.serviceNameAr, context).trim();
  if (svc.isNotEmpty) {
    lines.add('Service: $svc');
  }
  if (o.hours != null && o.hours! > 0) lines.add('Hours: ${o.hours}');
  final unit = localizedText(o.unitPrice, o.unitPriceAr, context).trim();
  if (unit.isNotEmpty) {
    lines.add('Unit price: $unit');
  }
  final total = localizedText(o.totalPrice, o.totalPriceAr, context).trim();
  if (total.isNotEmpty) {
    lines.add('Total: $total');
  }
  final pay = localizedText(o.paymentStatus, o.paymentStatusAr, context).trim();
  if (pay.isNotEmpty) {
    lines.add('Payment: $pay');
  }
  final st = localizedText(o.status, o.statusAr, context).trim();
  if (st.isNotEmpty) {
    lines.add('Status: $st');
  }
  return lines.join('\n');
}
