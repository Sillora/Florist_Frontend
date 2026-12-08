class WalletTxModel {
  final String id, direction, kind, description;
  final int amount, balanceAfter;
  final DateTime createdAt;
  WalletTxModel({required this.id, required this.direction, required this.kind,
    required this.description, required this.amount, required this.balanceAfter,
    required this.createdAt});
  factory WalletTxModel.fromJson(Map<String, dynamic> j) => WalletTxModel(
      id: j['id'].toString(), direction: j['direction'] ?? 'in', kind: j['kind'] ?? '',
      description: j['description'] ?? '', amount: j['amount'] ?? 0,
      balanceAfter: j['balance_after'] ?? 0,
      createdAt: DateTime.tryParse(j['created_at'] ?? '') ?? DateTime.now());
}

class WalletModel {
  final int balance;
  final List<WalletTxModel> transactions;
  WalletModel({this.balance = 0, this.transactions = const []});
  factory WalletModel.fromJson(Map<String, dynamic> j) => WalletModel(
      balance: j['balance'] ?? 0,
      transactions: (j['transactions'] as List? ?? [])
          .map((e) => WalletTxModel.fromJson(Map<String, dynamic>.from(e))).toList());
}