import '../../core/utils/status_mapper.dart';

class OrderItemModel {
  final String id, productName, variantName;
  final String? productId, imageUrl, icon;
  final int unitPrice, qty, lineTotal;
  OrderItemModel({required this.id, required this.productName, required this.variantName,
    this.productId, this.imageUrl, this.icon, required this.unitPrice, required this.qty,
    required this.lineTotal});
  factory OrderItemModel.fromJson(Map<String, dynamic> j) => OrderItemModel(
      id: j['id'].toString(), productName: j['product_name'] ?? '',
      variantName: j['variant_name'] ?? '', productId: j['product_id']?.toString(),
      imageUrl: j['product']?['image_url'], icon: j['product']?['icon'],
      unitPrice: j['unit_price'] ?? 0, qty: j['qty'] ?? 0, lineTotal: j['line_total'] ?? 0);
}

class PartyModel {
  final String id, name, phone;
  final String? address, plate, vehicle;
  PartyModel({required this.id, required this.name, required this.phone, this.address,
    this.plate, this.vehicle});
  factory PartyModel.fromJson(Map<String, dynamic> j) => PartyModel(
      id: j['id'].toString(), name: j['name'] ?? '', phone: j['phone'] ?? '',
      address: j['address'],
      plate: j['courierProfile']?['plate_number'] ?? j['courier_profile']?['plate_number'],
      vehicle: j['courierProfile']?['vehicle'] ?? j['courier_profile']?['vehicle']);
}

class IssueModel {
  final String type; final String? note; final DateTime? resolvedAt;
  IssueModel({required this.type, this.note, this.resolvedAt});
  factory IssueModel.fromJson(Map<String, dynamic> j) => IssueModel(
      type: j['type'] ?? '', note: j['note'],
      resolvedAt: j['resolved_at'] != null ? DateTime.tryParse(j['resolved_at']) : null);
}

class OrderModel {
  final String id, orderNo, status, recipientName, recipientPhone, recipientAddress;
  final String? courierId, addressNote, cardMessage, handoverCode, receiverName;
  final String? podPhotoPath, podNote, cancelReason;
  final DateTime? scheduleSlot;
  final int subtotal, shippingFee, courierBonus, total, pointsAwarded;
  final String paymentMethod, paymentStatus;
  final double? distanceKm;
  final DateTime createdAt;
  final DateTime? confirmedAt, arrangedAt, pickedAt, deliveredAt, cancelledAt;
  final List<OrderItemModel> items;
  final PartyModel? client, store, courier;
  final IssueModel? issue;
  final int? ratingStars;

  OrderModel({required this.id, required this.orderNo, required this.status,
    required this.recipientName, required this.recipientPhone, required this.recipientAddress,
    this.courierId, this.addressNote, this.cardMessage, this.handoverCode, this.receiverName,
    this.podPhotoPath, this.podNote, this.cancelReason, this.scheduleSlot,
    required this.subtotal, required this.shippingFee, required this.courierBonus,
    required this.total, this.pointsAwarded = 0, required this.paymentMethod,
    required this.paymentStatus, this.distanceKm, required this.createdAt,
    this.confirmedAt, this.arrangedAt, this.pickedAt, this.deliveredAt, this.cancelledAt,
    this.items = const [], this.client, this.store, this.courier, this.issue, this.ratingStars});

  UiStatus get courierUi => courierStatus(status);
  UiStatus get clientUi => clientStatus(status);
  String get productName => items.isNotEmpty ? items.first.productName : 'Pesanan Bunga';
  String? get productImage => items.isNotEmpty ? items.first.imageUrl : null;
  int get earn => shippingFee + courierBonus;
  int get itemCount => items.fold(0, (s, i) => s + i.qty);
  String get code => handoverCode ??
      'FL-${orderNo.length >= 4 ? orderNo.substring(orderNo.length - 4) : orderNo}';
  String get payLabel => paymentMethod == 'WALLET' ? 'Florist Pay'
      : paymentMethod == 'QRIS' ? 'QRIS' : paymentMethod == 'COD' ? 'COD' : 'Transfer Bank';

  static DateTime? _d(dynamic v) => v == null ? null : DateTime.tryParse(v.toString());

  factory OrderModel.fromJson(Map<String, dynamic> j) => OrderModel(
      id: j['id'].toString(), orderNo: j['order_no'] ?? '', status: j['status'] ?? 'PENDING_OWNER',
      recipientName: j['recipient_name'] ?? '', recipientPhone: j['recipient_phone'] ?? '',
      recipientAddress: j['recipient_address'] ?? '', courierId: j['courier_id']?.toString(),
      addressNote: j['address_note'], cardMessage: j['card_message'],
      handoverCode: j['handover_code'], receiverName: j['receiver_name'],
      podPhotoPath: j['pod_photo_path'], podNote: j['pod_note'], cancelReason: j['cancel_reason'],
      scheduleSlot: _d(j['schedule_slot']),
      subtotal: j['subtotal'] ?? 0, shippingFee: j['shipping_fee'] ?? 0,
      courierBonus: j['courier_bonus'] ?? 0, total: j['total'] ?? 0,
      pointsAwarded: j['points_awarded'] ?? 0,
      paymentMethod: j['payment_method'] ?? 'COD', paymentStatus: j['payment_status'] ?? 'unpaid',
      distanceKm: (j['distance_km'] as num?)?.toDouble(),
      createdAt: _d(j['created_at']) ?? DateTime.now(),
      confirmedAt: _d(j['confirmed_at']), arrangedAt: _d(j['arranged_at']),
      pickedAt: _d(j['picked_at']), deliveredAt: _d(j['delivered_at']),
      cancelledAt: _d(j['cancelled_at']),
      items: (j['items'] as List? ?? [])
          .map((e) => OrderItemModel.fromJson(Map<String, dynamic>.from(e))).toList(),
      client: j['client'] != null ? PartyModel.fromJson(Map<String, dynamic>.from(j['client'])) : null,
      store: j['store'] != null ? PartyModel.fromJson(Map<String, dynamic>.from(j['store'])) : null,
      courier: j['courier'] != null ? PartyModel.fromJson(Map<String, dynamic>.from(j['courier'])) : null,
      issue: j['issue'] != null ? IssueModel.fromJson(Map<String, dynamic>.from(j['issue'])) : null,
      ratingStars: j['rating']?['stars']);
}