import 'package:intl/intl.dart';

import '../../data/models/wallet_transaction_model.dart';

class WalletTransactionMonthGroup {
  const WalletTransactionMonthGroup({
    required this.header,
    required this.items,
  });

  final String header;
  final List<WalletTransactionModel> items;
}

List<WalletTransactionMonthGroup> groupWalletTransactionsByMonth(
  List<WalletTransactionModel> list,
) {
  final sorted = [...list]
    ..sort((a, b) {
      final da = a.parsedCreatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final db = b.parsedCreatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return db.compareTo(da);
    });
  if (sorted.isEmpty) return [];
  final out = <WalletTransactionMonthGroup>[];
  String? lastHeader;
  List<WalletTransactionModel>? bucket;
  for (final t in sorted) {
    final d = t.parsedCreatedAt ?? DateTime.now();
    final header = DateFormat('MMMM yyyy').format(d).toUpperCase();
    if (header != lastHeader) {
      lastHeader = header;
      bucket = [];
      out.add(WalletTransactionMonthGroup(header: header, items: bucket));
    }
    bucket!.add(t);
  }
  return out;
}
