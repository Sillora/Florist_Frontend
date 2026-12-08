import 'package:flutter/foundation.dart';
import '../data/models/wallet.dart';
import '../data/services/wallet_service.dart';

class WalletProvider extends ChangeNotifier {
  final _s = WalletService();
  WalletModel wallet = WalletModel();
  int get balance => wallet.balance;
  List<WalletTxModel> get txs => wallet.transactions;
  Future<void> fetch() async { try { wallet = await _s.fetch(); } catch (_) {} notifyListeners(); }
  Future<void> topup(int a) async { await _s.topup(a); await fetch(); }
  Future<void> withdraw(int a) async { await _s.withdraw(a); await fetch(); }
}