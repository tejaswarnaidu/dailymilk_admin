import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Model for a product attribute
class ProductAttribute {
  final String productTitle;
  final String productType;
  final String price;
  final String subscriptionPrice;
  final String discount;
  final bool subscriptionRequired;
  final bool inStock;

  ProductAttribute({
    required this.productTitle,
    required this.productType,
    required this.price,
    required this.subscriptionPrice,
    required this.discount,
    required this.subscriptionRequired,
    required this.inStock,
  });
}

/// Notifier for managing list of product attributes
class ProductAttributeNotifier extends StateNotifier<List<ProductAttribute>> {
  ProductAttributeNotifier() : super([]);

  void addAttribute(ProductAttribute attribute) {
    state = [...state, attribute];
  }

  void removeAttribute(int index) {
    final newList = [...state]..removeAt(index);
    state = newList;
  }

  void updateAttribute(int index, ProductAttribute updated) {
    final newList = [...state];
    newList[index] = updated;
    state = newList;
  }

  void clearAll() {
    state = [];
  }
}

/// Provider for accessing the state
final productAttributeProvider =
StateNotifierProvider<ProductAttributeNotifier, List<ProductAttribute>>(
        (ref) => ProductAttributeNotifier());
