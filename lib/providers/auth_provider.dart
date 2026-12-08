// lib/providers/auth_provider.dart
import 'package:flutter/foundation.dart';
import '../core/network/api_client.dart';
import '../core/storage/token_storage.dart';
import '../data/models/user.dart';
import '../data/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final _s = AuthService();

  UserModel? user;
  bool loading = false;
  bool initialized = false;
  String? error;

  bool get isLoggedIn => user != null;
  String get role => user?.role ?? '';

  Future<void> bootstrap() async {
    if (await TokenStorage.readToken() != null) {
      try {
        user = await _s.me();
      } catch (_) {
        await TokenStorage.clear();
      }
    }
    initialized = true;
    notifyListeners();
  }

  Future<bool> login(String email, String pass) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      user = await _s.login(email, pass);
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String phone,
    required String password,
  }) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      await ApiClient.instance.post('/auth/register', data: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'role': 'CLIENT',
      });
      return true;
    } catch (e) {
      error = e.toString();
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  // ✅ METHOD BARU: Refresh data user dari server
  Future<void> refreshMe() async {
    try {
      user = await _s.me();
      notifyListeners();
    } catch (_) {}
  }

  // ✅ METHOD BARU: Update profil user (nama, telepon)
  Future<void> updateMe({String? name, String? phone}) async {
    await _s.updateMe(name: name, phone: phone);
    await refreshMe();
  }

  // ✅ METHOD BARU: Update data kurir (vehicle, plate) di local state
  void patchCourier({String? vehicle, String? plateNumber}) {
    if (user != null) {
      user = user!.copyWith(vehicle: vehicle, plateNumber: plateNumber);
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _s.logout();
    user = null;
    notifyListeners();
  }
}