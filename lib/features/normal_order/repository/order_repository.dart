import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/normal_order_model.dart';

class OrderRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get all orders as a stream
  Stream<List<NormalOrder>> getOrdersStream() {
    return _firestore
        .collection('orders')
        .snapshots()
        .map((snapshot) {
      print('📊 Total orders found: ${snapshot.docs.length}');
      return snapshot.docs
          .map((doc) {
            print('📄 Processing order: ${doc.id}');
            print('📄 Order data: ${doc.data()}');
            return NormalOrder.fromFirestore(doc);
          })
          .toList();
    });
  }

  /// Get pending orders only
  Stream<List<NormalOrder>> getPendingOrdersStream() {
    return _firestore
        .collection('orders')
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) {
      print('📊 Total pending orders in Firestore: ${snapshot.docs.length}');
      final orders = snapshot.docs
          .map((doc) {
            print('📄 Order ID: ${doc.id}');
            print('📄 Order data: ${doc.data()}');
            try {
              return NormalOrder.fromFirestore(doc);
            } catch (e) {
              print('❌ Error parsing order ${doc.id}: $e');
              return null;
            }
          })
          .whereType<NormalOrder>()
          .toList();
      
      print('✅ Successfully parsed ${orders.length} pending orders');
      return orders;
    });
  }

  /// Get orders by status
  Stream<List<NormalOrder>> getOrdersByStatus(String status) {
    return _firestore
        .collection('orders')
        .where('status', isEqualTo: status)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => NormalOrder.fromFirestore(doc))
          .toList();
    });
  }

  /// Update order status
  Future<void> updateOrderStatus(String orderId, String status) async {
    await _firestore
        .collection('orders')
        .doc(orderId)
        .update({'status': status});
  }

  /// Assign delivery boy to order
  Future<void> assignDeliveryBoy(String orderId, String deliveryBoyName) async {
    await _firestore
        .collection('orders')
        .doc(orderId)
        .update({'deliveryBoyName': deliveryBoyName});
  }

  /// Get single order
  Future<NormalOrder?> getOrderById(String orderId) async {
    final doc = await _firestore
        .collection('orders')
        .doc(orderId)
        .get();
    
    if (doc.exists) {
      return NormalOrder.fromFirestore(doc);
    }
    return null;
  }

  /// Delete order
  Future<void> deleteOrder(String orderId) async {
    await _firestore
        .collection('orders')
        .doc(orderId)
        .delete();
  }
}