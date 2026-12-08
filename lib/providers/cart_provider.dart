import 'package:flutter/foundation.dart';
import '../data/models/cart.dart';
import '../data/services/cart_service.dart';

class CartProvider extends ChangeNotifier {
  final _s = CartService();
  CartModel cart = CartModel();

  Future<void> fetch() async { try { cart = await _s.fetch(); } catch (_) {} notifyListeners(); }
  Future<void> add(String pid, String vid, int qty) async { cart = await _s.add(pid, vid, qty); notifyListeners(); }
  Future<void> setQty(String id, int qty) async { cart = await _s.setQty(id, qty); notifyListeners(); }
  Future<void> remove(String id) async { cart = await _s.remove(id); notifyListeners(); }
  Future<void> clear() async { cart = await _s.clear(); notifyListeners(); }
}