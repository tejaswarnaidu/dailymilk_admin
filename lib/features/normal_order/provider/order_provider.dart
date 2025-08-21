import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/order_repository.dart';
import '../model/normal_order_model.dart';

// Repository Provider
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository();
});

// Pending Orders Stream Provider
final pendingOrderListProvider = StreamProvider<List<NormalOrder>>((ref) {
  final repository = ref.read(orderRepositoryProvider);
  return repository.getPendingOrdersStream();
});

// All Orders Stream Provider
final allOrderListProvider = StreamProvider<List<NormalOrder>>((ref) {
  final repository = ref.read(orderRepositoryProvider);
  return repository.getOrdersStream();
});

// Orders by Status Provider
final ordersByStatusProvider = StreamProvider.family<List<NormalOrder>, String>((ref, status) {
  final repository = ref.read(orderRepositoryProvider);
  return repository.getOrdersByStatus(status);
});

// Order Actions Provider
final orderActionsProvider = Provider<OrderActions>((ref) {
  final repository = ref.read(orderRepositoryProvider);
  return OrderActions(repository);
});

// Single Order Provider
final singleOrderProvider = FutureProvider.family<NormalOrder?, String>((ref, orderId) {
  final repository = ref.read(orderRepositoryProvider);
  return repository.getOrderById(orderId);
});

/// OrderActions class that handles all order-related actions
class OrderActions {
  final OrderRepository _repository;

  OrderActions(this._repository);

  /// Accept an order (change status to accepted)
  Future<void> acceptOrder(String orderId) async {
    try {
      await _repository.updateOrderStatus(orderId, 'accepted');
      print('✅ Order $orderId accepted successfully');
    } catch (e) {
      print('❌ Error accepting order $orderId: $e');
      rethrow;
    }
  }

  /// Reject an order (change status to rejected)
  Future<void> rejectOrder(String orderId) async {
    try {
      await _repository.updateOrderStatus(orderId, 'rejected');
      print('✅ Order $orderId rejected successfully');
    } catch (e) {
      print('❌ Error rejecting order $orderId: $e');
      rethrow;
    }
  }

  /// Assign delivery boy to an order
  Future<void> assignDeliveryBoy(String orderId, String deliveryBoyName) async {
    try {
      await _repository.assignDeliveryBoy(orderId, deliveryBoyName);
      await _repository.updateOrderStatus(orderId, 'assigned');
      print('✅ Delivery boy $deliveryBoyName assigned to order $orderId');
    } catch (e) {
      print('❌ Error assigning delivery boy to order $orderId: $e');
      rethrow;
    }
  }

  /// Update order status
  Future<void> updateOrderStatus(String orderId, String status) async {
    try {
      await _repository.updateOrderStatus(orderId, status);
      print('✅ Order $orderId status updated to $status');
    } catch (e) {
      print('❌ Error updating order $orderId status: $e');
      rethrow;
    }
  }

  /// Mark order as processing
  Future<void> markAsProcessing(String orderId) async {
    await updateOrderStatus(orderId, 'processing');
  }

  /// Mark order as ready for delivery
  Future<void> markAsReadyForDelivery(String orderId) async {
    await updateOrderStatus(orderId, 'ready_for_delivery');
  }

  /// Mark order as out for delivery
  Future<void> markAsOutForDelivery(String orderId) async {
    await updateOrderStatus(orderId, 'out_for_delivery');
  }

  /// Mark order as delivered
  Future<void> markAsDelivered(String orderId) async {
    await updateOrderStatus(orderId, 'delivered');
  }

  /// Cancel an order
  Future<void> cancelOrder(String orderId) async {
    await updateOrderStatus(orderId, 'cancelled');
  }

  /// Delete an order
  Future<void> deleteOrder(String orderId) async {
    try {
      await _repository.deleteOrder(orderId);
      print('✅ Order $orderId deleted successfully');
    } catch (e) {
      print('❌ Error deleting order $orderId: $e');
      rethrow;
    }
  }

  /// Get order by ID
  Future<NormalOrder?> getOrderById(String orderId) async {
    try {
      return await _repository.getOrderById(orderId);
    } catch (e) {
      print('❌ Error getting order $orderId: $e');
      rethrow;
    }
  }
}