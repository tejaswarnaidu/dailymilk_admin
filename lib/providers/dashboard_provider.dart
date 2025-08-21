import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/dashboard_service.dart';

// Provider for DashboardService
final dashboardServiceProvider = Provider<DashboardService>((ref) {
  return DashboardService();
});

// StreamProvider for dashboard statistics (overall stats)
final dashboardStatsProvider = StreamProvider<Map<String, dynamic>>((ref) {
  final dashboardService = ref.read(dashboardServiceProvider);
  return dashboardService.getDashboardStatsStream();
});

// Real-time orders stream provider
final ordersStatsProvider = StreamProvider<Map<String, dynamic>>((ref) {
  final dashboardService = ref.read(dashboardServiceProvider);
  return dashboardService.getOrdersStatsStream();
});

// Real-time subscription orders stream provider
final subscriptionStatsProvider = StreamProvider<Map<String, dynamic>>((ref) {
  final dashboardService = ref.read(dashboardServiceProvider);
  return dashboardService.getSubscriptionStatsStream();
});

// Real-time inventory stream provider
final inventoryStatsProvider = StreamProvider<Map<String, dynamic>>((ref) {
  final dashboardService = ref.read(dashboardServiceProvider);
  return dashboardService.getInventoryStatsStream();
});

// Provider for testing Firebase connection
final firebaseConnectionProvider = FutureProvider<bool>((ref) {
  final dashboardService = ref.read(dashboardServiceProvider);
  return dashboardService.testConnection();
}); 