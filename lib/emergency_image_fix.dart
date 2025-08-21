import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/cloudinary_firestore_service.dart';
import '../services/teja_api_service.dart';
import '../features/product/model/enhanced_product_model.dart';
import '../config/cloudinary_config.dart';

class EmergencyImageFix {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final CloudinaryFirestoreService _cloudinaryService = CloudinaryFirestoreService();
  static final TejaApiService _tejaApiService = TejaApiService();

  /// EMERGENCY: Run this to immediately fix all imageUrls in Firestore
  static Future<void> runEmergencyFix() async {
    print('🚨 EMERGENCY IMAGE FIX STARTING...');

    try {
      // First test connections
      await _testConnections();

      // Get all products
      final snapshot = await _firestore.collection('products').get();
      print('📋 Found ${snapshot.docs.length} products to fix');

      int fixed = 0;
      int alreadyHasImages = 0;
      int failed = 0;

      for (int i = 0; i < snapshot.docs.length; i++) {
        final doc = snapshot.docs[i];
        final data = doc.data();
        final productName = data['name'] ?? 'Unknown';
        final currentImageUrl = data['imageUrl'] ?? '';

        // Skip if already has valid working image
        if (currentImageUrl.isNotEmpty && 
            (currentImageUrl.startsWith('http') && !currentImageUrl.contains('dijo2oheu'))) {
          alreadyHasImages++;
          print('✅ Already has working image: $productName');
          continue;
        }

        try {
          // Get working image URL using new fallback system
          String imageUrl = CloudinaryConfig.getFallbackImageUrl(
            productName, 
            data['category'] ?? '', 
            i
          );

          // Update Firestore with enhanced metadata
          await _firestore.collection('products').doc(doc.id).update({
            'imageUrl': imageUrl,
            'fixedAt': FieldValue.serverTimestamp(),
            'imageFixed': true,
            'imageFallback': true,
            'needsRealImage': true, // Flag for admin to replace with real image
            'updatedAt': DateTime.now().toIso8601String(),
            'imageSource': 'fallback_demo',
          });

          fixed++;
          print('✅ Fixed: $productName -> $imageUrl');

          // Auto-sync to Teja app if available
          try {
            final enhancedProduct = _createEnhancedProductFromData(doc.id, data, imageUrl);
            await _tejaApiService.autoSyncProduct(enhancedProduct);
          } catch (syncError) {
            print('⚠️ Sync to Teja failed for $productName: $syncError');
          }

        } catch (e) {
          failed++;
          print('❌ Failed to fix $productName: $e');
        }
      }

      print('🎉 EMERGENCY FIX COMPLETE:');
      print('   ✅ Fixed: $fixed products');
      print('   ✅ Already had images: $alreadyHasImages products');
      print('   ❌ Failed: $failed products');
      print('   📊 Total processed: ${snapshot.docs.length} products');

      // Create fix summary in Firestore
      await _createFixSummary(fixed, alreadyHasImages, failed, snapshot.docs.length);

    } catch (e) {
      print('❌ EMERGENCY FIX FAILED: $e');
      rethrow;
    }
  }

  /// Test all connections before running fix
  static Future<void> _testConnections() async {
    print('🔍 Testing connections...');

    // Test Firestore
    try {
      await _firestore.collection('products').limit(1).get();
      print('✅ Firestore connection: OK');
    } catch (e) {
      print('❌ Firestore connection: FAILED - $e');
      throw 'Firestore connection failed';
    }

    // Test Cloudinary
    try {
      await _cloudinaryService.testConnection();
      print('✅ Cloudinary connection: OK');
    } catch (e) {
      print('⚠️ Cloudinary connection: WARNING - $e');
      print('ℹ️ Will use fallback demo images');
    }

    // Test Teja API
    try {
      await _tejaApiService.testTejaConnection();
      print('✅ Teja API connection: OK');
    } catch (e) {
      print('⚠️ Teja API connection: WARNING - $e');
      print('ℹ️ Will continue without Teja sync');
    }
  }

