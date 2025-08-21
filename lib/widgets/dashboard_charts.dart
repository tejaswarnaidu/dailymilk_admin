import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

/// Orders Status Pie Chart
class OrdersStatusChart extends StatelessWidget {
  final Map<String, int> normalOrders;
  final Map<String, int> subscriptionOrders;

  const OrdersStatusChart({
    super.key,
    required this.normalOrders,
    required this.subscriptionOrders,
  });

  @override
  Widget build(BuildContext context) {
    final totalNormal = normalOrders['total'] ?? 0;
    final totalSub = subscriptionOrders['total'] ?? 0;
    final total = totalNormal + totalSub;

    if (total == 0) {
      return const Center(
        child: Text('No order data available'),
      );
    }

    return Column(
      children: [
        const Text(
          'Orders Distribution',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: PieChart(
            PieChartData(
              sections: [
                PieChartSectionData(
                  color: Colors.blue,
                  value: totalNormal.toDouble(),
                  title: 'Normal\n$totalNormal',
                  radius: 80,
                  titleStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                PieChartSectionData(
                  color: Colors.green,
                  value: totalSub.toDouble(),
                  title: 'Subscription\n$totalSub',
                  radius: 80,
                  titleStyle: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
              sectionsSpace: 2,
              centerSpaceRadius: 40,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _buildLegendItem('Normal Orders', Colors.blue, totalNormal),
            _buildLegendItem('Subscriptions', Colors.green, totalSub),
          ],
        ),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color, int value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          color: color,
        ),
        const SizedBox(width: 8),
        Text('$label: $value'),
      ],
    );
  }
}

/// Order Status Bar Chart
class OrderStatusBarChart extends StatelessWidget {
  final Map<String, int> normalOrders;

  const OrderStatusBarChart({
    super.key,
    required this.normalOrders,
  });

  @override
  Widget build(BuildContext context) {
    final pending = normalOrders['pending'] ?? 0;
    final completed = normalOrders['completed'] ?? 0;
    final cancelled = normalOrders['cancelled'] ?? 0;

    return Column(
      children: [
        const Text(
          'Order Status',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: [pending, completed, cancelled].reduce((a, b) => a > b ? a : b).toDouble() + 5,
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      const style = TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      );
                      Widget text;
                      switch (value.toInt()) {
                        case 0:
                          text = const Text('Pending', style: style);
                          break;
                        case 1:
                          text = const Text('Completed', style: style);
                          break;
                        case 2:
                          text = const Text('Cancelled', style: style);
                          break;
                        default:
                          text = const Text('', style: style);
                          break;
                      }
                      return SideTitleWidget(
                        axisSide: meta.axisSide,
                        space: 16,
                        child: text,
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      return Text(
                        value.toInt().toString(),
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(
                show: false,
              ),
              barGroups: [
                BarChartGroupData(
                  x: 0,
                  barRods: [
                    BarChartRodData(
                      toY: pending.toDouble(),
                      color: Colors.orange,
                      width: 40,
                    ),
                  ],
                ),
                BarChartGroupData(
                  x: 1,
                  barRods: [
                    BarChartRodData(
                      toY: completed.toDouble(),
                      color: Colors.green,
                      width: 40,
                    ),
                  ],
                ),
                BarChartGroupData(
                  x: 2,
                  barRods: [
                    BarChartRodData(
                      toY: cancelled.toDouble(),
                      color: Colors.red,
                      width: 40,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Sales Line Chart (showing trend over time)
class SalesChart extends StatelessWidget {
  final Map<String, double> salesStats;

  const SalesChart({
    super.key,
    required this.salesStats,
  });

  @override
  Widget build(BuildContext context) {
    final normalSales = salesStats['normalSales'] ?? 0.0;
    final subscriptionSales = salesStats['subscriptionSales'] ?? 0.0;
    final totalSales = salesStats['totalSales'] ?? 0.0;

    return Column(
      children: [
        const Text(
          'Sales Overview',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          height: 200,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: _buildSalesBar('Normal', normalSales, Colors.blue),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSalesBar('Subscription', subscriptionSales, Colors.green),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildSalesBar('Total', totalSales, Colors.purple),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Total Revenue: ₹${totalSales.toStringAsFixed(2)}',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildSalesBar(String label, double value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 8),
        Expanded(
          child: Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Container(
                  width: double.infinity,
                  height: (value / 1000) * 100, // Scale for visualization
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '₹${value.toStringAsFixed(0)}',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 10,
            color: color,
          ),
        ),
      ],
    );
  }
}

/// Inventory Overview Chart
class InventoryChart extends StatelessWidget {
  final Map<String, dynamic> stats;

  const InventoryChart({
    super.key,
    required this.stats,
  });

  @override
  Widget build(BuildContext context) {
    final products = stats['totalProducts'] ?? 0;
    final categories = stats['totalCategories'] ?? 0;
    final banners = stats['totalBanners'] ?? 0;
    final coupons = stats['totalCoupons'] ?? 0;

    return Column(
      children: [
        const Text(
          'Inventory Overview',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 200,
          child: BarChart(
            BarChartData(
              alignment: BarChartAlignment.spaceAround,
              maxY: [products, categories, banners, coupons].reduce((a, b) => a > b ? a : b).toDouble() + 5,
              barTouchData: BarTouchData(enabled: false),
              titlesData: FlTitlesData(
                show: true,
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      const style = TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.bold,
                        fontSize: 10,
                      );
                      Widget text;
                      switch (value.toInt()) {
                        case 0:
                          text = const Text('Products', style: style);
                          break;
                        case 1:
                          text = const Text('Categories', style: style);
                          break;
                        case 2:
                          text = const Text('Banners', style: style);
                          break;
                        case 3:
                          text = const Text('Coupons', style: style);
                          break;
                        default:
                          text = const Text('', style: style);
                          break;
                      }
                      return SideTitleWidget(
                        axisSide: meta.axisSide,
                        space: 16,
                        child: text,
                      );
                    },
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      return Text(
                        value.toInt().toString(),
                        style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    },
                  ),
                ),
                topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              ),
              borderData: FlBorderData(show: false),
              barGroups: [
                BarChartGroupData(
                  x: 0,
                  barRods: [
                    BarChartRodData(
                      toY: products.toDouble(),
                      color: Colors.blue,
                      width: 30,
                    ),
                  ],
                ),
                BarChartGroupData(
                  x: 1,
                  barRods: [
                    BarChartRodData(
                      toY: categories.toDouble(),
                      color: Colors.green,
                      width: 30,
                    ),
                  ],
                ),
                BarChartGroupData(
                  x: 2,
                  barRods: [
                    BarChartRodData(
                      toY: banners.toDouble(),
                      color: Colors.orange,
                      width: 30,
                    ),
                  ],
                ),
                BarChartGroupData(
                  x: 3,
                  barRods: [
                    BarChartRodData(
                      toY: coupons.toDouble(),
                      color: Colors.purple,
                      width: 30,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
} 