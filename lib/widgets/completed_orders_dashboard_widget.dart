import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../features/orders/provider/order_provider.dart';
import '../features/orders/model/order_model.dart';

class CompletedOrdersDashboardWidget extends ConsumerWidget {
  const CompletedOrdersDashboardWidget({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(ordersStreamProvider);

    return ordersAsync.when(
      data: (orders) {
        final completedOrders = orders.where((order) =>
          order.shippingStatus.toLowerCase().contains('completed') ||
          order.shippingStatus.toLowerCase().contains('delivered')
        ).toList();

        final stats = _calculateStats(completedOrders);
        final shippingStats = _calculateShippingStats(completedOrders);
        final recentOrders = completedOrders
            .take(5)
            .toList();

        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Icon(Icons.analytics, color: Colors.blue[700], size: 28),
                  const SizedBox(width: 12),
                  Text(
                    'Completed Orders Dashboard',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[700],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Statistics Cards
              Row(
                children: [
                  Expanded(
                    child: _buildStatCard(
                      'Total Completed Orders',
                      '${stats.totalOrders}',
                      Icons.check_circle,
                      Colors.green,
                      'Last 30 days',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Total Revenue',
                      '₹${NumberFormat('#,##,###').format(stats.totalRevenue)}',
                      Icons.attach_money,
                      Colors.blue,
                      'From completed orders',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Average Order Value',
                      '₹${stats.averageOrderValue.toStringAsFixed(0)}',
                      Icons.trending_up,
                      Colors.orange,
                      'Per completed order',
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildStatCard(
                      'Active Couriers',
                      '${shippingStats.activeCouriers}',
                      Icons.local_shipping,
                      Colors.purple,
                      'Different couriers used',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Shipping Analytics
              Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: _buildShippingAnalytics(shippingStats),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    flex: 1,
                    child: _buildRecentOrders(recentOrders),
                  ),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              'Error loading dashboard: $error',
              style: const TextStyle(color: Colors.red),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const Spacer(),
              Icon(Icons.trending_up, color: Colors.green, size: 20),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShippingAnalytics(ShippingStats stats) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.local_shipping, color: Colors.purple[700], size: 24),
              const SizedBox(width: 12),
              const Text(
                'Shipping Analytics',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Courier Distribution
          const Text(
            'Courier Distribution',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ...stats.courierDistribution.entries.map((entry) {
            final percentage = (entry.value / stats.totalOrders * 100).toStringAsFixed(1);
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: Text(
                      entry.key,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: LinearProgressIndicator(
                      value: entry.value / stats.totalOrders,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.purple[400]!),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 50,
                    child: Text(
                      '$percentage%',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          
          const SizedBox(height: 20),
          
          // Shipping Stats
          Row(
            children: [
              Expanded(
                child: _buildMiniStat(
                  'Avg Delivery Time',
                  '${stats.averageDeliveryDays.toStringAsFixed(1)} days',
                  Icons.schedule,
                  Colors.blue,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildMiniStat(
                  'On-Time Delivery',
                  '${stats.onTimeDeliveryPercentage.toStringAsFixed(1)}%',
                  Icons.check_circle,
                  Colors.green,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRecentOrders(List<OrderModel> orders) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt, color: Colors.orange[700], size: 24),
              const SizedBox(width: 12),
              const Text(
                'Recent Orders',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          if (orders.isEmpty)
            const Center(
              child: Text(
                'No recent orders',
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            ...orders.map((order) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          order.orderId,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          order.formattedTotalAmount,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.customerName,
                      style: const TextStyle(fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      order.formattedOrderDate,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                    if (order.shippingDetails?.trackingNumber != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.local_shipping, size: 12, color: Colors.purple),
                          const SizedBox(width: 4),
                          Text(
                            order.shippingDetails!.courierName ?? 'Unknown',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.purple[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            )),
        ],
      ),
    );
  }

  DashboardStats _calculateStats(List<OrderModel> orders) {
    final totalOrders = orders.length;
    final totalRevenue = orders.fold(0.0, (sum, order) => sum + order.totalAmount);
    final averageOrderValue = totalOrders > 0 ? totalRevenue / totalOrders : 0.0;

    return DashboardStats(
      totalOrders: totalOrders,
      totalRevenue: totalRevenue,
      averageOrderValue: averageOrderValue,
    );
  }

  ShippingStats _calculateShippingStats(List<OrderModel> orders) {
    final courierCounts = <String, int>{};
    final deliveryDays = <int>[];
    int onTimeDeliveries = 0;

    for (final order in orders) {
      if (order.shippingDetails?.courierName != null) {
        final courier = order.shippingDetails!.courierName!;
        courierCounts[courier] = (courierCounts[courier] ?? 0) + 1;
      }

      if (order.shippingDetails?.estimatedDeliveryDate != null) {
        final estimated = order.shippingDetails!.estimatedDeliveryDate!;
        final actual = order.orderDate;
        final daysDiff = estimated.difference(actual).inDays;
        deliveryDays.add(daysDiff.abs());
        
        if (daysDiff <= 1) { // Consider on-time if within 1 day
          onTimeDeliveries++;
        }
      }
    }

    final averageDeliveryDays = deliveryDays.isNotEmpty 
        ? deliveryDays.reduce((a, b) => a + b) / deliveryDays.length 
        : 0.0;
    
    final onTimeDeliveryPercentage = orders.isNotEmpty 
        ? (onTimeDeliveries / orders.length) * 100 
        : 0.0;

    return ShippingStats(
      totalOrders: orders.length,
      activeCouriers: courierCounts.length,
      courierDistribution: courierCounts,
      averageDeliveryDays: averageDeliveryDays,
      onTimeDeliveryPercentage: onTimeDeliveryPercentage,
    );
  }
}

class DashboardStats {
  final int totalOrders;
  final double totalRevenue;
  final double averageOrderValue;

  DashboardStats({
    required this.totalOrders,
    required this.totalRevenue,
    required this.averageOrderValue,
  });
}

class ShippingStats {
  final int totalOrders;
  final int activeCouriers;
  final Map<String, int> courierDistribution;
  final double averageDeliveryDays;
  final double onTimeDeliveryPercentage;

  ShippingStats({
    required this.totalOrders,
    required this.activeCouriers,
    required this.courierDistribution,
    required this.averageDeliveryDays,
    required this.onTimeDeliveryPercentage,
  });
}