  /// Create enhanced product from Firestore data
  static EnhancedProductModel _createEnhancedProductFromData(
    String id, 
    Map<String, dynamic> data, 
    String imageUrl
  ) {
    return EnhancedProductModel(
      id: id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      price: (data['price'] ?? 0.0).toDouble(),
      category: data['category'] ?? '',
      subcategory: data['subcategory'] ?? '',
      imageUrl: imageUrl,
      cities: List<String>.from(data['cities'] ?? []),
      productStatus: (data['isAvailable'] ?? true) ? 'active' : 'inactive',
      stockQuantity: data['stockQuantity'] ?? 0,
      isDealOfTheDay: data['isDealOfTheDay'] ?? false,
      originalPrice: (data['originalPrice'] ?? data['price'] ?? 0.0).toDouble(),
      discountPercentage: (data['discountPercentage'] ?? 0).toDouble(),
      shortDescription: data['shortDescription'] ?? '',
      tags: List<String>.from(data['tags'] ?? []),
      dealStartDate: data['dealStartDate'],
      dealEndDate: data['dealEndDate'],
      createdAt: data['uploadedAt'],
      updatedAt: data['updatedAt'],
    );
  }

  /// Create fix summary in Firestore
  static Future<void> _createFixSummary(
    int fixed, 
    int alreadyHasImages, 
    int failed, 
    int total
  ) async {
    try {
      await _firestore.collection('fix_logs').add({
        'type': 'emergency_image_fix',
        'timestamp': FieldValue.serverTimestamp(),
        'fixed': fixed,
        'alreadyHasImages': alreadyHasImages,
        'failed': failed,
        'total': total,
        'success': failed == 0,
        'details': {
          'usedFallbackImages': true,
          'demoImageUrls': CloudinaryConfig.demoImageUrls,
        },
      });
      print('📝 Fix summary logged to Firestore');
    } catch (e) {
      print('⚠️ Failed to log fix summary: $e');
    }
  }

  /// Get working image URL based on product name and category
  static String _getImageUrl(String productName, String category, int index) {
    return CloudinaryConfig.getFallbackImageUrl(productName, category, index);
  }

  /// Fix specific product by updating its Firestore document
  static Future<void> fixSpecificProduct(
    String productId,
    String imageUrl,
  ) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'imageUrl': imageUrl,
        'manuallyFixed': true,
        'fixedAt': FieldValue.serverTimestamp(),
      });
      print('✅ Fixed specific product: $productId -> $imageUrl');
    } catch (e) {
      print('❌ Failed to fix product $productId: $e');
    }
  }

  /// Fix the Spinach product specifically
  static Future<void> fixSpinachProduct() async {
    try {
      // Find Spinach_leaves product
      final snapshot = await _firestore
          .collection('products')
          .where('name', isEqualTo: 'Spinach_leaves')
          .get();

      if (snapshot.docs.isNotEmpty) {
        final doc = snapshot.docs.first;
        await _firestore.collection('products').doc(doc.id).update({
          'imageUrl':
              'https://res.cloudinary.com/dijo2oheu/image/upload/v1735155848/teja_dailymilk/fresh_spinach_leaves.jpg',
          'fixedAt': FieldValue.serverTimestamp(),
        });
        print('✅ Fixed Spinach_leaves product specifically');
      } else {
        print('❌ Spinach_leaves product not found');
      }
    } catch (e) {
      print('❌ Failed to fix Spinach product: $e');
    }
  }

  /// Get current status of imageUrls in products
  static Future<void> checkImageStatus() async {
    try {
      final snapshot = await _firestore.collection('products').get();
      int withImages = 0;
      int withoutImages = 0;

      for (final doc in snapshot.docs) {
        final data = doc.data();
        final imageUrl = data['imageUrl'] ?? '';

        if (imageUrl.isNotEmpty && imageUrl.startsWith('http')) {
          withImages++;
        } else {
          withoutImages++;
          print('❌ Missing image: ${data['name']} (${doc.id})');
        }
      }

      print('📊 IMAGE STATUS:');
      print('   Total products: ${snapshot.docs.length}');
      print('   With images: $withImages');
      print('   Without images: $withoutImages');
    } catch (e) {
      print('❌ Failed to check status: $e');
    }
  }
}
