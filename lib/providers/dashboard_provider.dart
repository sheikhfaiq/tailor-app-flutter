import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'auth_provider.dart';
import '../core/constants/api_endpoints.dart';

class DashboardStats {
  final int pendingOrders;
  final int stitchingOrders;
  final int readyOrders;
  final int totalCustomers;
  final double totalIncome;

  DashboardStats({
    required this.pendingOrders,
    required this.stitchingOrders,
    required this.readyOrders,
    required this.totalCustomers,
    required this.totalIncome,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      pendingOrders: json['pendingOrders'] ?? 0,
      stitchingOrders: json['stitchingOrders'] ?? 0,
      readyOrders: json['readyOrders'] ?? 0,
      totalCustomers: json['totalCustomers'] ?? 0,
      totalIncome: double.parse((json['totalIncome'] ?? 0).toString()),
    );
  }
}

final dashboardStatsProvider =
    FutureProvider.family<DashboardStats, Map<String, String>?>(
        (ref, filters) async {
  final apiClient = ref.watch(apiClientProvider);
  final response = await apiClient.dio.get(
    ApiEndpoints.dashboardStats,
    queryParameters: filters,
  );
  return DashboardStats.fromJson(response.data['data']);
});
