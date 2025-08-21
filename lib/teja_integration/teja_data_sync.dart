import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../features/product/model/enhanced_product_model.dart';

class TejaDataSync {
  static final TejaDataSync _instance = TejaDataSync._internal();
  factory TejaDataSync() => _instance;
  TejaDataSync._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Stream controllers for real-time updates
  final _productsController =
      StreamController<List<EnhancedProductModel>>.broadcast();
  final _categoriesController =
      StreamController<List<Map<String, dynamic>>>.broadcast();
  final _dealsController =
      StreamController<List<EnhancedProductModel>>.broadcast();

  // Stream subscriptions
  StreamSubscription<QuerySnapshot>? _productsSubscription;
  StreamSubscription<QuerySnapshot>? _categoriesSubscription;
  StreamSubscription<QuerySnapshot>? _dealsSubscription;

  bool _isInitialized = false;

  // Public streams for Teja app to listen to
  Stream<List<EnhancedProductModel>> get productsStream =>
      _productsController.stream;
  Stream<List<Map<String, dynamic>>> get categoriesStream =>
      _categoriesController.stream;
  Stream<List<EnhancedProductModel>> get dealsStream => _dealsController.stream;

  /// Initialize real-time sync
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      print('🚀 Initializing Teja Data Sync...');

      // Setup real-time listeners
      await _setupProductsListener();
      await _setupCategoriesListener();
      await _setupDealsListener();

