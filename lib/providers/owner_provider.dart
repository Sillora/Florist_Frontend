// lib/providers/owner_provider.dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../data/models/catalog.dart';
import '../data/models/order.dart';
import '../data/models/stats.dart';
import '../data/models/user.dart';
import '../data/services/catalog_service.dart';
import '../data/services/owner_service.dart';

class OwnerProvider extends ChangeNotifier {
  final _s = OwnerService();
  final _cat = CatalogService();

  OwnerDashboardModel dashboard = OwnerDashboardModel();
  List<ProductModel> products = [];
  List<CategoryModel> categories = [];
  List<OrderModel> orders = [];
  List<UserModel> users = [];
  String? storeId;

  String productQuery = '';
  String productCat = 'all';
  String orderFilter = 'all';
  bool loading = false;

  // ✅ GETTER BARU: Menghitung jumlah pesanan baru (PENDING)
  int get countNew => orders.where(
    (x) => x.status == 'PENDING_OWNER' || x.status == 'PENDING_PAYMENT',
  ).length;

  Future<void> bootstrap() async {
    loading = true;
    notifyListeners();
    try {
      dashboard = await _s.dashboard();
      categories = await _cat.categories();
      products = await _s.products();
      orders = await _s.orders();
      users = await _s.users();

      // Resolve storeId dari produk atau pesanan yang ada
      storeId = products.isNotEmpty
          ? products.first.storeId
          : (orders.isNotEmpty ? orders.first.store?.id : null);

      if (storeId == null) {
        final pub = await _cat.products(limit: 1);
        if (pub.isNotEmpty) storeId = pub.first.storeId;
      }
    } catch (e) {
      debugPrint('OwnerProvider bootstrap error: $e');
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> refreshProducts() async {
    try {
      products = await _s.products(q: productQuery, category: productCat);
      notifyListeners();
    } catch (e) {
      debugPrint('refreshProducts error: $e');
    }
  }

  Future<void> refreshOrders() async {
    try {
      orders = await _s.orders(status: orderFilter);
      notifyListeners();
    } catch (e) {
      debugPrint('refreshOrders error: $e');
    }
  }

  Future<void> refreshDashboard() async {
    try {
      dashboard = await _s.dashboard();
      notifyListeners();
    } catch (e) {
      debugPrint('refreshDashboard error: $e');
    }
  }

  List<OrderModel> get filteredOrders {
    if (orderFilter == 'all') return orders;
    const map = {
      'new': ['PENDING_PAYMENT', 'PENDING_OWNER'],
      'process': ['ARRANGING', 'READY_FOR_PICKUP'],
      'ship': ['OUT_FOR_DELIVERY'],
      'done': ['COMPLETED'],
      'cancel': ['CANCELLED'],
    };
    final allow = map[orderFilter] ?? [];
    return orders.where((o) => allow.contains(o.status)).toList();
  }

  // === PRODUCT CRUD ===
  Future<void> createProduct({
    required String name,
    required int price,
    required String catSlug,
    required String sku,
    int stock = 0,
    File? photo,
  }) async {
    await _s.createProduct(
      storeId: storeId ?? '',
      name: name,
      price: price,
      categorySlug: catSlug,
      sku: sku,
      stock: stock,
      photo: photo,
    );
    await refreshProducts();
    await refreshDashboard();
  }

  Future<void> updateProduct(String id, {String? name, int? price, File? photo}) async {
    await _s.updateProduct(id, name: name, price: price, photo: photo);
    await refreshProducts();
  }

  Future<void> deleteProduct(String id) async {
    await _s.deleteProduct(id);
    await refreshProducts();
    await refreshDashboard();
  }

  // === ORDER MANAGEMENT ===
  Future<void> setOrderStatus(String id, String status) async {
    await _s.setOrderStatus(id, status);
    await refreshOrders();
    await refreshDashboard();
  }

  Future<void> setPayment(String id, String status) async {
    await _s.setPayment(id, status);
    await refreshOrders();
  }

  Future<void> assignCourier(String id, String courierId) async {
    await _s.assignCourier(id, courierId);
    await refreshOrders();
  }

  // === USER MANAGEMENT ===
  List<UserModel> get couriers => users.where((u) => u.role == 'KURIR').toList();

  Future<void> setUserRole(String id, String role) async {
    await _s.setUserRole(id, role);
    users = await _s.users();
    notifyListeners();
  }

  Future<void> setUserActive(String id, bool active) async {
    await _s.setUserActive(id, active);
    users = await _s.users();
    notifyListeners();
  }

  // === UI STATE SETTERS ===
  void setProductQuery(String q) {
    productQuery = q;
    refreshProducts();
  }

  void setProductCat(String c) {
    productCat = c;
    refreshProducts();
  }

  void setOrderFilter(String f) {
    orderFilter = f;
    notifyListeners();
  }
}