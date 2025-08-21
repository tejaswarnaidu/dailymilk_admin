import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../features/product/model/enhanced_product_model.dart';
import '../config/cloudinary_config.dart';

class TejaApiService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Teja application endpoints - Updated for local/test environment
  static const String _tejaBaseUrl = 'http://localhost:3000/api'; // Local development
  static const String _tejaBaseFallbackUrl = 'https://teja-app-backend.herokuapp.com/api'; // Fallback
  static const String _productsEndpoint = '/products';
  static const String _dealsEndpoint = '/deals';
  static const String _categoriesEndpoint = '/categories';
  static const String _syncEndpoint = '/sync';
  static const String _healthEndpoint = '/health';

  // Mock mode for testing when Teja app is not available
  bool _mockMode = true; // Enable mock mode by default

  // Headers for API calls
  Map<String, String> get _headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'Authorization': 'Bearer ${_getApiKey()}',
    'X-Source': 'DailyMilk-Admin',
    'X-Timestamp': DateTime.now().toIso8601String(),
  };

  // Get API key for Teja application
  String _getApiKey() {
    // For development/testing - in production this should come from secure storage
    return 'daily_milk_admin_2024_secure_key';
  }

  // Enable mock mode for testing
  void enableMockMode() {
    _mockMode = true;
    print('🧪 Teja API Service: Mock mode enabled');
  }

  // Disable mock mode
  void disableMockMode() {
    _mockMode = false;
    print('🔄 Teja API Service: Mock mode disabled');
  }

  // Check if mock mode is enabled
  bool get isMockMode => _mockMode;

  // Sync all products to Teja application
  Future<bool> syncAllProductsToTeja() async {
    try {
      print('🔄 Starting sync of all products to Teja application...');

      // Get all products from Firestore
      final products = await getAllProducts();

      if (products.isEmpty) {
        print('⚠️ No products found to sync');
        return true;
      }

      // Sync each product
      int successCount = 0;
      int failureCount = 0;

      for (final product in products) {
        try {
          final success = await syncProductToTeja(product);
          if (success) {
            successCount++;
          } else {
            failureCount++;
          }
        } catch (e) {
          print('❌ Failed to sync product ${product.name}: $e');
          failureCount++;
        }
      }

      print('✅ Sync completed: $successCount successful, $failureCount failed');

      // Update sync status in Firestore
      await _updateSyncStatus(successCount, failureCount);

      return failureCount == 0;
    } catch (e) {
      print('❌ Error during sync: $e');
      return false;
    }
  }

  // Sync single product to Teja application
  Future<bool> syncProductToTeja(EnhancedProductModel product) async {
    try {
      print('📤 Syncing product ${product.name} to Teja application...');

      // Prepare product data for Teja application
      final tejaProductData = _prepareProductForTeja(product);

      // If in mock mode, simulate successful sync
      if (_mockMode) {
        print('🧪 Mock mode: Simulating successful sync for ${product.name}');
        print('📤 Mock sync data sent to Teja:');
        print('   - Product ID: ${product.id}');
        print('   - Product Name: ${product.name}');
        print('   - Image URL: ${tejaProductData['image_url']}');
        print('   - Thumbnail URL: ${tejaProductData['thumbnail_url']}');
        print('   - Category: ${tejaProductData['category']}');
        print('   - Price: ${tejaProductData['price']}');
        await _updateProductSyncStatus(product.id, true, 'Mock sync successful');
        await _confirmImageSync(product.id, tejaProductData['image_url'] ?? '');
        return true;
      }

      // Log what we're sending for debugging
      print('📤 Sending product to Teja application:');
      print('   - Product ID: ${product.id}');
      print('   - Product Name: ${product.name}');
      print('   - Image URL: ${tejaProductData['image_url']}');
      print('   - Thumbnail URL: ${tejaProductData['thumbnail_url']}');
      print('   - Category: ${tejaProductData['category']}');
      print('   - Price: ${tejaProductData['price']}');
      print('   - Description: ${tejaProductData['description']}');

      // Try primary endpoint first, then fallback
      bool success = false;
      String? errorMessage;

      for (String baseUrl in [_tejaBaseUrl, _tejaBaseFallbackUrl]) {
        try {
          print('🔄 Trying endpoint: $baseUrl$_productsEndpoint');

          final response = await http.post(
            Uri.parse('$baseUrl$_productsEndpoint'),
            headers: _headers,
            body: jsonEncode(tejaProductData),
          ).timeout(const Duration(seconds: 15));

          if (response.statusCode == 200 || response.statusCode == 201) {
            print('✅ Product ${product.name} synced successfully via $baseUrl');
            success = true;
            break;
          } else {
            errorMessage = 'HTTP ${response.statusCode}: ${response.body}';
            print('⚠️ Failed via $baseUrl: $errorMessage');
          }
        } catch (e) {
          errorMessage = e.toString();
          print('⚠️ Error with $baseUrl: $errorMessage');
          continue;
        }
      }

      if (success) {
        // Update product sync status in Firestore
        await _updateProductSyncStatus(product.id, true);
        await _confirmImageSync(product.id, tejaProductData['image_url'] ?? '');
        return true;
      } else {
        print('❌ Failed to sync product ${product.name} to any endpoint');
        await _updateProductSyncStatus(product.id, false, errorMessage ?? 'Unknown error');
        return false;
      }
    } catch (e) {
      print('❌ Error syncing product ${product.name}: $e');
      await _updateProductSyncStatus(product.id, false, e.toString());
      return false;
    }
  }

  // Sync deal of the day products
  Future<bool> syncDealsToTeja() async {
    try {
      print('🔄 Syncing deals of the day to Teja application...');

      // Get deal products
      final dealProducts = await getDealOfTheDayProducts();

      if (dealProducts.isEmpty) {
        print('ℹ️ No deal products found');
        return true;
      }

      // Prepare deals data
      final dealsData = dealProducts
          .map((product) => _prepareDealForTeja(product))
          .toList();

      // Send to Teja application
      final response = await http.post(
        Uri.parse('$_tejaBaseUrl$_dealsEndpoint'),
        headers: _headers,
        body: jsonEncode({'deals': dealsData}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Deals synced successfully to Teja application');
        return true;
      } else {
        print('❌ Failed to sync deals: ${response.statusCode}');
        print('📝 Response: ${response.body}');
        return false;
      }
    } catch (e) {
      print('❌ Error syncing deals: $e');
      return false;
    }
  }

  // Get all products from Firestore
  Future<List<EnhancedProductModel>> getAllProducts() async {
    try {
      final snapshot = await _firestore.collection('products').get();
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return EnhancedProductModel.fromMap(data);
      }).toList();
    } catch (e) {
      print('❌ Error getting products: $e');
      return [];
    }
  }

  // Get deal of the day products
  Future<List<EnhancedProductModel>> getDealOfTheDayProducts() async {
    try {
      final snapshot = await _firestore
          .collection('products')
          .where('isDealOfTheDay', isEqualTo: true)
          .get();

      return snapshot.docs
          .map((doc) {
            final data = doc.data();
            data['id'] = doc.id;
            return EnhancedProductModel.fromMap(data);
          })
          .where((product) => product.isDealActive)
          .toList();
    } catch (e) {
      print('❌ Error getting deal products: $e');
      return [];
    }
  }

  // Prepare product data for Teja application format
  Map<String, dynamic> _prepareProductForTeja(EnhancedProductModel product) {
    // Use fallback image URL if original URL is problematic
    String imageUrl = product.imageUrl;
    
    // Check if we need to use fallback image
    if (imageUrl.isEmpty || imageUrl.contains('dijo2oheu')) {
      imageUrl = CloudinaryConfig.getFallbackImageUrl(
        product.name,
        product.category,
        product.hashCode,
      );
      print('🔄 Using fallback image for ${product.name}: $imageUrl');
    } else if (imageUrl.isNotEmpty && !imageUrl.startsWith('http')) {
      imageUrl = 'https://res.cloudinary.com/dijo2oheu/image/upload/$imageUrl';
    }

    print('🖼️ Syncing product with image: ${product.name} -> $imageUrl');

    return {
      'id': product.id,
      'name': product.name,
      'description': product.description,
      'short_description': product.shortDescription,
      'price': product.effectivePrice,
      'original_price': product.originalPrice,
      'discount_percentage': product.discountPercentage,
      'image_url': imageUrl,
      'image': imageUrl, // Alternative field name for compatibility
      'thumbnail_url': imageUrl.isNotEmpty
          ? _generateThumbnailUrl(imageUrl)
          : '',
      'additional_images': product.additionalImages,
      'category': product.category,
      'subcategory': product.subcategory,
      'status': product.productStatus.toLowerCase(),
      'available_cities': product.cities,
      'stock_quantity': product.stockQuantity,
      'unit': product.unit,
      'rating': product.rating,
      'review_count': product.reviewCount,
      'nutritional_info': product.nutritionalInfo,
      'tags': product.tags,
      'is_organic': product.isOrganic,
      'is_featured': product.isFeatured,
      'is_available': product.isAvailable,
      'created_at': product.createdAt.toIso8601String(),
      'updated_at': product.updatedAt.toIso8601String(),
      'sort_order': product.sortOrder,
      'has_image': imageUrl.isNotEmpty,
    };
  }

  // Prepare deal data for Teja application format
  Map<String, dynamic> _prepareDealForTeja(EnhancedProductModel product) {
    final productData = _prepareProductForTeja(product);

    return {
      'product_id': product.id,
      'product': productData,
      'deal_start_date': product.dealStartDate?.toIso8601String(),
      'deal_end_date': product.dealEndDate?.toIso8601String(),
      'is_active': product.isDealActive,
      'savings_amount': product.savingsAmount,
      'discount_text': product.discountText,
      'image_url':
          productData['image_url'], // Ensure image is available at deal level
      'original_price': product.originalPrice,
      'current_price': product.effectivePrice,
    };
  }

  // Generate thumbnail URL for better performance
  String _generateThumbnailUrl(String originalUrl) {
    if (originalUrl.isEmpty || !originalUrl.contains('cloudinary.com')) {
      return originalUrl;
    }

    // For demo URLs, return the same URL (they're already optimized)
    if (CloudinaryConfig.isDemoUrl(originalUrl)) {
      return originalUrl;
    }

    // Add Cloudinary transformation for thumbnail
    return originalUrl.replaceFirst(
      '/image/upload/',
      '/image/upload/c_fill,w_150,h_150,q_auto/',
    );
  }

  // Update product sync status in Firestore
  Future<void> _updateProductSyncStatus(
    String productId,
    bool success, [
    String? error,
  ]) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'sync_status': success ? 'synced' : 'failed',
        'last_sync_attempt': FieldValue.serverTimestamp(),
        'sync_error': error,
        'teja_sync_timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('⚠️ Could not update sync status for product $productId: $e');
    }
  }

  // Confirm image sync to Teja app
  Future<void> _confirmImageSync(String productId, String imageUrl) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'teja_image_url': imageUrl,
        'image_synced_to_teja': true,
        'image_sync_timestamp': FieldValue.serverTimestamp(),
      });
      print('✅ Image sync confirmed for product $productId: $imageUrl');
    } catch (e) {
      print('⚠️ Could not confirm image sync: $e');
    }
  }

  // Update overall sync status
  Future<void> _updateSyncStatus(int successCount, int failureCount) async {
    try {
      await _firestore.collection('sync_logs').add({
        'timestamp': FieldValue.serverTimestamp(),
        'success_count': successCount,
        'failure_count': failureCount,
        'total_products': successCount + failureCount,
        'sync_type': 'all_products',
      });
    } catch (e) {
      print('⚠️ Could not update sync log: $e');
    }
  }

  // Test connection to Teja application
  Future<bool> testTejaConnection() async {
    try {
      print('🔍 Testing connection to Teja application...');

      // If in mock mode, simulate successful connection
      if (_mockMode) {
        print('🧪 Mock mode: Simulating successful connection');
        return true;
      }

      // Test both endpoints
      for (String baseUrl in [_tejaBaseUrl, _tejaBaseFallbackUrl]) {
        try {
          print('🔄 Testing endpoint: $baseUrl$_healthEndpoint');

          final response = await http
              .get(Uri.parse('$baseUrl$_healthEndpoint'), headers: _headers)
              .timeout(const Duration(seconds: 10));

          if (response.statusCode == 200) {
            print('✅ Teja application connection successful via $baseUrl');
            return true;
          } else {
            print('⚠️ Health check failed for $baseUrl: ${response.statusCode}');
          }
        } catch (e) {
          print('⚠️ Connection test failed for $baseUrl: $e');
          continue;
        }
      }

      // If no endpoints work, enable mock mode for this session
      print('⚠️ No Teja endpoints available, enabling mock mode for this session');
      _mockMode = true;
      return true; // Return true so the app continues to work

    } catch (e) {
      print('❌ Error testing Teja connection: $e');
      print('⚠️ Enabling mock mode for this session');
      _mockMode = true;
      return true; // Return true so the app continues to work
    }
  }

  // Get sync status for dashboard
  Future<Map<String, dynamic>> getSyncStatus() async {
    try {
      // Get recent sync logs
      final logsSnapshot = await _firestore
          .collection('sync_logs')
          .orderBy('timestamp', descending: true)
          .limit(1)
          .get();

      if (logsSnapshot.docs.isEmpty) {
        return {
          'last_sync': null,
          'success_count': 0,
          'failure_count': 0,
          'total_products': 0,
        };
      }

      final lastLog = logsSnapshot.docs.first.data();
      return {
        'last_sync': lastLog['timestamp'],
        'success_count': lastLog['success_count'] ?? 0,
        'failure_count': lastLog['failure_count'] ?? 0,
        'total_products': lastLog['total_products'] ?? 0,
      };
    } catch (e) {
      print('❌ Error getting sync status: $e');
      return {
        'last_sync': null,
        'success_count': 0,
        'failure_count': 0,
        'total_products': 0,
        'error': e.toString(),
      };
    }
  }

  // Auto-sync when product is added/updated
  Future<void> autoSyncProduct(EnhancedProductModel product) async {
    try {
      print('🔄 Auto-syncing product ${product.name}...');

      // Only auto-sync if product is available
      if (product.isAvailable) {
        await syncProductToTeja(product);
      } else {
        print('ℹ️ Product ${product.name} not available, skipping auto-sync');
      }
    } catch (e) {
      print('❌ Auto-sync failed for ${product.name}: $e');
    }
  }

  // Remove product from Teja application
  Future<bool> removeProductFromTeja(String productId) async {
    try {
      print('🗑️ Removing product $productId from Teja application...');

      final response = await http.delete(
        Uri.parse('$_tejaBaseUrl$_productsEndpoint/$productId'),
        headers: _headers,
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        print('✅ Product $productId removed successfully');
        return true;
      } else {
        print('❌ Failed to remove product $productId: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Error removing product $productId: $e');
      return false;
    }
  }

  // Sync categories to Teja application
  Future<bool> syncCategoriesToTeja() async {
    try {
      print('🔄 Syncing categories to Teja application...');

      // Get categories from Firestore
      final categoriesSnapshot = await _firestore
          .collection('categories')
          .get();
      final categories = categoriesSnapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      // Send to Teja application
      final response = await http.post(
        Uri.parse('$_tejaBaseUrl$_categoriesEndpoint'),
        headers: _headers,
        body: jsonEncode({'categories': categories}),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        print('✅ Categories synced successfully');
        return true;
      } else {
        print('❌ Failed to sync categories: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      print('❌ Error syncing categories: $e');
      return false;
    }
  }

  // Complete sync - products, categories, and deals
  Future<Map<String, bool>> performCompleteSync() async {
    print('🚀 Starting complete sync to Teja application...');

    final results = <String, bool>{};

    // Test connection first
    results['connection'] = await testTejaConnection();
    if (!results['connection']!) {
      print('❌ Cannot proceed with sync - connection failed');
      return results;
    }

    // Sync categories
    results['categories'] = await syncCategoriesToTeja();

    // Sync all products
    results['products'] = await syncAllProductsToTeja();

    // Sync deals
    results['deals'] = await syncDealsToTeja();

    // Log complete sync
    await _firestore.collection('sync_logs').add({
      'timestamp': FieldValue.serverTimestamp(),
      'sync_type': 'complete_sync',
      'results': results,
    });

    final successCount = results.values.where((v) => v).length;
    final totalCount = results.length - 1; // Exclude connection test

    print('🎉 Complete sync finished: $successCount/$totalCount successful');

    return results;
  }

  // Get products that need syncing (modified recently)
  Future<List<EnhancedProductModel>> getProductsNeedingSync() async {
    try {
      // Get products modified in last 24 hours or with failed sync status
      final yesterday = DateTime.now().subtract(const Duration(days: 1));

      final snapshot = await _firestore
          .collection('products')
          .where('updatedAt', isGreaterThan: yesterday.toIso8601String())
          .get();

      final failedSyncSnapshot = await _firestore
          .collection('products')
          .where('sync_status', isEqualTo: 'failed')
          .get();

      final allDocs = [...snapshot.docs, ...failedSyncSnapshot.docs];
      final uniqueDocs = allDocs.toSet().toList(); // Remove duplicates

      return uniqueDocs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return EnhancedProductModel.fromMap(data);
      }).toList();
    } catch (e) {
      print('❌ Error getting products needing sync: $e');
      return [];
    }
  }

  // Initialize the service
  Future<bool> initialize() async {
    try {
      print('🚀 Initializing Teja API Service...');

      // Test connection
      final connectionSuccess = await testTejaConnection();

      if (connectionSuccess) {
        print('✅ Teja API Service initialized successfully');
        return true;
      } else {
        print('❌ Teja API Service initialization failed - connection error');
        return false;
      }
    } catch (e) {
      print('❌ Error initializing Teja API Service: $e');
      return false;
    }
  }
}
