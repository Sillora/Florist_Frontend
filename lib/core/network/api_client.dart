import 'dart:io';
import 'package:dio/dio.dart';
import '../config/env.dart';
import '../storage/token_storage.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient._() {
    _dio = Dio(BaseOptions(
      baseUrl: Env.baseUrl,
      connectTimeout: const Duration(seconds: 20),
      receiveTimeout: const Duration(seconds: 30),
      headers: {'Accept': 'application/json'},
    ));
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (o, h) async {
        final t = await TokenStorage.readToken();
        if (t != null) o.headers['Authorization'] = 'Bearer $t';
        h.next(o);
      },
      onError: (e, h) async {
        if (e.response?.statusCode == 401) { await TokenStorage.clear(); onUnauthorized?.call(); }
        h.next(e);
      },
    ));
  }
  static final instance = ApiClient._();
  late final Dio _dio;
  static void Function()? onUnauthorized;

  ApiException _err(DioException e) {
    final r = e.response;
    if (r != null) {
      final m = (r.data is Map && r.data['message'] != null) ? r.data['message'].toString() : 'Kesalahan (${r.statusCode})';
      return ApiException(r.statusCode ?? 0, m);
    }
    return ApiException(0, 'Tidak dapat terhubung ke server.');
  }

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) async {
    try { return Map<String, dynamic>.from((await _dio.get(path, queryParameters: query)).data); }
    on DioException catch (e) { throw _err(e); }
  }
  Future<Map<String, dynamic>> post(String path, {dynamic data}) async {
    try { return Map<String, dynamic>.from((await _dio.post(path, data: data)).data); }
    on DioException catch (e) { throw _err(e); }
  }
  Future<Map<String, dynamic>> patch(String path, {dynamic data}) async {
    try { return Map<String, dynamic>.from((await _dio.patch(path, data: data)).data); }
    on DioException catch (e) { throw _err(e); }
  }
  Future<Map<String, dynamic>> delete(String path) async {
    try { return Map<String, dynamic>.from((await _dio.delete(path)).data); }
    on DioException catch (e) { throw _err(e); }
  }
  Future<Map<String, dynamic>> multipart(String path,
      {required Map<String, dynamic> fields, File? file, String field = 'image'}) async {
    try {
      final m = <String, dynamic>{...fields};
      if (file != null) {
        m[field] = await MultipartFile.fromFile(file.path, filename: file.path.split(Platform.pathSeparator).last);
      }
      return Map<String, dynamic>.from((await _dio.post(path, data: FormData.fromMap(m))).data);
    } on DioException catch (e) { throw _err(e); }
  }
}