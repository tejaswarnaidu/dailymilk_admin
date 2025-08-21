import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../model/order_model.dart';
import '../repository/order_repository.dart';

// Repository provider
final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository();
});

// All orders stream provider
final ordersStreamProvider = StreamProvider<List<OrderModel>>((ref) {
  final repository = ref.watch(orderRepositoryProvider);
  return repository.getOrdersStream();
});

// Orders by status stream provider
final ordersByStatusStreamProvider = StreamProvider.family<List<OrderModel>, String>((ref, status) {
  final repository = ref.watch(orderRepositoryProvider);
  return repository.getOrdersByStatusStream(status);
});

// Search orders stream provider
final searchOrdersStreamProvider = StreamProvider.family<List<OrderModel>, String>((ref, query) {
  final repository = ref.watch(orderRepositoryProvider);
  return repository.searchOrders(query);
});

// Single order provider
final orderProvider = FutureProvider.family<OrderModel?, String>((ref, orderId) {
  final repository = ref.watch(orderRepositoryProvider);
  return repository.getOrder(orderId);
});

// Orders count by status provider
final ordersCountByStatusProvider = FutureProvider<Map<String, int>>((ref) {
  final repository = ref.watch(orderRepositoryProvider);
  return repository.getOrdersCountByStatus();
});

// Total revenue provider
final totalRevenueProvider = FutureProvider<double>((ref) {
  final repository = ref.watch(orderRepositoryProvider);
  return repository.getTotalRevenue();
});

// Orders for date range provider
final ordersForDateRangeProvider = StreamProvider.family<List<OrderModel>, Map<String, DateTime>>((ref, dateRange) {
  final repository = ref.watch(orderRepositoryProvider);
  return repository.getOrdersForDateRange(dateRange['start']!, dateRange['end']!);
});

// Order form state provider
class OrderFormState {
  final String customerName;
  final String customerEmail;
  final String customerAddress;
  final String phone;
  final List<OrderItem> orderItems;
  final String shippingStatus;
  final bool isLoading;
  final String? error;

  OrderFormState({
    this.customerName = '',
    this.customerEmail = '',
    this.customerAddress = '',
    this.phone = '',
    this.orderItems = const [],
    this.shippingStatus = 'pending',
    this.isLoading = false,
    this.error,
  });

  OrderFormState copyWith({
    String? customerName,
    String? customerEmail,
    String? customerAddress,
    String? phone,
    List<OrderItem>? orderItems,
    String? shippingStatus,
    bool? isLoading,
    String? error,
  }) {
    return OrderFormState(
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerAddress: customerAddress ?? this.customerAddress,
      phone: phone ?? this.phone,
      orderItems: orderItems ?? this.orderItems,
      shippingStatus: shippingStatus ?? this.shippingStatus,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }

  double get totalAmount {
    return orderItems.fold(0.0, (sum, item) => sum + item.totalPrice);
  }
}

class OrderFormNotifier extends StateNotifier<OrderFormState> {
  OrderFormNotifier(this._repository) : super(OrderFormState());

  final OrderRepository _repository;

  void updateCustomerName(String name) {
    state = state.copyWith(customerName: name, error: null);
  }

  void updateCustomerAddress(String address) {
    state = state.copyWith(customerAddress: address, error: null);
  }

  void updatePhone(String phone) {
    state = state.copyWith(phone: phone, error: null);
  }

  void updateShippingStatus(String status) {
    state = state.copyWith(shippingStatus: status, error: null);
  }

  void addOrderItem(OrderItem item) {
    final updatedItems = [...state.orderItems, item];
    state = state.copyWith(orderItems: updatedItems, error: null);
  }

  void removeOrderItem(int index) {
    if (index >= 0 && index < state.orderItems.length) {
      final updatedItems = [...state.orderItems];
      updatedItems.removeAt(index);
      state = state.copyWith(orderItems: updatedItems, error: null);
    }
  }

