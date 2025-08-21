import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repository/product_repository.dart';
import '../model/product_model.dart';

// Repository Provider
final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return ProductRepository();
});

// Stream Provider for Products
final productListProvider = StreamProvider<List<ProductModel>>((ref) {
  return ref.watch(productRepositoryProvider).getProducts();
});
