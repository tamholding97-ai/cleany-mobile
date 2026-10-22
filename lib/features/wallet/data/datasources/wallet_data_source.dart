import 'package:Cleany/config/api_path.dart';
import 'package:Cleany/core/service/webservice/dio_helper.dart';
import 'package:Cleany/features/wallet/data/models/payment_session_model.dart';
import 'package:Cleany/features/wallet/data/models/wallet_transaction_model.dart';

abstract class WalletDataSource {
  Future<PaymentSessionResult> createPaymentLink(double amount);

  /// GET [ApiPath.transaction] — returns ledger rows (see [WalletTransactionModel]).
  Future<List<WalletTransactionModel>> getTransactions({
    Map<String, dynamic>? queryParameters,
  });
}

class WalletDataSourceImpl implements WalletDataSource {
  WalletDataSourceImpl({required this.apiService});

  final ApiService apiService;

  @override
  Future<PaymentSessionResult> createPaymentLink(double amount) async {
    final res = await apiService.post<Map<String, dynamic>>(
      url: ApiPath.createLinkPayment,
      requestBody: {'amount': amount},
      returnDataOnly: false,
    );
    return PaymentSessionResult.fromApiResponse(
      Map<String, dynamic>.from(res),
    );
  }

  @override
  Future<List<WalletTransactionModel>> getTransactions({
    Map<String, dynamic>? queryParameters,
  }) async {
    final dynamic res = await apiService.get<dynamic>(
      url: ApiPath.transaction,
      queryParameters: queryParameters,
      returnDataOnly: false,
    );
    return _parseTransactionList(res);
  }
}

List<WalletTransactionModel> _parseTransactionList(dynamic res) {
  if (res is List) {
    return res
        .map((e) => WalletTransactionModel.fromJson(
              Map<String, dynamic>.from(e as Map),
            ))
        .toList();
  }
  if (res is Map) {
    final raw = Map<String, dynamic>.from(res);
    final data = raw['data'];
    if (data is List) {
      return data
          .map((e) => WalletTransactionModel.fromJson(
                Map<String, dynamic>.from(e as Map),
              ))
          .toList();
    }
  }
  return [];
}