  void updateOrderItem(int index, OrderItem item) {
    if (index >= 0 && index < state.orderItems.length) {
      final updatedItems = [...state.orderItems];
      updatedItems[index] = item;
      state = state.copyWith(orderItems: updatedItems, error: null);
    }
  }

  void clearForm() {
    state = OrderFormState();
  }

  void loadOrder(OrderModel order) {
    state = OrderFormState(
      customerName: order.customerName,
      customerAddress: order.customerAddress,
      phone: order.phone,
      orderItems: order.orderItems,
      shippingStatus: order.shippingStatus,
    );
  }

  Future<String?> createOrder() async {
    if (!_validateForm()) return null;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final order = OrderModel(
        orderId: '', // Will be set by Firestore
        customerName: state.customerName,
        customerEmail: state.customerEmail ?? 'customer@example.com',
        customerAddress: state.customerAddress,
        phone: state.phone,
        orderItems: state.orderItems,
        totalAmount: state.totalAmount,
        shippingStatus: state.shippingStatus,
        paymentStatus: 'pending',
        orderDate: DateTime.now(),
      );

      final orderId = await _repository.createOrder(order);
      
      if (orderId != null) {
        clearForm();
        state = state.copyWith(isLoading: false);
        return orderId;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to create order',
        );
        return null;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error creating order: $e',
      );
      return null;
    }
  }

  Future<bool> updateOrder(String orderId) async {
    if (!_validateForm()) return false;

    state = state.copyWith(isLoading: true, error: null);

    try {
      final order = OrderModel(
        orderId: orderId,
        customerName: state.customerName,
        customerEmail: state.customerEmail ?? 'customer@example.com',
        customerAddress: state.customerAddress,
        phone: state.phone,
        orderItems: state.orderItems,
        totalAmount: state.totalAmount,
        shippingStatus: state.shippingStatus,
        paymentStatus: 'pending',
        orderDate: DateTime.now(), // This should ideally preserve the original date
      );

      final success = await _repository.updateOrder(order);
      
      if (success) {
        state = state.copyWith(isLoading: false);
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Failed to update order',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Error updating order: $e',
      );
      return false;
    }
  }

  bool _validateForm() {
    if (state.customerName.trim().isEmpty) {
      state = state.copyWith(error: 'Customer name is required');
      return false;
    }
    if (state.customerAddress.trim().isEmpty) {
      state = state.copyWith(error: 'Customer address is required');
      return false;
    }
    if (state.phone.trim().isEmpty) {
      state = state.copyWith(error: 'Phone number is required');
      return false;
    }
    if (state.orderItems.isEmpty) {
      state = state.copyWith(error: 'At least one order item is required');
      return false;
    }
    return true;
  }
}

final orderFormProvider = StateNotifierProvider<OrderFormNotifier, OrderFormState>((ref) {
  final repository = ref.watch(orderRepositoryProvider);
  return OrderFormNotifier(repository);
});

// Order actions provider
class OrderActionsNotifier extends StateNotifier<AsyncValue<void>> {
  OrderActionsNotifier(this._repository) : super(const AsyncValue.data(null));

  final OrderRepository _repository;

  Future<void> updateOrderStatus(String orderId, String status) async {
    state = const AsyncValue.loading();
    try {
      final success = await _repository.updateOrderStatus(orderId, status);
      if (success) {
        state = const AsyncValue.data(null);
      } else {
        state = AsyncValue.error('Failed to update order status', StackTrace.current);
      }
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }

  Future<void> deleteOrder(String orderId) async {
    state = const AsyncValue.loading();
    try {
      final success = await _repository.deleteOrder(orderId);
      if (success) {
        state = const AsyncValue.data(null);
      } else {
        state = AsyncValue.error('Failed to delete order', StackTrace.current);
      }
    } catch (e, stackTrace) {
      state = AsyncValue.error(e, stackTrace);
    }
  }
}

final orderActionsProvider = StateNotifierProvider<OrderActionsNotifier, AsyncValue<void>>((ref) {
  final repository = ref.watch(orderRepositoryProvider);
  return OrderActionsNotifier(repository);
});




