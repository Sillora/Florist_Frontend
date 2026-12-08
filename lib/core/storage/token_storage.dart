import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class TokenStorage {
  static const _s = FlutterSecureStorage();
  static Future<void> saveToken(String t) => _s.write(key: 'jwt', value: t);
  static Future<String?> readToken() => _s.read(key: 'jwt');
  static Future<void> clear() => _s.delete(key: 'jwt');
  static Future<void> saveRole(String r) => _s.write(key: 'role', value: r);
  static Future<String?> readRole() => _s.read(key: 'role');
}