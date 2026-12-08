class CourierStatsModel {
  final int completedThisWeek, totalEarning, activeIssues;
  final double rating, onTimePct;
  final String? vehicle, plateNumber;
  CourierStatsModel({this.completedThisWeek = 0, this.totalEarning = 0, this.activeIssues = 0,
    this.rating = 0, this.onTimePct = 100, this.vehicle, this.plateNumber});
  factory CourierStatsModel.fromJson(Map<String, dynamic> j) => CourierStatsModel(
      completedThisWeek: j['completed_this_week'] ?? 0, totalEarning: j['total_earning'] ?? 0,
      activeIssues: j['active_issues'] ?? 0, rating: (j['rating'] ?? 0).toDouble(),
      onTimePct: (j['on_time_pct'] ?? 100).toDouble(),
      vehicle: j['vehicle'], plateNumber: j['plate_number']);
}

class OwnerDashboardModel {
  final int revenueTotal, growthPct, newOrders, activeProducts, lowStock;
  final Map<String, int> ordersByStatus;
  OwnerDashboardModel({this.revenueTotal = 0, this.growthPct = 0, this.newOrders = 0,
    this.activeProducts = 0, this.lowStock = 0, this.ordersByStatus = const {}});
  factory OwnerDashboardModel.fromJson(Map<String, dynamic> j) => OwnerDashboardModel(
      revenueTotal: j['revenue']?['total'] ?? 0,
      growthPct: j['revenue']?['growth_percentage'] ?? 0,
      newOrders: j['new_orders'] ?? 0, activeProducts: j['active_products'] ?? 0,
      lowStock: j['low_stock_products'] ?? 0,
      ordersByStatus: Map<String, int>.from(j['orders_by_status'] ?? {}));
}