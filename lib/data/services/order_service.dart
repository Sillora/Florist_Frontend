import 'dart:io';
import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../models/order.dart';

class OrderService {
  final _api = ApiClient.instance;

  Future<List<OrderModel>> list({String? scope, String? status}) async {
    final r = await _api.get(Api.orders, query: {
      if (scope != null) 'scope': scope,
      if (status != null && status != 'all') 'status': status,
    });
    return (r['data'] as List).map((e) => OrderModel.fromJson(Map<String, dynamic>.from(e))).toList();
  }
  Future<OrderModel> detail(String id) async =>
      OrderModel.fromJson(Map<String, dynamic>.from((await _api.get(Api.order(id)))['data']));

  Future<OrderModel> checkout({required String recipientName, required String recipientPhone,
    required String recipientAddress, String? addressNote, required DateTime scheduleSlot,
    String? cardMessage, required String paymentMethod}) async {
    final r = await _api.post(Api.orders, data: {
      'recipientName': recipientName, 'recipientPhone': recipientPhone,
      'recipientAddress': recipientAddress, if (addressNote != null) 'addressNote': addressNote,
      'scheduleSlot': scheduleSlot.toIso8601String(),
      if (cardMessage != null && cardMessage.isNotEmpty) 'cardMessage': cardMessage,
      'paymentMethod': paymentMethod,
    });
    return OrderModel.fromJson(Map<String, dynamic>.from(r['data']));
  }

  Future<void> cancel(String id, String reason) =>
      _api.patch(Api.orderCancel(id), data: {'reason': reason});
  Future<void> rate(String id, int stars, {String? comment}) =>
      _api.post(Api.orderRating(id), data: {'stars': stars, if (comment != null) 'comment': comment});

  // Courier actions
  Future<void> accept(String id) => _api.post(Api.acceptOffer(id));
  Future<void> decline(String id) => _api.post(Api.declineOffer(id));
  Future<Map<String, dynamic>> verifyCode(String id, String code) async =>
      Map<String, dynamic>.from((await _api.post(Api.verifyCode(id), data: {'code': code}))['data']);
  Future<void> pickup(String id) => _api.patch(Api.orderStatus(id), data: {'status': 'OUT_FOR_DELIVERY'});
  Future<void> pod(String id, {required String receiver, String? note, File? photo}) =>
      _api.multipart(Api.pod(id), fields: {
        'receiver_name': receiver, if (note != null && note.isNotEmpty) 'pod_note': note}, file: photo);
  Future<void> reportIssue(String id, String type, String? note) =>
      _api.post(Api.issue(id), data: {'type': type, if (note != null) 'note': note});
}