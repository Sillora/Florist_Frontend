import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../models/cart.dart';

class CartService {
  final _api = ApiClient.instance;
  Future<CartModel> fetch() async =>
      CartModel.fromJson(Map<String, dynamic>.from((await _api.get(Api.cart))['data']));
  Future<CartModel> add(String productId, String variantId, int qty) async =>
      CartModel.fromJson(Map<String, dynamic>.from(
          (await _api.post(Api.cartItems, data: {'productId': productId, 'variantId': variantId, 'qty': qty}))['data']));
  Future<CartModel> setQty(String itemId, int qty) async =>
      CartModel.fromJson(Map<String, dynamic>.from((await _api.patch(Api.cartItem(itemId), data: {'qty': qty}))['data']));
  Future<CartModel> remove(String itemId) async =>
      CartModel.fromJson(Map<String, dynamic>.from((await _api.delete(Api.cartItem(itemId)))['data']));
  Future<CartModel> clear() async =>
      CartModel.fromJson(Map<String, dynamic>.from((await _api.delete(Api.cart))['data']));
}