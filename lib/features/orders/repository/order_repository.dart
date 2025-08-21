import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../model/order_model.dart';

class OrderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseStorage _storage = FirebaseStorage.instance;
  
  static const String completedCollectionName = 'completed_orders';
  static const String ordersCollectionName = 'orders';

  // Get all orders stream (focusing on completed_orders for now)
  Stream<List<OrderModel>> getOrdersStream() {
    return _firestore
        .collection(completedCollectionName)
        .snapshots()
        .map((snapshot) {
          print('📋 Found ${snapshot.docs.length} documents in completed_orders');
          final orders = snapshot.docs.map((doc) {
            try {
              print('📄 Processing order: ${doc.id}');
              print('📄 Order data: ${doc.data()}');
              return OrderModel.fromFirestore(doc);
            } catch (e) {
              print('❌ Error parsing order ${doc.id}: $e');
              return null;
            }
          }).whereType<OrderModel>().toList();
          
          print('✅ Successfully parsed ${orders.length} orders');
          orders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
          return orders;
        });
  }

  // Get orders by status stream (simplified for completed_orders)
  Stream<List<OrderModel>> getOrdersByStatusStream(String status) {
    // Since we're working with completed_orders, all orders are essentially "completed"
    // But let's filter based on what the user is looking for
    return _firestore
        .collection(completedCollectionName)
        .snapshots()
        .map((snapshot) {
          print('🔍 Filtering for status: $status from ${snapshot.docs.length} completed orders');
          final orders = snapshot.docs.map((doc) {
            try {
              return OrderModel.fromFirestore(doc);
            } catch (e) {
              print('❌ Error parsing order ${doc.id}: $e');
              return null;
            }
          }).whereType<OrderModel>().toList();
          
          // Filter by status if not "all" or "completed"
          List<OrderModel> filteredOrders;
          if (status == 'completed' || status == 'delivered') {
            // All orders in completed_orders are completed
            filteredOrders = orders;
          } else {
            // For other statuses, filter by shippingStatus field
            filteredOrders = orders.where((order) => 
              order.shippingStatus.toLowerCase() == status.toLowerCase()
            ).toList();
          }
          
          print('✅ Found ${filteredOrders.length} orders with status: $status');
          filteredOrders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
          return filteredOrders;
        });
  }

  // Get single order
  Future<OrderModel?> getOrder(String orderId) async {
    try {
      // Try completed orders first
      final completedDoc = await _firestore.collection(completedCollectionName).doc(orderId).get();
      if (completedDoc.exists) {
        return OrderModel.fromFirestore(completedDoc);
      }
      
      // Try regular orders
      final orderDoc = await _firestore.collection(ordersCollectionName).doc(orderId).get();
      if (orderDoc.exists) {
        return OrderModel.fromFirestore(orderDoc);
      }
      
      return null;
    } catch (e) {
      print('Error getting order: $e');
      return null;
    }
  }

  // Search orders by customer name or phone
  Stream<List<OrderModel>> searchOrders(String query) {
    if (query.isEmpty) {
      return getOrdersStream();
    }

    return _firestore
        .collection(completedCollectionName)
        .snapshots()
        .map((snapshot) {
          print('🔍 Searching for: "$query" in ${snapshot.docs.length} completed orders');
          final orders = snapshot.docs.map((doc) {
            try {
              return OrderModel.fromFirestore(doc);
            } catch (e) {
              print('❌ Error parsing order ${doc.id}: $e');
              return null;
            }
          }).whereType<OrderModel>().toList();
          
          // Filter by search query
          final filteredOrders = orders
              .where((order) =>
                  order.customerName.toLowerCase().contains(query.toLowerCase()) ||
                  order.phone.contains(query) ||
                  order.orderId.toLowerCase().contains(query.toLowerCase()))
              .toList();
          
          print('✅ Found ${filteredOrders.length} orders matching: "$query"');
          filteredOrders.sort((a, b) => b.orderDate.compareTo(a.orderDate));
          return filteredOrders;
        });
  }

  // Create new order
  Future<String?> createOrder(OrderModel order) async {
    try {
      final docRef = await _firestore.collection(ordersCollectionName).add(order.toMap());
      return docRef.id;
    } catch (e) {
      print('Error creating order: $e');
      return null;
    }
  }

  // Update order (tries both collections)
  Future<bool> updateOrder(OrderModel order) async {
    try {
      // Try to find the order in completed orders first
      final completedDoc = await _firestore.collection(completedCollectionName).doc(order.orderId).get();
      if (completedDoc.exists) {
        await _firestore
            .collection(completedCollectionName)
            .doc(order.orderId)
            .update(order.toMap());
        return true;
      }
      
      // Try regular orders
      await _firestore
          .collection(ordersCollectionName)
          .doc(order.orderId)
          .update(order.toMap());
      return true;
    } catch (e) {
      print('Error updating order: $e');
      return false;
    }
  }

  // Update order status (tries both collections)
  Future<bool> updateOrderStatus(String orderId, String status) async {
    try {
      // Try to find the order in completed orders first
      final completedDoc = await _firestore.collection(completedCollectionName).doc(orderId).get();
      if (completedDoc.exists) {
        await _firestore
            .collection(completedCollectionName)
            .doc(orderId)
            .update({'shippingStatus': status});
        return true;
      }
      
      // Try regular orders
      await _firestore
          .collection(ordersCollectionName)
          .doc(orderId)
          .update({'status': status});
      return true;
    } catch (e) {
      print('Error updating order status: $e');
      return false;
    }
  }

  // Delete order (tries both collections)
  Future<bool> deleteOrder(String orderId) async {
    try {
      // Try to delete from completed orders first
      final completedDoc = await _firestore.collection(completedCollectionName).doc(orderId).get();
      if (completedDoc.exists) {
        await _firestore.collection(completedCollectionName).doc(orderId).delete();
        return true;
      }
      
      // Try regular orders
      await _firestore.collection(ordersCollectionName).doc(orderId).delete();
      return true;
    } catch (e) {
      print('Error deleting order: $e');
      return false;
    }
  }

  // Get orders count by status
  Future<Map<String, int>> getOrdersCountByStatus() async {
    try {
      final Map<String, int> statusCounts = {};
      
      // Get from completed orders
      final completedSnapshot = await _firestore.collection(completedCollectionName).get();
      for (final doc in completedSnapshot.docs) {
        final status = doc.data()['shippingStatus'] as String? ?? 'unknown';
        statusCounts[status] = (statusCounts[status] ?? 0) + 1;
      }
      
      // Get from regular orders
      final ordersSnapshot = await _firestore.collection(ordersCollectionName).get();
      for (final doc in ordersSnapshot.docs) {
        final status = doc.data()['status'] as String? ?? 'unknown';
        statusCounts[status] = (statusCounts[status] ?? 0) + 1;
      }

      return statusCounts;
    } catch (e) {
      print('Error getting orders count: $e');
      return {};
    }
  }

  // Download invoice from Firebase Storage
  Future<String?> downloadInvoice(String invoiceUrl) async {
    try {
      final ref = _storage.refFromURL(invoiceUrl);
      final bytes = await ref.getData();
      return String.fromCharCodes(bytes!);
    } catch (e) {
      print('Error downloading invoice: $e');
      return null;
    }
  }

  // Get total revenue
  Future<double> getTotalRevenue() async {
    try {
      double total = 0.0;
      
      // Get from completed orders
      final completedSnapshot = await _firestore
          .collection(completedCollectionName)
          .where('shippingStatus', whereIn: ['completed', 'delivered'])
          .get();
      for (final doc in completedSnapshot.docs) {
        final amount = doc.data()['totalAmount'] as num? ?? 0;
        total += amount.toDouble();
      }
      
      // Get from regular orders
      final ordersSnapshot = await _firestore
          .collection(ordersCollectionName)
          .where('status', whereIn: ['completed', 'delivered'])
          .get();
      for (final doc in ordersSnapshot.docs) {
        final amount = doc.data()['totalAmount'] ?? doc.data()['total'] ?? doc.data()['amount'] ?? 0;
        total += (amount as num).toDouble();
      }

      return total;
    } catch (e) {
      print('Error calculating total revenue: $e');
      return 0.0;
    }
  }

  // Get orders for date range
  Stream<List<OrderModel>> getOrdersForDateRange(DateTime startDate, DateTime endDate) {
    return Stream.fromFuture(_getOrdersForDateRangeFromBothCollections(startDate, endDate));
  }

  // Get orders for date range from both collections
  Future<List<OrderModel>> _getOrdersForDateRangeFromBothCollections(DateTime startDate, DateTime endDate) async {
    final List<OrderModel> allOrders = [];

    try {
      // Get from completed orders
      final completedSnapshot = await _firestore
          .collection(completedCollectionName)
          .where('orderDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('orderDate', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();
      final completedOrders = completedSnapshot.docs
          .map((doc) => OrderModel.fromFirestore(doc))
          .toList();
      allOrders.addAll(completedOrders);

      // Get from regular orders
      final ordersSnapshot = await _firestore
          .collection(ordersCollectionName)
          .where('orderDate', isGreaterThanOrEqualTo: Timestamp.fromDate(startDate))
          .where('orderDate', isLessThanOrEqualTo: Timestamp.fromDate(endDate))
          .get();
      final regularOrders = ordersSnapshot.docs
          .map((doc) => OrderModel.fromFirestore(doc))
          .toList();
      allOrders.addAll(regularOrders);

      // Remove duplicates and sort
      final uniqueOrders = <String, OrderModel>{};
      for (final order in allOrders) {
        uniqueOrders[order.orderId] = order;
      }

      final result = uniqueOrders.values.toList()
        ..sort((a, b) => b.orderDate.compareTo(a.orderDate));
      
      return result;
    } catch (e) {
      print('Error fetching orders for date range: $e');
      return [];
    }
  }
}
