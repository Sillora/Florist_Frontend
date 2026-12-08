import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../models/wallet.dart';

class WalletService {
  final _api = ApiClient.instance;
  Future<WalletModel> fetch() async =>
      WalletModel.fromJson(Map<String, dynamic>.from((await _api.get(Api.wallet))['data']));
  Future<void> topup(int amount) => _api.post(Api.topup, data: {'amount': amount});
  Future<void> withdraw(int amount) => _api.post(Api.withdraw, data: {'amount': amount});
}