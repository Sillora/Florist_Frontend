import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../../core/storage/token_storage.dart';
import '../models/user.dart';

class AuthService {
  final _api = ApiClient.instance;
  Future<UserModel> login(String email, String pass) async {
    final r = await _api.post(Api.login, data: {'email': email, 'password': pass});
    final d = r['data'];
    await TokenStorage.saveToken(d['token']);
    final u = UserModel.fromJson(Map<String, dynamic>.from(d['user']));
    await TokenStorage.saveRole(u.role);
    return u;
  }
  Future<UserModel> me() async =>
      UserModel.fromJson(Map<String, dynamic>.from((await _api.get(Api.me))['data']));
  Future<void> updateMe({String? name, String? phone}) =>
      _api.patch(Api.me, data: {if (name != null) 'name': name, if (phone != null) 'phone': phone});
  Future<void> logout() => TokenStorage.clear();
}