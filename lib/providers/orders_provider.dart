import 'dart:io';
import 'package:flutter/foundation.dart';
import '../core/utils/formatters.dart';
import '../core/utils/status_mapper.dart';
import '../data/models/order.dart';
import '../data/services/order_service.dart';

class OrdersProvider extends ChangeNotifier {
  final _s = OrderService();
  List<OrderModel> orders = [];
  bool loading = false;
  String role = 'CLIENT';
  String filter = 'all', sort = 'new', query = '';

  bool get isCourier => role == 'KURIR';
  UiStatus _ui(OrderModel o) => isCourier ? o.courierUi : o.clientUi;

  List<OrderModel> get offers => orders.where((o) => o.courierUi == UiStatus.offer).toList();
  List<OrderModel> get courierActives => orders.where((o) => o.courierUi == UiStatus.pickup || o.courierUi == UiStatus.deliver).toList();
  List<OrderModel> get clientActives => orders.where((o) => o.clientUi == UiStatus.pending || o.clientUi == UiStatus.arrange || o.clientUi == UiStatus.deliver).toList();
  List<OrderModel> get todayDone => orders.where((o) => o.courierUi == UiStatus.done && o.deliveredAt != null && sameDay(o.deliveredAt!, DateTime.now())).toList();
  int get todayEarn => todayDone.fold(0, (s, o) => s + o.earn);

  List<({String label, int sum, bool today})> weekDays() {
    const names = ['Min', 'Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab'];
    final out = <({String label, int sum, bool today})>[];
    for (var d = 6; d >= 0; d--) {
      final day = DateTime.now().subtract(Duration(days: d));
      final sum = orders.where((o) => o.courierUi == UiStatus.done && o.deliveredAt != null && sameDay(o.deliveredAt!, day)).fold<int>(0, (s, o) => s + o.earn);
      out.add((label: names[day.weekday % 7], sum: sum, today: d == 0));
    }
    return out;
  }
  int get weekEarn => weekDays().fold(0, (s, d) => s + d.sum);

  int countBy(String key) {
    if (key == 'all') return orders.length;
    return orders.where((o) => _ui(o).name == key).length;
  }

  List<OrderModel> get filtered {
    final q = query.toLowerCase();
    final l = orders.where((o) {
      final okF = filter == 'all' || _ui(o).name == filter;
      final okQ = q.isEmpty || [o.orderNo, o.recipientName, o.productName, o.recipientAddress].join(' ').toLowerCase().contains(q);
      return okF && okQ;
    }).toList();
    l.sort((a, b) {
      if (sort == 'fee') return b.earn.compareTo(a.earn);
      if (sort == 'km') return (a.distanceKm ?? 0).compareTo(b.distanceKm ?? 0);
      return b.createdAt.compareTo(a.createdAt);
    });
    return l;
  }

  OrderModel? find(String id) { try { return orders.firstWhere((o) => o.id == id); } catch (_) { return null; } }

  Future<void> fetch() async {
    loading = true; notifyListeners();
    try { orders = await _s.list(scope: isCourier ? 'courier' : null); } catch (_) {}
    loading = false; notifyListeners();
  }

  Future<void> accept(String id) async { await _s.accept(id); await fetch(); }
  Future<void> decline(String id) async { await _s.decline(id); await fetch(); }
  Future<void> pickup(String id) async { await _s.pickup(id); await fetch(); }
  Future<Map<String, dynamic>> verifyCode(String id, String code) => _s.verifyCode(id, code);
  Future<Map<String, dynamic>> verify(String id, String code) => verifyCode(id, code);
  Future<void> pod(String id, {required String receiver, String? note, File? photo}) async { await _s.pod(id, receiver: receiver, note: note, photo: photo); await fetch(); }
  Future<void> issue(String id, String type, String? note) async { await _s.reportIssue(id, type, note); await fetch(); }
  Future<void> cancel(String id, String reason) async { await _s.cancel(id, reason); await fetch(); }
  Future<void> rate(String id, int stars) async { await _s.rate(id, stars); await fetch(); }
  Future<OrderModel> checkout(Map<String, dynamic> a) async {
    final o = await _s.checkout(recipientName: a['name'], recipientPhone: a['phone'], recipientAddress: a['addr'], scheduleSlot: a['slot'], cardMessage: a['card'], paymentMethod: a['pay']);
    await fetch(); return o;
  }

  void setFilter(String f) { filter = f; notifyListeners(); }
  void setSort(String s) { sort = s; notifyListeners(); }
  void setQuery(String q) { query = q; notifyListeners(); }
}