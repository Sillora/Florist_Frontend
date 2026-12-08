import 'dart:io';
import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../models/catalog.dart';
import '../models/order.dart';
import '../models/stats.dart';
import '../models/user.dart';

class OwnerService {
  final _api = ApiClient.instance;

  Future<OwnerDashboardModel> dashboard() async =>
      OwnerDashboardModel.fromJson(Map<String, dynamic>.from((await _api.get(Api.ownerDashboard))['data']));

  Future<List<ProductModel>> products({String? q, String? category}) async {
    final r = await _api.get(Api.ownerProducts, query: {
      if (q != null && q.isNotEmpty) 'q': q,
      if (category != null && category != 'all') 'category': category, 'limit': 100});
    final d = r['data'];
    final list = d is Map ? d['products'] as List : d as List;
    return list.map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<ProductModel> createProduct({required String storeId, required String name,
    required int price, required String categorySlug, required String sku, int stock = 0,
    String? description, File? photo}) async {
    final r = await _api.multipart(Api.ownerProducts, fields: {
      'storeId': storeId, 'name': name, 'basePrice': price, 'categorySlug': categorySlug,
      'sku': sku, 'description': description ?? '',
      'variants': '[{"name":"Standar","priceDelta":0,"stock":$stock}]',
    }, file: photo);
    return ProductModel.fromJson(Map<String, dynamic>.from(r['data']));
  }

  Future<void> updateProduct(String id, {String? name, int? price, File? photo}) =>
      _api.multipart(Api.ownerProduct(id), fields: {
        if (name != null) 'name': name, if (price != null) 'basePrice': price}, file: photo);

  Future<void> deleteProduct(String id) => _api.delete(Api.ownerProduct(id));

  Future<List<OrderModel>> orders({String? status}) async {
    final r = await _api.get(Api.ownerOrders, query: {
      if (status != null && status != 'all') 'status': status, 'limit': 100});
    final d = r['data'];
    final list = d is Map ? d['orders'] as List : d as List;
    return list.map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<OrderModel> orderDetail(String id) async =>
      OrderModel.fromJson(Map<String, dynamic>.from((await _api.get(Api.ownerOrder(id)))['data']));
  Future<void> setOrderStatus(String id, String status) =>
      _api.patch(Api.ownerOrderStatus(id), data: {'status': status});
  Future<void> setPayment(String id, String status) =>
      _api.patch(Api.ownerOrderPayment(id), data: {'payment_status': status});
  Future<void> assignCourier(String id, String courierId) =>
      _api.patch(Api.ownerAssign(id), data: {'courierId': courierId});

  Future<List<UserModel>> users({String? role}) async {
    final r = await _api.get(Api.ownerUsers, query: {if (role != null && role != 'all') 'role': role, 'limit': 100});
    final d = r['data'];
    final list = d is Map ? d['users'] as List : d as List;
    return list.map((e) => UserModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }
  Future<void> setUserRole(String id, String role) => _api.patch(Api.ownerUserRole(id), data: {'role': role});
  Future<void> setUserActive(String id, bool active) => _api.patch(Api.ownerUserStatus(id), data: {'is_active': active});
}