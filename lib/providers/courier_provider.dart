import 'package:flutter/foundation.dart';
import '../data/models/stats.dart';
import '../data/services/courier_service.dart';

class CourierProvider extends ChangeNotifier {
  final _s = CourierService();
  CourierStatsModel stats = CourierStatsModel();
  Future<void> fetchStats() async { try { stats = await _s.stats(); } catch (_) {} notifyListeners(); }
  Future<void> updateProfile({String? vehicle, String? plate}) =>
      _s.updateProfile(vehicle: vehicle, plateNumber: plate);
}