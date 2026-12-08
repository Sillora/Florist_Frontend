import '../../core/constants/api_endpoints.dart';
import '../../core/network/api_client.dart';
import '../models/stats.dart';

class CourierService {
  final _api = ApiClient.instance;
  Future<void> setShift(bool on) => _api.patch(Api.courierStatus, data: {'is_online': on});
  Future<void> updateProfile({String? vehicle, String? plateNumber}) =>
      _api.patch(Api.courierProfile, data: {
        if (vehicle != null) 'vehicle': vehicle,
        if (plateNumber != null) 'plate_number': plateNumber});
  Future<CourierStatsModel> stats() async =>
      CourierStatsModel.fromJson(Map<String, dynamic>.from((await _api.get(Api.courierStats))['data']));
}