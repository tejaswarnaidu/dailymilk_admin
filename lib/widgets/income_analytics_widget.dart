import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../features/orders/service/enhanced_order_service.dart';

class IncomeAnalyticsWidget extends StatefulWidget {
  const IncomeAnalyticsWidget({super.key});

  @override
  State<IncomeAnalyticsWidget> createState() => _IncomeAnalyticsWidgetState();
}

class _IncomeAnalyticsWidgetState extends State<IncomeAnalyticsWidget> {
  Map<String, dynamic> _analytics = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    try {
      final analytics = await EnhancedOrderService.getIncomeAnalytics();
      setState(() {
        _analytics = analytics;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      print('Error loading analytics: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final currencyFormat = NumberFormat.currency(symbol: '₹');
    final totalIncome = _analytics['totalIncome'] ?? 0.0;
    final completedIncome = _analytics['completedIncome'] ?? 0.0;
    final pendingIncome = _analytics['pendingIncome'] ?? 0.0;
    final totalOrders = _analytics['totalOrders'] ?? 0;
    final completedOrders = _analytics['completedOrders'] ?? 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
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
              const Icon(
                Icons.analytics,
                color: Color(0xFF4CAF50),
                size: 24,
              ),
              const SizedBox(width: 8),
              const Text(
                'Income Analytics',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: _loadAnalytics,
                icon: const Icon(Icons.refresh),
                tooltip: 'Refresh Analytics',
              ),
            ],
          ),
          const SizedBox(height: 16),
          
          // Income Overview
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  'Total Income',
                  currencyFormat.format(totalIncome),
                  Colors.green,
                  Icons.attach_money,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  'Completed Income',
                  currencyFormat.format(completedIncome),
                  Colors.blue,
                  Icons.check_circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildMetricCard(
                  'Pending Income',
                  currencyFormat.format(pendingIncome),
                  Colors.orange,
                  Icons.pending,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildMetricCard(
                  'Completion Rate',
                  '${totalOrders > 0 ? ((completedOrders / totalOrders) * 100).toStringAsFixed(1) : 0}%',
                  Colors.purple,
                  Icons.trending_up,
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Progress Bar
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Order Completion Progress',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: totalOrders > 0 ? completedOrders / totalOrders : 0,
                backgroundColor: Colors.grey[300],
                valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF4CAF50)),
                minHeight: 8,
              ),
              const SizedBox(height: 4),
              Text(
                '$completedOrders of $totalOrders orders completed',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontFamily: 'Roboto',
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Quick Stats
          Row(
            children: [
              Expanded(
                child: _buildQuickStat(
                  'Total Orders',
                  totalOrders.toString(),
                  Icons.shopping_cart,
                ),
              ),
              Expanded(
                child: _buildQuickStat(
                  'Completed',
                  completedOrders.toString(),
                  Icons.check_circle,
                ),
              ),
              Expanded(
                child: _buildQuickStat(
                  'Pending',
                  (_analytics['pendingOrders'] ?? 0).toString(),
                  Icons.pending,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard(String title, String value, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 4),
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Roboto',
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: const Color(0xFF4CAF50), size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Poppins',
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontFamily: 'Roboto',
          ),
        ),
      ],
    );
  }
}
