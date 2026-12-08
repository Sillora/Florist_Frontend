class CartItemModel {
  final String id, productId, variantId, name, variantName;
  final String? icon, imageUrl;
  final int unitPrice, qty, lineTotal;
  CartItemModel({required this.id, required this.productId, required this.variantId,
    required this.name, required this.variantName, this.icon, this.imageUrl,
    required this.unitPrice, required this.qty, required this.lineTotal});
  factory CartItemModel.fromJson(Map<String, dynamic> j) => CartItemModel(
      id: j['id'].toString(), productId: j['product_id'].toString(),
      variantId: j['variant_id'].toString(), name: j['name'] ?? '',
      variantName: j['variant_name'] ?? '', icon: j['icon'], imageUrl: j['image_url'],
      unitPrice: j['unit_price'] ?? 0, qty: j['qty'] ?? 0, lineTotal: j['line_total'] ?? 0);
}

class CartModel {
  final String? id, storeName;
  final List<CartItemModel> items;
  final int subtotal, shipping, total, count;
  CartModel({this.id, this.storeName, this.items = const [], this.subtotal = 0,
    this.shipping = 0, this.total = 0, this.count = 0});
  bool get isEmpty => items.isEmpty;
  factory CartModel.fromJson(Map<String, dynamic> j) => CartModel(
      id: j['id']?.toString(), storeName: j['store']?['name'],
      items: (j['items'] as List? ?? [])
          .map((e) => CartItemModel.fromJson(Map<String, dynamic>.from(e))).toList(),
      subtotal: j['subtotal'] ?? 0, shipping: j['shipping'] ?? 0,
      total: j['total'] ?? 0, count: j['count'] ?? 0);
}