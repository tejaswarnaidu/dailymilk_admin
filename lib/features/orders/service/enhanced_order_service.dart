import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/order_model.dart';

class EnhancedOrderService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fetch all orders (both active and completed)
  static Future<List<OrderModel>> getAllOrders() async {
    try {
      List<OrderModel> allOrders = [];

      // Fetch active orders
      final activeOrdersSnapshot = await _firestore
          .collection('orders')
          .orderBy('orderDate', descending: true)
          .get();

      for (final doc in activeOrdersSnapshot.docs) {
        try {
          final order = OrderModel.fromMap(doc.data(), doc.id);
          allOrders.add(order);
        } catch (e) {
          print('Error parsing active order ${doc.id}: $e');
        }
      }

      // Fetch completed orders
      final completedOrdersSnapshot = await _firestore
          .collection('completed_orders')
          .orderBy('orderDate', descending: true)
          .get();

      for (final doc in completedOrdersSnapshot.docs) {
        try {
          final order = OrderModel.fromMap(doc.data(), doc.id);
          allOrders.add(order);
        } catch (e) {
          print('Error parsing completed order ${doc.id}: $e');
        }
      }

      // Sort all orders by date
      allOrders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
      
      return allOrders;
    } catch (e) {
      print('Error fetching all orders: $e');
      return [];
    }
  }

  // Fetch orders by status
  static Future<List<OrderModel>> getOrdersByStatus(String status) async {
    try {
      List<OrderModel> orders = [];

      if (status == 'completed') {
        // Fetch from completed_orders collection
        final snapshot = await _firestore
            .collection('completed_orders')
            .orderBy('orderDate', descending: true)
            .get();

        for (final doc in snapshot.docs) {
          try {
            final order = OrderModel.fromMap(doc.data(), doc.id);
            orders.add(order);
          } catch (e) {
            print('Error parsing completed order ${doc.id}: $e');
          }
        }
      } else {
        // Fetch from orders collection with status filter
        final snapshot = await _firestore
            .collection('orders')
            .where('shippingStatus', isEqualTo: status)
            .orderBy('orderDate', descending: true)
            .get();

        for (final doc in snapshot.docs) {
          try {
            final order = OrderModel.fromMap(doc.data(), doc.id);
            orders.add(order);
          } catch (e) {
            print('Error parsing order ${doc.id}: $e');
          }
        }
      }

      return orders;
    } catch (e) {
      print('Error fetching orders by status: $e');
      return [];
    }
  }

  // Get income analytics
  static Future<Map<String, dynamic>> getIncomeAnalytics() async {
    try {
      final allOrders = await getAllOrders();
      
      double totalIncome = 0;
      double completedIncome = 0;
      double pendingIncome = 0;
      double processingIncome = 0;
      double shippedIncome = 0;
      
      Map<String, double> dailyIncome = {};
      Map<String, double> monthlyIncome = {};
      
      for (final order in allOrders) {
        final amount = order.totalAmount;
        final status = order.shippingStatus;
        final date = order.orderDate;
        
        // Total income
        totalIncome += amount;
        
        // Income by status
        switch (status) {
          case 'completed':
            completedIncome += amount;
            break;
          case 'pending':
            pendingIncome += amount;
            break;
          case 'processing':
            processingIncome += amount;
            break;
          case 'shipped':
            shippedIncome += amount;
            break;
        }
        
        // Daily income
        final dayKey = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        dailyIncome[dayKey] = (dailyIncome[dayKey] ?? 0) + amount;
        
        // Monthly income
        final monthKey = '${date.year}-${date.month.toString().padLeft(2, '0')}';
        monthlyIncome[monthKey] = (monthlyIncome[monthKey] ?? 0) + amount;
      }
      
      return {
        'totalIncome': totalIncome,
        'completedIncome': completedIncome,
        'pendingIncome': pendingIncome,
        'processingIncome': processingIncome,
        'shippedIncome': shippedIncome,
        'dailyIncome': dailyIncome,
        'monthlyIncome': monthlyIncome,
        'totalOrders': allOrders.length,
        'completedOrders': allOrders.where((o) => o.shippingStatus == 'completed').length,
        'pendingOrders': allOrders.where((o) => o.shippingStatus == 'pending').length,
        'processingOrders': allOrders.where((o) => o.shippingStatus == 'processing').length,
        'shippedOrders': allOrders.where((o) => o.shippingStatus == 'shipped').length,
      };
    } catch (e) {
      print('Error getting income analytics: $e');
      return {};
    }
  }

  // Get recent orders (last 30 days)
  static Future<List<OrderModel>> getRecentOrders({int days = 30}) async {
    try {
      final cutoffDate = DateTime.now().subtract(Duration(days: days));
      final allOrders = await getAllOrders();
      
      return allOrders.where((order) => order.orderDate.isAfter(cutoffDate)).toList();
    } catch (e) {
      print('Error fetching recent orders: $e');
      return [];
    }
  }

  // Get top performing products
  static Future<List<Map<String, dynamic>>> getTopProducts() async {
    try {
      final allOrders = await getAllOrders();
      Map<String, Map<String, dynamic>> productStats = {};
      
      for (final order in allOrders) {
        for (final item in order.orderItems) {
          final productName = item.itemName;
          
          if (!productStats.containsKey(productName)) {
            productStats[productName] = {
              'name': productName,
              'totalQuantity': 0,
              'totalRevenue': 0.0,
              'orderCount': 0,
            };
          }
          
          productStats[productName]!['totalQuantity'] += item.quantity;
          productStats[productName]!['totalRevenue'] += (item.quantity * item.price);
          productStats[productName]!['orderCount'] += 1;
        }
      }
      
      final sortedProducts = productStats.values.toList()
        ..sort((a, b) => (b['totalRevenue'] as double).compareTo(a['totalRevenue'] as double));
      
      return sortedProducts.take(10).toList();
    } catch (e) {
      print('Error getting top products: $e');
      return [];
    }
  }

  // Update order status
  static Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      if (newStatus == 'completed') {
        // Move to completed_orders collection
        final orderDoc = await _firestore.collection('orders').doc(orderId).get();
        if (orderDoc.exists) {
          final orderData = orderDoc.data()!;
          orderData['shippingStatus'] = newStatus;
          orderData['completedAt'] = FieldValue.serverTimestamp();
          
          await _firestore.collection('completed_orders').doc(orderId).set(orderData);
          await _firestore.collection('orders').doc(orderId).delete();
        }
      } else {
        // Update in orders collection
        await _firestore.collection('orders').doc(orderId).update({
          'shippingStatus': newStatus,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('Error updating order status: $e');
      throw e;
    }
  }

  // Delete order
  static Future<void> deleteOrder(String orderId) async {
    try {
      // Try to delete from both collections
      await _firestore.collection('orders').doc(orderId).delete();
      await _firestore.collection('completed_orders').doc(orderId).delete();
    } catch (e) {
      print('Error deleting order: $e');
      throw e;
    }
  }
}