      _isInitialized = true;
      print('✅ Teja Data Sync initialized successfully');
      return true;
    } catch (e) {
      print('❌ Failed to initialize Teja Data Sync: $e');
      return false;
    }
  }

  /// Setup real-time products listener
  Future<void> _setupProductsListener() async {
    _productsSubscription = _firestore
        .collection('products')
        .where('imageUrl', isNotEqualTo: '')
        .snapshots()
        .listen(
          (snapshot) {
            try {
              final products = snapshot.docs.map((doc) {
                final data = doc.data();
                data['id'] = doc.id;
                return EnhancedProductModel.fromMap(data);
              }).toList();

              // Sort by updated time
              products.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

              _productsController.add(products);
              print(
                '📱 Products updated for Teja: ${products.length} products',
              );
            } catch (e) {
              print('❌ Error processing products update: $e');
            }
          },
          onError: (error) {
            print('❌ Products stream error: $error');
          },
        );
  }

  /// Setup real-time categories listener
  Future<void> _setupCategoriesListener() async {
    _categoriesSubscription = _firestore
        .collection('products')
        .snapshots()
        .listen(
          (snapshot) {
            try {
              // Extract unique categories with sample images
              Map<String, Map<String, dynamic>> categoryMap = {};

              for (final doc in snapshot.docs) {
                final data = doc.data();
                final category = data['category']?.toString() ?? 'Other';
                final imageUrl = data['imageUrl']?.toString() ?? '';

                if (category.isNotEmpty && imageUrl.isNotEmpty) {
                  if (!categoryMap.containsKey(category)) {
                    categoryMap[category] = {
                      'id': category.toLowerCase().replaceAll(' ', '_'),
                      'name': category,
                      'displayName': _formatCategoryName(category),
                      'imageUrl': imageUrl,
                      'productCount': 0,
                      'isActive': true,
                    };
                  }
                  categoryMap[category]!['productCount'] =
                      (categoryMap[category]!['productCount'] as int) + 1;
                }
              }

              final categories = categoryMap.values.toList();

              // Sort categories by product count
              categories.sort(
                (a, b) => (b['productCount'] as int).compareTo(
                  a['productCount'] as int,
                ),
              );

              _categoriesController.add(categories);
              print(
                '📂 Categories updated for Teja: ${categories.length} categories',
              );
            } catch (e) {
              print('❌ Error processing categories update: $e');
            }
          },
          onError: (error) {
            print('❌ Categories stream error: $error');
          },
        );
  }

  /// Setup real-time deals listener
  Future<void> _setupDealsListener() async {
    _dealsSubscription = _firestore
        .collection('products')
        .where('isDealOfTheDay', isEqualTo: true)
        .snapshots()
        .listen(
          (snapshot) {
            try {
              final deals = snapshot.docs
                  .map((doc) {
                    final data = doc.data();
                    data['id'] = doc.id;
                    return EnhancedProductModel.fromMap(data);
                  })
                  .where(
                    (deal) => deal.isDealActive && deal.imageUrl.isNotEmpty,
                  )
                  .toList();

              // Sort by savings amount (highest first)
              deals.sort((a, b) => b.savingsAmount.compareTo(a.savingsAmount));

              _dealsController.add(deals);
              print('🔥 Deals updated for Teja: ${deals.length} active deals');
            } catch (e) {
              print('❌ Error processing deals update: $e');
            }
          },
          onError: (error) {
            print('❌ Deals stream error: $error');
          },
        );
  }

  /// Format category name for display
  String _formatCategoryName(String category) {
    return category
        .split(' ')
        .map(
          (word) => word.isEmpty
              ? ''
              : word[0].toUpperCase() + word.substring(1).toLowerCase(),
        )
        .join(' ');
  }

  /// Get all products (one-time fetch)
  Future<List<EnhancedProductModel>> getAllProducts() async {
    try {
      final snapshot = await _firestore
          .collection('products')
          .where('imageUrl', isNotEqualTo: '')
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return EnhancedProductModel.fromMap(data);
      }).toList();
    } catch (e) {
      print('❌ Error fetching all products: $e');
      return [];
    }
  }

  /// Get products by category
  Future<List<EnhancedProductModel>> getProductsByCategory(
    String category,
  ) async {
    try {
      final snapshot = await _firestore
          .collection('products')
          .where('category', isEqualTo: category)
          .where('imageUrl', isNotEqualTo: '')
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return EnhancedProductModel.fromMap(data);
      }).toList();
    } catch (e) {
      print('❌ Error fetching products by category: $e');
      return [];
    }
  }

  /// Get featured products
  Future<List<EnhancedProductModel>> getFeaturedProducts({
    int limit = 10,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('products')
          .where('imageUrl', isNotEqualTo: '')
          .orderBy('updatedAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return EnhancedProductModel.fromMap(data);
      }).toList();
    } catch (e) {
      print('❌ Error fetching featured products: $e');
      return [];
    }
  }

  /// Get active deals
  Future<List<EnhancedProductModel>> getActiveDeals() async {
    try {
      final snapshot = await _firestore
          .collection('products')
          .where('isDealOfTheDay', isEqualTo: true)
          .where('imageUrl', isNotEqualTo: '')
          .get();

      final deals = snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return EnhancedProductModel.fromMap(data);
          })
          .where((deal) => deal.isDealActive)
          .toList();

      // Sort by savings amount
      deals.sort((a, b) => b.savingsAmount.compareTo(a.savingsAmount));

      return deals;
    } catch (e) {
      print('❌ Error fetching active deals: $e');
      return [];
    }
  }

  /// Search products
  Future<List<EnhancedProductModel>> searchProducts(String query) async {
    try {
      if (query.isEmpty) return [];

      final snapshot = await _firestore
          .collection('products')
          .where('imageUrl', isNotEqualTo: '')
          .get();

      final searchQuery = query.toLowerCase();

      return snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return EnhancedProductModel.fromMap(data);
          })
          .where(
            (product) =>
                product.name.toLowerCase().contains(searchQuery) ||
                product.category.toLowerCase().contains(searchQuery) ||
                product.description.toLowerCase().contains(searchQuery),
          )
          .toList();
    } catch (e) {
      print('❌ Error searching products: $e');
      return [];
    }
  }

  /// Get product by ID
  Future<EnhancedProductModel?> getProductById(String productId) async {
    try {
      final doc = await _firestore.collection('products').doc(productId).get();

      if (doc.exists) {
        final data = doc.data()!;
        data['id'] = doc.id;
        return EnhancedProductModel.fromMap(data);
      }
      return null;
    } catch (e) {
      print('❌ Error fetching product by ID: $e');
      return null;
    }
  }

  /// Get app statistics for Teja home screen
  Future<Map<String, dynamic>> getAppStats() async {
    try {
      final productsSnapshot = await _firestore
          .collection('products')
          .where('imageUrl', isNotEqualTo: '')
          .get();

      final products = productsSnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return EnhancedProductModel.fromMap(data);
      }).toList();

      final activeDeals = products
          .where((p) => p.isDealOfTheDay && p.isDealActive)
          .length;
      final categories = products.map((p) => p.category).toSet().length;
      final totalProducts = products.length;
      final avgPrice = products.isNotEmpty
          ? products.map((p) => p.price).reduce((a, b) => a + b) /
                products.length
          : 0.0;

      return {
        'totalProducts': totalProducts,
        'activeDeals': activeDeals,
        'categories': categories,
        'averagePrice': avgPrice,
        'lastUpdated': DateTime.now().toIso8601String(),
      };
    } catch (e) {
      print('❌ Error fetching app stats: $e');
      return {
        'totalProducts': 0,
        'activeDeals': 0,
        'categories': 0,
        'averagePrice': 0.0,
        'error': e.toString(),
      };
    }
  }

  /// Get cart-related data (placeholder for future cart functionality)
  Future<Map<String, dynamic>> getCartData(String userId) async {
    try {
      // Placeholder for cart functionality
      return {
        'items': [],
        'totalItems': 0,
        'totalPrice': 0.0,
        'userId': userId,
      };
    } catch (e) {
      print('❌ Error fetching cart data: $e');
      return {
        'items': [],
        'totalItems': 0,
        'totalPrice': 0.0,
        'error': e.toString(),
      };
    }
  }

  /// Test connectivity to Firestore
  Future<bool> testConnection() async {
    try {
      await _firestore.collection('products').limit(1).get();
      print('✅ Teja Data Sync - Firestore connection successful');
      return true;
    } catch (e) {
      print('❌ Teja Data Sync - Firestore connection failed: $e');
      return false;
    }
  }

  /// Force refresh all data
  Future<void> refreshAllData() async {
    try {
      print('🔄 Force refreshing all Teja data...');

      // Manually trigger data refresh
      final products = await getAllProducts();
      _productsController.add(products);

      final deals = await getActiveDeals();
      _dealsController.add(deals);

      // Categories will be refreshed by the products update

      print('✅ All Teja data refreshed');
    } catch (e) {
      print('❌ Error refreshing Teja data: $e');
    }
  }

  /// Get connection status
  bool get isInitialized => _isInitialized;

  /// Dispose resources
  void dispose() {
    print('🧹 Disposing Teja Data Sync...');

    _productsSubscription?.cancel();
    _categoriesSubscription?.cancel();
    _dealsSubscription?.cancel();

    _productsController.close();
    _categoriesController.close();
    _dealsController.close();

    _isInitialized = false;

    print('✅ Teja Data Sync disposed');
  }

  /// Create sample deal products for testing
  Future<void> createSampleDeals() async {
    try {
      print('🎯 Creating sample deals for testing...');

      final products = await getAllProducts();
      if (products.isEmpty) {
        print('❌ No products available to create deals');
        return;
      }

      // Select first 3 products to make deals
      final productsToProcess = products.take(3).toList();
      for (int i = 0; i < productsToProcess.length; i++) {
        final product = productsToProcess[i];

        await _firestore.collection('products').doc(product.id).update({
          'isDealOfTheDay': true,
          'dealStartDate': DateTime.now().toIso8601String(),
          'dealEndDate': DateTime.now()
              .add(const Duration(days: 1))
              .toIso8601String(),
          'originalPrice': product.price * 1.3, // 30% discount
          'discountPercentage': 30,
          'updatedAt': DateTime.now().toIso8601String(),
        });
      }

      print('✅ Created ${productsToProcess.length} sample deals');
    } catch (e) {
      print('❌ Error creating sample deals: $e');
    }
  }

  /// Analytics for admin - track which products are viewed most
  Future<void> logProductView(String productId) async {
    try {
      await _firestore.collection('product_analytics').add({
        'productId': productId,
        'action': 'view',
        'timestamp': FieldValue.serverTimestamp(),
        'source': 'teja_app',
      });
    } catch (e) {
      print('❌ Error logging product view: $e');
    }
  }

  /// Analytics for admin - track cart additions
  Future<void> logCartAddition(String productId, String userId) async {
    try {
      await _firestore.collection('product_analytics').add({
        'productId': productId,
        'userId': userId,
        'action': 'add_to_cart',
        'timestamp': FieldValue.serverTimestamp(),
        'source': 'teja_app',
      });
    } catch (e) {
      print('❌ Error logging cart addition: $e');
    }
  }
}
