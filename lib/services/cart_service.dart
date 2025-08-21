import 'package:cloud_firestore/cloud_firestore.dart';
import '../features/product/model/enhanced_product_model.dart';

class CartItem {
  final String productId;
  final String productName;
  final String imageUrl;
  final double price;
  final int quantity;
  final DateTime addedAt;

  CartItem({
    required this.productId,
    required this.productName,
    required this.imageUrl,
    required this.price,
    required this.quantity,
    required this.addedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'productId': productId,
      'productName': productName,
      'imageUrl': imageUrl,
      'price': price,
      'quantity': quantity,
      'addedAt': addedAt.toIso8601String(),
    };
  }

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      productId: map['productId'] ?? '',
      productName: map['productName'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      price: (map['price'] ?? 0).toDouble(),
      quantity: map['quantity'] ?? 1,
      addedAt: DateTime.parse(map['addedAt'] ?? DateTime.now().toIso8601String()),
    );
  }

  double get totalPrice => price * quantity;

  CartItem copyWith({
    String? productId,
    String? productName,
    String? imageUrl,
    double? price,
    int? quantity,
    DateTime? addedAt,
  }) {
    return CartItem(
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      addedAt: addedAt ?? this.addedAt,
    );
  }
}

class CartService {
  static final CartService _instance = CartService._internal();
  factory CartService() => _instance;
  CartService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final List<CartItem> _cartItems = [];

  List<CartItem> get cartItems => List.unmodifiable(_cartItems);
  int get itemCount => _cartItems.length;
  double get totalAmount => _cartItems.fold(0, (sum, item) => sum + item.totalPrice);

  // Add product to cart
  Future<bool> addToCart(EnhancedProductModel product, {int quantity = 1}) async {
    try {
      if (!product.isAvailable || product.stockQuantity < quantity) {
        print('❌ Cannot add to cart: Product unavailable or insufficient stock');
        return false;
      }

      // Check if item already exists in cart
      final existingIndex = _cartItems.indexWhere(
        (item) => item.productId == product.id,
      );

      if (existingIndex != -1) {
        // Update quantity if item exists
        final existingItem = _cartItems[existingIndex];
        final newQuantity = existingItem.quantity + quantity;
        
        if (newQuantity <= product.stockQuantity) {
          _cartItems[existingIndex] = existingItem.copyWith(quantity: newQuantity);
          print('✅ Updated cart item quantity: ${product.name} x$newQuantity');
        } else {
          print('❌ Cannot add more: Exceeds available stock');
          return false;
        }
      } else {
        // Add new item to cart
        final cartItem = CartItem(
          productId: product.id,
          productName: product.name,
          imageUrl: product.imageUrl,
          price: product.effectivePrice,
          quantity: quantity,
          addedAt: DateTime.now(),
        );
        _cartItems.add(cartItem);
        print('✅ Added to cart: ${product.name} x$quantity');
      }

      // Save cart to local storage or Firestore for persistence
      await _saveCartToFirestore();
      return true;
    } catch (e) {
      print('❌ Error adding to cart: $e');
      return false;
    }
  }

  // Remove item from cart
  Future<bool> removeFromCart(String productId) async {
    try {
      _cartItems.removeWhere((item) => item.productId == productId);
      await _saveCartToFirestore();
      print('✅ Removed from cart: $productId');
      return true;
    } catch (e) {
      print('❌ Error removing from cart: $e');
      return false;
    }
  }

  // Update cart item quantity
  Future<bool> updateQuantity(String productId, int quantity) async {
    try {
      if (quantity <= 0) {
        return removeFromCart(productId);
      }

      final index = _cartItems.indexWhere((item) => item.productId == productId);
      if (index != -1) {
        _cartItems[index] = _cartItems[index].copyWith(quantity: quantity);
        await _saveCartToFirestore();
        print('✅ Updated cart quantity: $productId x$quantity');
        return true;
      }
      return false;
    } catch (e) {
      print('❌ Error updating cart quantity: $e');
      return false;
    }
  }

  // Clear entire cart
  Future<void> clearCart() async {
    try {
      _cartItems.clear();
      await _saveCartToFirestore();
      print('✅ Cart cleared');
    } catch (e) {
      print('❌ Error clearing cart: $e');
    }
  }

  // Save cart to Firestore for persistence (admin session)
  Future<void> _saveCartToFirestore() async {
    try {
      final cartData = {
        'items': _cartItems.map((item) => item.toMap()).toList(),
        'itemCount': itemCount,
        'totalAmount': totalAmount,
        'lastUpdated': FieldValue.serverTimestamp(),
      };

      await _firestore
          .collection('admin_cart')
          .doc('current_session')
          .set(cartData, SetOptions(merge: true));
    } catch (e) {
      print('⚠️ Warning: Could not save cart to Firestore: $e');
      // Don't throw error as local cart still works
    }
  }

  // Load cart from Firestore
  Future<void> loadCartFromFirestore() async {
    try {
      final doc = await _firestore
          .collection('admin_cart')
          .doc('current_session')
          .get();

      if (doc.exists) {
        final data = doc.data()!;
        final itemsData = data['items'] as List<dynamic>? ?? [];
        
        _cartItems.clear();
        _cartItems.addAll(
          itemsData.map((item) => CartItem.fromMap(item as Map<String, dynamic>)),
        );
        
        print('✅ Cart loaded from Firestore: ${_cartItems.length} items');
      }
    } catch (e) {
      print('⚠️ Warning: Could not load cart from Firestore: $e');
    }
  }

  // Get cart summary for display
  Map<String, dynamic> getCartSummary() {
    return {
      'itemCount': itemCount,
      'totalAmount': totalAmount,
      'items': cartItems.map((item) => {
        'name': item.productName,
        'quantity': item.quantity,
        'price': item.price,
        'total': item.totalPrice,
      }).toList(),
    };
  }

  // Checkout cart (simulate order creation)
  Future<Map<String, dynamic>> checkout() async {
    try {
      if (_cartItems.isEmpty) {
        return {'success': false, 'message': 'Cart is empty'};
      }

      // Create order document (simplified for admin testing)
      final orderData = {
        'items': _cartItems.map((item) => item.toMap()).toList(),
        'totalAmount': totalAmount,
        'itemCount': itemCount,
        'orderDate': FieldValue.serverTimestamp(),
        'status': 'pending',
        'orderType': 'admin_test',
      };

      final orderRef = await _firestore.collection('test_orders').add(orderData);
      
      // Clear cart after successful order
      await clearCart();

      print('✅ Test order created: ${orderRef.id}');
      return {
        'success': true,
        'orderId': orderRef.id,
        'message': 'Test order created successfully',
      };
    } catch (e) {
      print('❌ Checkout error: $e');
      return {'success': false, 'message': 'Checkout failed: $e'};
    }
  }
}